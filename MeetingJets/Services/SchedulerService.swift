import Foundation
import Combine
import AppKit

class SchedulerService: ObservableObject, @unchecked Sendable {
    @Published var meetings: [Meeting] = []
    @Published var flightGroups: [FlightGroup] = []
    @Published var nextLaunchCountdown: TimeInterval = 0

    private var timer: Timer?
    private var calendarCancellable: AnyCancellable?
    private var needsGroupRebuild = false
    weak var windowManager: WindowManager?

    private let appStartTime = Date()

    init() {
        if AppSettings.shared.useDemoData { setupDemoMeetings() }
        NotificationCenter.default.addObserver(
            self, selector: #selector(demoDataToggled),
            name: .demoDataToggled, object: nil)
    }

    // MARK: - Setup

    private func setupDemoMeetings() {
        let now = Date()
        let names    = ["Sprint Planning","Design Review","Eng Standup","1:1 w/ Maya","Customer Discovery","All-Hands Townhall"]
        let biplanes = ["biplane-coral","biplane-pink","biplane-royal-blue","biplane-teal","biplane-sunshine","biplane-classic-red"]
        meetings = names.enumerated().map { idx, name in
            Meeting(title: name,
                    startTime: now.addingTimeInterval(Double((idx + 1) * 60)),
                    color: jetColors[idx % jetColors.count],
                    imageName: biplanes[idx])
        }
        needsGroupRebuild = true
    }

    @objc private func demoDataToggled() {
        if AppSettings.shared.useDemoData {
            calendarCancellable = nil
            setupDemoMeetings()
        } else {
            meetings = []
            flightGroups = []
            if case .signedIn = GoogleAuthService.shared.authState {
                connectToCalendar()
                Task { await GoogleCalendarService.shared.fetchEvents() }
            }
        }
    }

    // MARK: - Google Calendar connection

    func connectToCalendar() {
        guard !AppSettings.shared.useDemoData else { return }
        calendarCancellable = GoogleCalendarService.shared.$meetings
            .receive(on: DispatchQueue.main)
            .sink { [weak self] calMeetings in
                self?.updateFromCalendar(calMeetings)
            }
    }

    func disconnectFromCalendar() {
        calendarCancellable = nil
        meetings = []
        flightGroups = []
    }

    private func updateFromCalendar(_ calMeetings: [Meeting]) {
        guard !calMeetings.isEmpty else { return }
        let now = Date()

        let updated: [Meeting] = calMeetings.map { new in
            var m = new
            if let existing = meetings.first(where: {
                $0.googleEventId != nil && $0.googleEventId == new.googleEventId
            }) {
                if existing.status == .airborne || existing.status == .launching {
                    m.status = existing.status
                } else if existing.status == .departed {
                    m.status = .departed
                }
                m.urlOpened = (existing.startTime == new.startTime) ? existing.urlOpened : false
            }
            if m.status == .standby && m.endTime < now { m.status = .departed }
            return m
        }

        let airborne = meetings.filter { m in
            (m.status == .airborne || m.status == .launching) &&
            !updated.contains(where: { $0.googleEventId == m.googleEventId })
        }

        meetings = (updated + airborne).sorted { $0.startTime < $1.startTime }
        needsGroupRebuild = true
    }

    // MARK: - Flight group builder

    /// Cluster standby meetings whose starts are within 2 minutes of each other.
    func rebuildFlightGroups() {
        let standby = meetings.filter { $0.status == .standby }.sorted { $0.startTime < $1.startTime }
        var groups: [FlightGroup] = []
        var assigned = Set<UUID>()

        for anchor in standby {
            guard !assigned.contains(anchor.id) else { continue }

            let cluster = standby.filter { m in
                !assigned.contains(m.id) &&
                abs(m.startTime.timeIntervalSince(anchor.startTime)) < 120
            }
            let earliest = cluster.min(by: { $0.startTime < $1.startTime })?.startTime ?? anchor.startTime
            let sorted   = cluster.sorted { priorityScore(for: $0) > priorityScore(for: $1) }

            // Deterministic group ID so we can preserve launched state across rebuilds
            let gid = UUID.deterministicFromString(
                sorted.map { $0.id.uuidString }.sorted().joined()
            )
            let wasLaunched = flightGroups.first(where: { $0.id == gid })?.launched ?? false

            groups.append(FlightGroup(
                id: gid,
                meetings: sorted,
                earliestStart: earliest,
                launched: wasLaunched
            ))
            cluster.forEach { assigned.insert($0.id) }
        }

        flightGroups = groups
    }

    // MARK: - Conflict count

    var conflictCount: Int {
        flightGroups.filter { $0.isConflict && !$0.launched }.count
    }

    // MARK: - Manifest items for the popover

    var manifestItems: [ManifestItem] {
        var items: [ManifestItem] = []

        // Ordered groups — conflict groups first within the same time window, then solo
        let sorted = flightGroups.sorted { $0.earliestStart < $1.earliestStart }
        for group in sorted {
            let live = group.meetings
                .compactMap { m in meetings.first(where: { $0.id == m.id }) }
                .filter { !$0.isPastOrDone }
            guard !live.isEmpty else { continue }
            if group.isConflict {
                items.append(ManifestItem(content: .groupHeader(warningText: "⚠️ Same time")))
                for (rank, m) in live.enumerated() {
                    items.append(ManifestItem(content: .meeting(m, priorityRank: rank + 1)))
                }
            } else if let m = live.first {
                items.append(ManifestItem(content: .meeting(m, priorityRank: nil)))
            }
        }

        // Departed/missed meetings below the fold
        let departed = meetings
            .filter { $0.isPastOrDone }
            .sorted { $0.startTime < $1.startTime }
        for m in departed {
            items.append(ManifestItem(content: .meeting(m, priorityRank: nil)))
        }
        return items
    }

