import Foundation
import Combine
import Network
import AppKit
import SwiftUI
import UserNotifications

// MARK: - Sync health indicator

enum SyncStatus: Equatable {
    case idle
    case syncing
    case success
    case error(String)
    case offline
}

// MARK: - GoogleCalendarService

class GoogleCalendarService: ObservableObject, @unchecked Sendable {
    static let shared = GoogleCalendarService()

    @Published var meetings: [Meeting] = []
    @Published var calendars: [GoogleCalendar] = []
    @Published var isFetching = false
    @Published var fetchError: String?
    @Published var lastSyncDate: Date?
    @Published var syncStatus: SyncStatus = .idle

    // Animation state — briefly set when meetings change so dock/manifest can animate
    @Published var highlightedMeetingIds: Set<UUID> = []   // glow pulse on update
    @Published var newMeetingIds:         Set<UUID> = []   // slide-in for new jets
    @Published var removingMeetingIds:    Set<UUID> = []   // fade-out before removal
    @Published var updatedTimeMeetingIds: Set<UUID> = []   // "Updated" badge in manifest

    private var pollTimer: Timer?
    private var midnightTimer: Timer?
    private var pathMonitor: NWPathMonitor?
    private var lastFetchTime: Date?             // time of last full fetch
    private var lastIncrementalSyncTime: Date?   // time of last incremental fetch
    private var isNetworkConnected = true
    private var lastNotificationTimes: [String: Date] = [:]

    private init() {}

    // MARK: - Lifecycle

    func start() {
        setupNetworkMonitor()
        requestNotificationPermission()
        Task { await fetchAll() }
        startPollTimer()
        scheduleMidnightRefresh()
        NotificationCenter.default.addObserver(
            self, selector: #selector(appBecameActive),
            name: NSApplication.didBecomeActiveNotification, object: nil)
    }

    func stop() {
        pollTimer?.invalidate()
        midnightTimer?.invalidate()
        pathMonitor?.cancel()
        NotificationCenter.default.removeObserver(self)
        DispatchQueue.main.async {
            self.meetings = []
            self.syncStatus = .idle
        }
    }

    // MARK: - Calendar toggles

    var enabledCalendarIDs: Set<String> {
        get {
            if let arr = UserDefaults.standard.array(forKey: "enabledCalendarIDs") as? [String] {
                return Set(arr)
            }
            return Set(calendars.filter { $0.isPrimary || $0.isEnabled }.map { $0.id })
        }
        set { UserDefaults.standard.set(Array(newValue), forKey: "enabledCalendarIDs") }
    }

    func toggleCalendar(_ id: String, enabled: Bool) {
        var ids = enabledCalendarIDs
        if enabled { ids.insert(id) } else { ids.remove(id) }
        enabledCalendarIDs = ids
        Task { await fetchEvents() }
    }

    // MARK: - Public refresh

    func manualRefresh() {
        lastFetchTime = nil
        lastIncrementalSyncTime = nil
        Task { await fetchAll() }
    }

    @objc private func appBecameActive() {
        if let last = lastFetchTime, Date().timeIntervalSince(last) < 10 { return }
        Task { await fetchEvents() }
    }

    // MARK: - Full fetch pipeline

    func fetchAll() async {
        await fetchCalendarList()
        await fetchEvents()
    }

    private func fetchCalendarList() async {
        guard let url = URL(string: "https://www.googleapis.com/calendar/v3/users/me/calendarList") else { return }
        do {
            let response: CalendarListResponse = try await APIClient.shared.authenticatedRequest(url: url)
            let items = response.items ?? []
            let savedIDs = UserDefaults.standard.array(forKey: "enabledCalendarIDs") as? [String]

            let mapped: [GoogleCalendar] = items.map { entry in
                let summary = entry.summary ?? ""
                let isPrimary = entry.primary == true
                let isHolidayBirthday = summary.lowercased().contains("holiday") || summary.lowercased().contains("birthday")
                let enabled: Bool
                if let saved = savedIDs {
                    enabled = saved.contains(entry.id)
                } else {
                    enabled = (isPrimary || entry.selected == true) && !isHolidayBirthday
                }
                return GoogleCalendar(
                    id: entry.id,
                    summary: summary.isEmpty ? "Calendar" : summary,
                    backgroundColor: entry.backgroundColor ?? "#4285F4",
                    isPrimary: isPrimary,
                    isEnabled: enabled
                )
            }
            await MainActor.run { calendars = mapped }
            if savedIDs == nil {
                enabledCalendarIDs = Set(mapped.filter { $0.isEnabled }.map { $0.id })
            }
        } catch {
            let msg = (error as? LocalizedError)?.errorDescription ?? error.localizedDescription
            await MainActor.run { fetchError = msg; syncStatus = .error(msg) }
        }
    }

    func fetchEvents() async {
        if let last = lastFetchTime, Date().timeIntervalSince(last) < 10 { return }
        await MainActor.run { isFetching = true; fetchError = nil; syncStatus = .syncing }

        var ids = enabledCalendarIDs.isEmpty
            ? Set(calendars.filter { $0.isPrimary }.map { $0.id })
            : enabledCalendarIDs
        if ids.isEmpty { ids = ["primary"] }

        struct CalendarFetchResult {
            let meetings: [Meeting]
            let calendarId: String
            let error: APIError?
        }

        var results: [CalendarFetchResult] = []
        await withTaskGroup(of: CalendarFetchResult.self) { group in
            for calId in ids {
                group.addTask {
                    do {
                        let meetings = try await self.fetchEventsForCalendar(calId)
                        return CalendarFetchResult(meetings: meetings, calendarId: calId, error: nil)
                    } catch let error as APIError {
                        return CalendarFetchResult(meetings: [], calendarId: calId, error: error)
                    } catch {
                        return CalendarFetchResult(meetings: [], calendarId: calId, error: .networkError(error))
                    }
                }
            }
            for await result in group { results.append(result) }
        }

        var notFoundCalendarIds: [String] = []
        var hardFailures: [APIError] = []
        var all: [Meeting] = []
        var anySuccess = false

        for result in results {
            if result.error == nil {
                anySuccess = true
                all.append(contentsOf: result.meetings)
            } else if let error = result.error {
                if case .httpError(404) = error {
                    notFoundCalendarIds.append(result.calendarId)
                } else {
                    hardFailures.append(error)
                }
            }
        }

        if !notFoundCalendarIds.isEmpty {
            await MainActor.run {
                var enabled = self.enabledCalendarIDs
                for id in notFoundCalendarIds { enabled.remove(id) }
                self.enabledCalendarIDs = enabled
            }
        }

        var seen = Set<String>()
        let deduped = all.filter { m in
            guard let eid = m.googleEventId else { return true }
            return seen.insert(eid).inserted
        }.sorted { $0.startTime < $1.startTime }

        let now = Date()
        lastFetchTime = now
        lastIncrementalSyncTime = now  // reset incremental base after a full fetch

        await MainActor.run {
            meetings = deduped
            isFetching = false
            if anySuccess || hardFailures.isEmpty {
                lastSyncDate = Date()
                syncStatus = .success
                fetchError = nil
                UserDefaults.standard.set(Date().timeIntervalSince1970, forKey: "lastCalendarSync")
            } else {
                let msg = hardFailures.first?.errorDescription ?? "Sync failed"
                fetchError = msg
                syncStatus = .error(msg)
            }
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 2) { [weak self] in
            if self?.syncStatus == .success { self?.syncStatus = .idle }
        }
    }

    // MARK: - Incremental fetch (60-second poll)