    /// Upcoming/active meetings first (by start time), then done/passed at the bottom.
    var menuOrderedMeetings: [Meeting] {
        let active = meetings.filter { !$0.isPastOrDone }.sorted { $0.startTime < $1.startTime }
        let done   = meetings.filter {  $0.isPastOrDone }.sorted { $0.startTime < $1.startTime }
        return active + done
    }

    // MARK: - Timer

    func start() {
        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            self?.tick()
        }
        RunLoop.main.add(timer!, forMode: .common)
    }

    func stop() {
        timer?.invalidate()
        timer = nil
    }

    private func tick() {
        let now      = Date()
        let lead     = TimeInterval(AppSettings.shared.leadTime)
        let settings = AppSettings.shared

        for i in meetings.indices where meetings[i].status == .standby && meetings[i].endTime < now {
            meetings[i].status = .departed
            needsGroupRebuild = true
        }

        if needsGroupRebuild { rebuildFlightGroups(); needsGroupRebuild = false }

        // Countdown to next standby meeting
        if let next = meetings.filter({ $0.status == .standby })
                               .min(by: { $0.startTime < $1.startTime }) {
            nextLaunchCountdown = max(0, next.startTime.timeIntervalSince(now) - lead)
        } else {
            nextLaunchCountdown = 0
        }

        // ── TIMER 1: Launch flight groups ──────────────────────────────────────
        for i in flightGroups.indices {
            guard !flightGroups[i].launched else { continue }

            let triggerTime = flightGroups[i].earliestStart.addingTimeInterval(-lead)
            guard now >= triggerTime else { continue }

            // Collect still-standby members from the live meetings array
            let tolaunch = flightGroups[i].meetings.compactMap { m -> Meeting? in
                guard let idx = meetings.firstIndex(where: { $0.id == m.id }),
                      meetings[idx].status == .standby else { return nil }
                return meetings[idx]
            }
            guard !tolaunch.isEmpty else {
                flightGroups[i].launched = true; continue
            }

            flightGroups[i].launched = true
            launchFlightGroupMeetings(tolaunch)
        }

        // ── TIMER 2: URL opening — priority order, 2 s stagger ─────────────────
        for group in flightGroups {
            guard settings.autoJoinMeetings else { break }
            var urlDelay = 0
            for meeting in group.meetings {          // already sorted by priority
                guard let idx = meetings.firstIndex(where: { $0.id == meeting.id }),
                      !meetings[idx].urlOpened else { continue }

                let trigger: Date? = {
                    switch settings.autoJoinTiming {
                    case .onTime:            return meeting.startTime
                    case .thirtySecondsLate: return meeting.startTime.addingTimeInterval(30)
                    case .manualOnly:        return nil
                    }
                }()
                guard let t = trigger, now >= t else { continue }

                meetings[idx].urlOpened = true
                if t >= appStartTime, let url = meeting.meetingLink {
                    let d = Double(urlDelay * 2)
                    DispatchQueue.main.asyncAfter(deadline: .now() + d) {
                        NSWorkspace.shared.open(url)
                    }
                    urlDelay += 1
                }
            }
        }
    }

    // MARK: - Launch helpers

    private func launchFlightGroupMeetings(_ toLaunch: [Meeting]) {
        if toLaunch.count == 1 {
            // Solo — existing single-jet path, zero changes
            guard let idx = meetings.firstIndex(where: { $0.id == toLaunch[0].id }) else { return }
            meetings[idx].status = .launching
            windowManager?.launchJet(meeting: meetings[idx]) {
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                    self.meetings[idx].status = .airborne
                }
            }
        } else {
            // Formation — mark all launching then hand off to WindowManager
            for m in toLaunch {
                if let idx = meetings.firstIndex(where: { $0.id == m.id }) {
                    meetings[idx].status = .launching
                }
            }
            windowManager?.launchFormation(toLaunch) {
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                    for m in toLaunch {
                        if let idx = self.meetings.firstIndex(where: { $0.id == m.id }) {
                            self.meetings[idx].status = .airborne
                        }
                    }
                }
            }
        }
    }

    func markDeparted(meetingId: UUID) {
        if let i = meetings.firstIndex(where: { $0.id == meetingId }) {
            meetings[i].status = .departed
        }
    }

    func markFormationDeparted(ids: [UUID]) {
        for id in ids { markDeparted(meetingId: id) }
    }

    /// Returns the 1-based priority rank of a meeting within its conflict group, or nil if solo.
    func conflictRank(for meeting: Meeting) -> Int? {
        for group in flightGroups where group.isConflict && !group.launched {
            if let idx = group.meetings.firstIndex(where: { $0.id == meeting.id }) {
                return idx + 1
            }
        }
        return nil
    }

    var parkedCount: Int    { meetings.filter { $0.status == .standby }.count }
    var airborneCount: Int  { meetings.filter { $0.status == .airborne || $0.status == .launching }.count }
    var completedCount: Int { meetings.filter { $0.status == .departed || $0.status == .missed }.count }
}