    private func incrementalFetch() async {
        guard isNetworkConnected else {
            await MainActor.run { syncStatus = .offline }
            return
        }

        // Fall back to full fetch if we have no sync baseline
        guard let base = lastIncrementalSyncTime ?? lastFetchTime else {
            await fetchEvents(); return
        }

        // 2-minute buffer to handle clock skew or rapid edits
        let updatedMin = base.addingTimeInterval(-120)

        var ids = enabledCalendarIDs.isEmpty
            ? Set(calendars.filter { $0.isPrimary }.map { $0.id })
            : enabledCalendarIDs
        if ids.isEmpty { ids = ["primary"] }

        await MainActor.run { syncStatus = .syncing }

        var changes: [(event: CalendarEvent, calendarId: String)] = []
        await withTaskGroup(of: [(CalendarEvent, String)].self) { group in
            for calId in ids {
                group.addTask { [weak self] in
                    guard let self else { return [] }
                    let encoded = calId.addingPercentEncoding(withAllowedCharacters: Self.segmentChars) ?? calId
                    do {
                        let resp = try await self.fetchIncrementalPage(calendarId: encoded, updatedMin: updatedMin)
                        return (resp.items ?? []).map { ($0, calId) }
                    } catch {
                        return []
                    }
                }
            }
            for await batch in group { changes.append(contentsOf: batch) }
        }

        lastIncrementalSyncTime = Date()
        await MainActor.run {
            lastSyncDate = Date()
            syncStatus = .success
            UserDefaults.standard.set(Date().timeIntervalSince1970, forKey: "lastCalendarSync")
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 2) { [weak self] in
            if self?.syncStatus == .success { self?.syncStatus = .idle }
        }

        guard !changes.isEmpty else { return }
        await applyIncrementalDiff(changes: changes)
    }

    private func fetchIncrementalPage(calendarId: String, updatedMin: Date) async throws -> CalendarEventsResponse {
        let cal = Calendar.current
        let now = Date()
        let startOfDay = cal.startOfDay(for: now)
        let endOfDay   = cal.date(byAdding: .day, value: 1, to: startOfDay)!

        let fmt = ISO8601DateFormatter()
        fmt.formatOptions = [.withInternetDateTime]
        fmt.timeZone = TimeZone(identifier: "UTC")!

        var comps = URLComponents()
        comps.scheme = "https"
        comps.host   = "www.googleapis.com"
        comps.percentEncodedPath = "/calendar/v3/calendars/\(calendarId)/events"
        comps.queryItems = [
            URLQueryItem(name: "timeMin",      value: fmt.string(from: startOfDay)),
            URLQueryItem(name: "timeMax",      value: fmt.string(from: endOfDay)),
            URLQueryItem(name: "updatedMin",   value: fmt.string(from: updatedMin)),
            URLQueryItem(name: "showDeleted",  value: "true"),
            URLQueryItem(name: "singleEvents", value: "true"),
            // orderBy=startTime omitted — incompatible with showDeleted in some API versions
            URLQueryItem(name: "fields",       value: "items(id,summary,start,end,status,attendees,hangoutLink,conferenceData,description,location,htmlLink,recurringEventId,organizer)")
        ]
        guard let url = comps.url else { throw AuthError.invalidURL }
        return try await APIClient.shared.authenticatedRequest(url: url)
    }

    // MARK: - Incremental diff

    private func applyIncrementalDiff(changes: [(event: CalendarEvent, calendarId: String)]) async {
        let now      = Date()
        let snapshot = await MainActor.run { self.meetings }
        let calSnap  = await MainActor.run { self.calendars }

        var current  = snapshot
        var toRemove    = Set<UUID>()
        var toHighlight = Set<UUID>()
        var toTimeBadge = Set<UUID>()
        var toAdd: [Meeting] = []
        var reschedules: [(title: String, newTime: Date)] = []

        for (event, calId) in changes {
            let isCancelled = event.status == "cancelled"
            let isDeclined  = event.attendees?
                .contains(where: { $0.self_ == true && $0.responseStatus == "declined" }) == true
            let shouldRemove = isCancelled || isDeclined

            let calName  = calSnap.first(where: { $0.id == calId })?.summary ?? ""
            let calColor = calSnap.first(where: { $0.id == calId })?.backgroundColor ?? "#4285F4"

            if let idx = current.firstIndex(where: { $0.googleEventId == event.id }) {
                let existing = current[idx]

                if shouldRemove {
                    toRemove.insert(existing.id)
                } else if var fresh = mapToMeeting(event, calendarName: calName, calendarColorHex: calColor) {
                    let oldStart = existing.startTime

                    // Preserve in-flight status
                    if existing.status == .airborne || existing.status == .launching {
                        fresh.status = existing.status
                    } else if existing.status == .departed {
                        // Rescheduled to a future time → resurface on the runway
                        if fresh.startTime > now && fresh.endTime > now {
                            fresh.status = .standby
                            fresh.urlOpened = false
                        } else {
                            fresh.status = .departed
                        }
                    }
                    // Preserve urlOpened unless time changed
                    fresh.urlOpened = (existing.startTime == fresh.startTime) ? existing.urlOpened : false
                    // Retire if now over
                    if fresh.status == .standby && fresh.endTime < now { fresh.status = .departed }

                    // Decide what visual feedback to show
                    let timeChanged = existing.startTime != fresh.startTime || existing.endTime != fresh.endTime
                    if timeChanged {
                        toHighlight.insert(fresh.id)
                        toTimeBadge.insert(fresh.id)
                        let delta = abs(fresh.startTime.timeIntervalSince(oldStart))
                        if delta > 300, fresh.status == .standby {
                            reschedules.append((fresh.title, fresh.startTime))
                        }
                    } else if existing.title != fresh.title || existing.meetingLink != fresh.meetingLink {
                        toHighlight.insert(fresh.id)
                    }

                    current[idx] = fresh
                }
            } else if !shouldRemove, event.start.dateTime != nil {
                // Newly appeared in today's window
                if let fresh = mapToMeeting(event, calendarName: calName, calendarColorHex: calColor) {
                    guard fresh.endTime >= now else { continue }
                    var m = fresh
                    if m.startTime <= now { m.status = .departed }
                    toAdd.append(m)
                }
            }
        }

        let newIds = Set(toAdd.map { $0.id })
        current.removeAll(where: { toRemove.contains($0.id) })
        current.append(contentsOf: toAdd)
        current.sort { $0.startTime < $1.startTime }

        await MainActor.run {
            // Fade out cancelled/declined jets first
            withAnimation(.easeOut(duration: 0.4)) { self.removingMeetingIds = toRemove }

            DispatchQueue.main.asyncAfter(deadline: .now() + 0.45) {
                self.meetings = current
                self.removingMeetingIds = []

                // Slide new jets in
                withAnimation(.spring(response: 0.4)) { self.newMeetingIds = newIds }
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) {
                    withAnimation { self.newMeetingIds = [] }
                }
                // Glow updated jets
                withAnimation { self.highlightedMeetingIds = toHighlight }
                DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                    withAnimation { self.highlightedMeetingIds = [] }
                }
                // Time-change badge (auto-expires after 30 s)
                self.updatedTimeMeetingIds.formUnion(toTimeBadge)
                DispatchQueue.main.asyncAfter(deadline: .now() + 30) {
                    self.updatedTimeMeetingIds.subtract(toTimeBadge)
                }
            }
        }

        for (title, newTime) in reschedules {
            sendRescheduleNotification(title: title, newTime: newTime)
        }
    }

    // MARK: - Event page helpers

    private static let segmentChars = CharacterSet(charactersIn:
        "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-._~")

    private func fetchEventsForCalendar(_ calendarId: String) async throws -> [Meeting] {
        let encoded = calendarId.addingPercentEncoding(withAllowedCharacters: Self.segmentChars) ?? calendarId
        var allEvents: [CalendarEvent] = []
        var pageToken: String?
        repeat {
            let resp = try await fetchEventPage(calendarId: encoded, pageToken: pageToken)
            allEvents.append(contentsOf: resp.items ?? [])
            pageToken = resp.nextPageToken
        } while pageToken != nil

        let now = Date()
        let filtered = allEvents.filter { e in
            guard e.start.dateTime != nil else { return false }
            if e.status == "cancelled" { return false }
            if e.attendees?.contains(where: { $0.self_ == true && $0.responseStatus == "declined" }) == true { return false }
            if let end = parseDate(e.end.dateTime), end < now { return false }
            return true
        }

        let calName  = calendars.first(where: { $0.id == calendarId })?.summary ?? ""
        let calColor = calendars.first(where: { $0.id == calendarId })?.backgroundColor ?? "#4285F4"
        return filtered.compactMap { mapToMeeting($0, calendarName: calName, calendarColorHex: calColor) }
    }

    private func fetchEventPage(calendarId: String, pageToken: String?) async throws -> CalendarEventsResponse {
        let cal = Calendar.current
        let now = Date()
        let startOfDay = cal.startOfDay(for: now)
        let endOfDay   = cal.date(byAdding: .day, value: 1, to: startOfDay)!

        let fmt = ISO8601DateFormatter()
        fmt.formatOptions = [.withInternetDateTime]
        fmt.timeZone = TimeZone(identifier: "UTC")!

        var comps = URLComponents()
        comps.scheme = "https"
        comps.host   = "www.googleapis.com"
        comps.percentEncodedPath = "/calendar/v3/calendars/\(calendarId)/events"
        var items: [URLQueryItem] = [
            URLQueryItem(name: "timeMin",      value: fmt.string(from: startOfDay)),
            URLQueryItem(name: "timeMax",      value: fmt.string(from: endOfDay)),
            URLQueryItem(name: "singleEvents", value: "true"),
            URLQueryItem(name: "orderBy",      value: "startTime"),
            URLQueryItem(name: "fields",       value: "items(id,summary,start,end,status,attendees,hangoutLink,conferenceData,description,location,htmlLink,recurringEventId,organizer),nextPageToken")
        ]
        if let token = pageToken { items.append(URLQueryItem(name: "pageToken", value: token)) }
        comps.queryItems = items
        guard let url = comps.url else { throw AuthError.invalidURL }
        return try await APIClient.shared.authenticatedRequest(url: url)
    }

    // MARK: - Meeting mapping

    private static let jetColorHexes = [
        "#FF6B35","#E63946","#457B9D","#2A9D8F",
        "#E9C46A","#F4A261","#264653","#6A0572"
    ]
    private static let biplanes = [
        "biplane-coral","biplane-pink","biplane-royal-blue","biplane-teal",
        "biplane-sunshine","biplane-classic-red","biplane-forest-green",
        "biplane-plum","biplane-charcoal"
    ]

    private func mapToMeeting(_ event: CalendarEvent, calendarName: String, calendarColorHex: String) -> Meeting? {
        guard let startStr = event.start.dateTime, let startDate = parseDate(startStr) else { return nil }
        let endDate = event.end.dateTime.flatMap { parseDate($0) } ?? startDate.addingTimeInterval(3600)
        let title   = String((event.summary ?? "Untitled Meeting").prefix(40))
        let link    = extractMeetingLink(from: event)

        let h      = abs(event.id.hashValue)
        let jetHex = Self.jetColorHexes[h % Self.jetColorHexes.count]
        let imgIdx = (h + Self.jetColorHexes.count / 2) % Self.biplanes.count

        // event.organizer.self == true → current user is the event organizer
        let isOrganizer = event.organizer?.self_ == true

        var m = Meeting(
            googleEventId:    event.id,
            title:            title,
            startTime:        startDate,
            endTime:          endDate,
            color:            Color(hex: jetHex),
            imageName:        Self.biplanes[imgIdx],
            calendarName:     calendarName,
            calendarColorHex: calendarColorHex,
            meetingLink:      link,
            attendeeCount:    event.attendees?.count ?? 0,
            isRecurring:      event.recurringEventId != nil,
            htmlLink:         event.htmlLink
        )
        m.isOrganizer = isOrganizer
        return m
    }

    // MARK: - Link extraction

    private static let linkPatterns: [String] = [
        "https://meet\\.google\\.com/[a-z]{3}-[a-z]{4}-[a-z]{3}",
        "https://meet\\.google\\.com/[a-zA-Z0-9_\\-]+",
        "https://[\\w.-]*zoom\\.us/j/\\d+[\\w?=&\\-]*",
        "https://teams\\.microsoft\\.com/l/meetup-join/[\\S]+",
        "https://[\\w.-]*webex\\.com/[\\S]+",
        "https://[\\w.-]*whereby\\.com/[\\S]+",
        "https://[\\w.-]*around\\.co/[\\S]+"
    ]

    private func extractMeetingLink(from event: CalendarEvent) -> URL? {
        if let h = event.hangoutLink, let u = URL(string: h) { return u }
        if let entry = event.conferenceData?.entryPoints?.first(where: { $0.entryPointType == "video" }),
           let uri = entry.uri, let u = URL(string: uri) { return u }

        let searchText = [event.location, event.description].compactMap { $0 }.joined(separator: "\n")
        guard !searchText.isEmpty else { return nil }

        for pattern in Self.linkPatterns {
            guard let re = try? NSRegularExpression(pattern: pattern) else { continue }
            guard let match = re.firstMatch(in: searchText, range: NSRange(searchText.startIndex..., in: searchText)),
                  let r = Range(match.range, in: searchText) else { continue }
            let raw = String(searchText[r]).trimmingCharacters(in: CharacterSet(charactersIn: ".,;)>\"'"))
            if let u = URL(string: raw) { return u }
        }
        return nil
    }

    // MARK: - Date parsing

    private let isoFrac: ISO8601DateFormatter = {
        let f = ISO8601DateFormatter()
        f.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        return f
    }()
    private let iso: ISO8601DateFormatter = {
        let f = ISO8601DateFormatter()
        f.formatOptions = [.withInternetDateTime]
        return f
    }()

    func parseDate(_ s: String?) -> Date? {
        guard let s = s else { return nil }
        return isoFrac.date(from: s) ?? iso.date(from: s)
    }

    // MARK: - Timers

    private func startPollTimer() {
        pollTimer?.invalidate()
        // Incremental fetch every 60 s; full fetch happened at start()
        pollTimer = Timer.scheduledTimer(withTimeInterval: 60, repeats: true) { [weak self] _ in
            Task { await self?.incrementalFetch() }
        }
        RunLoop.main.add(pollTimer!, forMode: .common)
    }

    private func scheduleMidnightRefresh() {
        midnightTimer?.invalidate()
        let cal = Calendar.current
        let now = Date()
        guard let tomorrow = cal.date(byAdding: .day, value: 1, to: cal.startOfDay(for: now)),
              let midnight = cal.date(bySettingHour: 0, minute: 0, second: 1, of: tomorrow) else { return }
        midnightTimer = Timer.scheduledTimer(withTimeInterval: midnight.timeIntervalSinceNow, repeats: false) { [weak self] _ in
            Task { await self?.fetchAll() }
            self?.scheduleMidnightRefresh()
        }
        RunLoop.main.add(midnightTimer!, forMode: .common)
    }

    private func setupNetworkMonitor() {
        pathMonitor = NWPathMonitor()
        pathMonitor?.pathUpdateHandler = { [weak self] path in
            let was = self?.isNetworkConnected ?? false
            self?.isNetworkConnected = path.status == .satisfied
            if !was && path.status == .satisfied {
                Task { await self?.fetchEvents() }
            } else if path.status != .satisfied {
                DispatchQueue.main.async { self?.syncStatus = .offline }
            }
        }
        pathMonitor?.start(queue: .global(qos: .utility))
    }

    // MARK: - Notifications

    private func requestNotificationPermission() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound]) { _, _ in }
    }

    private func sendRescheduleNotification(title: String, newTime: Date) {
        guard AppSettings.shared.notifyOnChanges else { return }
        // Debounce — max 1 notification per meeting per 5 minutes
        if let last = lastNotificationTimes[title], Date().timeIntervalSince(last) < 300 { return }
        lastNotificationTimes[title] = Date()

        let content = UNMutableNotificationContent()
        content.title = "Meeting Rescheduled ✈️"
        let fmt = DateFormatter()
        fmt.dateFormat = "h:mm a"
        content.body  = "\(title) moved to \(fmt.string(from: newTime))"
        content.sound = .default

        let req = UNNotificationRequest(identifier: UUID().uuidString, content: content, trigger: nil)
        UNUserNotificationCenter.current().add(req)
    }

    // MARK: - Display helpers

    var lastSyncDescription: String {
        guard let date = lastSyncDate else { return "Never" }
        let e = Date().timeIntervalSince(date)
        if e < 10   { return "Just now" }
        if e < 60   { return "\(Int(e))s ago" }
        if e < 3600 { return "\(Int(e / 60))m ago" }
        return "\(Int(e / 3600))h ago"
    }
}
