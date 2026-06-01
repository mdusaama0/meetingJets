import SwiftUI

struct MenuBarPopoverView: View {
    @ObservedObject var scheduler: SchedulerService
    @ObservedObject var windowManager: WindowManager
    @EnvironmentObject var themeManager: ThemeManager
    @ObservedObject private var authService = GoogleAuthService.shared
    @ObservedObject private var settings    = AppSettings.shared

    var body: some View {
        let theme = themeManager.current
        ZStack {
            theme.backgroundPrimary

            // Route to theme-specific popover or sign-in
            Group {
                if settings.useDemoData || isSignedIn {
                    if theme.popoverStyle == .sticker {
                        StickerPopoverView(scheduler: scheduler, windowManager: windowManager)
                    } else {
                        ArcadePopoverView(scheduler: scheduler, windowManager: windowManager)
                    }
                } else {
                    switch authService.authState {
                    case .unknown, .signingIn:
                        loadingView
                    default:
                        SignInView()
                    }
                }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .clipShape(RoundedRectangle(cornerRadius: 14))
        .environmentObject(themeManager)
    }

    private var isSignedIn: Bool {
        if case .signedIn = authService.authState { return true }
        return false
    }

    private var loadingView: some View {
        let theme = themeManager.current
        return VStack(spacing: 12) {
            ProgressView()
                .progressViewStyle(.circular)
                .tint(theme.accent)
            Text("Checking account…")
                .font(themeManager.font(named: theme.fontMono, size: 10))
                .foregroundColor(theme.textMuted)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(theme.backgroundPrimary)
    }
}

// MARK: - ArcadePopoverView

struct ArcadePopoverView: View {
    @ObservedObject var scheduler: SchedulerService
    @ObservedObject var windowManager: WindowManager
    @EnvironmentObject var themeManager: ThemeManager
    @ObservedObject private var settings    = AppSettings.shared
    @ObservedObject private var authService = GoogleAuthService.shared
    @ObservedObject private var calService  = GoogleCalendarService.shared
    @State private var showSettings = false

    var body: some View {
        let theme = themeManager.current
        ZStack(alignment: .top) {
            theme.backgroundPrimary

            if showSettings {
                SettingsTabView(settings: settings, onBack: {
                    withAnimation(.easeInOut(duration: 0.2)) { showSettings = false }
                })
                .transition(.move(edge: .trailing).combined(with: .opacity))
            } else {
                ZStack(alignment: .topLeading) {
                    BackgroundEffectView(
                        effect: theme.backgroundEffect,
                        primaryColor: theme.backgroundPrimary,
                        accentColor: theme.accent
                    )
                    .allowsHitTesting(false)
                    mainContent
                }
                .transition(.move(edge: .leading).combined(with: .opacity))
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .clipShape(RoundedRectangle(cornerRadius: 14))
        .animation(.easeInOut(duration: 0.2), value: showSettings)
    }

    private var mainContent: some View {
        let theme = themeManager.current
        return ScrollView(.vertical, showsIndicators: false) {
            VStack(spacing: 12) {
                // Header
                HStack {
                    Image(systemName: "airplane")
                        .foregroundColor(theme.textPrimary)
                        .font(.system(size: 14, weight: .bold))
                    Text("MEETINGJETS ATC")
                        .font(themeManager.font(named: theme.fontHeader, size: 13, weight: .bold))
                        .foregroundColor(theme.textPrimary)
                    Spacer()
                    // Settings gear
                    Button(action: { withAnimation(.easeInOut(duration: 0.2)) { showSettings = true } }) {
                        Image(systemName: "gearshape.fill")
                            .font(.system(size: 14))
                            .foregroundColor(theme.accent)
                            .padding(6)
                            .background(theme.accent.opacity(0.15))
                            .clipShape(Circle())
                    }
                    .buttonStyle(.plain)
                    // Quit app
                    Button(action: { NSApplication.shared.terminate(nil) }) {
                        Image(systemName: "power")
                            .font(.system(size: 14))
                            .foregroundColor(theme.accent)
                            .padding(6)
                            .background(theme.accent.opacity(0.15))
                            .clipShape(Circle())
                    }
                    .buttonStyle(.plain)
                }
                .padding(.horizontal, 14)
                .padding(.top, 12)

                Divider().background(theme.accent.opacity(0.2))

                // COMMS strip (account + sync status)
                commsStrip

                Divider().background(theme.accent.opacity(0.2))

                HStack(alignment: .top, spacing: 12) {
                    RadarView(meetings: scheduler.meetings)
                        .frame(width: 120, height: 120)
                        .padding(4)
                    VStack(spacing: 8) {
                        StatusBoardView(scheduler: scheduler)
                    }
                }
                .padding(.horizontal, 14)

                Divider().background(theme.accent.opacity(0.2))

                VStack(alignment: .leading, spacing: 4) {
                    Text("── FLIGHT MANIFEST ──")
                        .font(themeManager.font(named: theme.fontMono, size: 9))
                        .foregroundColor(theme.textMuted)
                        .frame(maxWidth: .infinity, alignment: .center)
                    ForEach(scheduler.manifestItems) { item in
                        switch item.content {
                        case .groupHeader(let text):
                            Text(text)
                                .font(themeManager.font(named: theme.fontMono, size: 8, weight: .bold))
                                .foregroundColor(theme.warningColor)
                                .padding(.top, 4)
                        case .meeting(let meeting, let rank):
                            FlightManifestRow(meeting: meeting, priorityRank: rank)
                        }
                    }
                }
                .padding(.horizontal, 14)

                Divider().background(theme.accent.opacity(0.2))

                Button(action: { scheduler.launchAll() }) {
                    HStack {
                        Image(systemName: "paperplane.fill")
                        Text("LAUNCH ALL")
                            .font(themeManager.font(named: theme.fontMono, size: 11))
                    }
                    .foregroundColor(theme.statusActive)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 8)
                    .background(theme.statusActive.opacity(0.12))
                    .clipShape(RoundedRectangle(cornerRadius: 6))
                    .overlay(RoundedRectangle(cornerRadius: 6).stroke(theme.statusActive.opacity(0.4), lineWidth: 1))
                }
                .buttonStyle(.plain)
                .padding(.horizontal, 14)
                .padding(.bottom, 12)
            }
        }
    }

    @ViewBuilder
    private var commsStrip: some View {
        let theme = themeManager.current
        HStack(spacing: 8) {
            // Account dot + email
            if case .signedIn(let email) = authService.authState {
                Circle().fill(Color.green).frame(width: 6, height: 6)
                Text(email)
                    .font(themeManager.font(named: theme.fontMono, size: 9))
                    .foregroundColor(theme.textMuted)
                    .lineLimit(1)
                    .truncationMode(.middle)
            } else if settings.useDemoData {
                Circle().fill(theme.accent.opacity(0.5)).frame(width: 6, height: 6)
                Text("DEMO MODE")
                    .font(themeManager.font(named: theme.fontMono, size: 9))
                    .foregroundColor(theme.textMuted)
            }
            Spacer()
            // Sync status
            if calService.isFetching {
                ProgressView().progressViewStyle(.circular).scaleEffect(0.5).tint(theme.accent)
            } else if !settings.useDemoData {
                Text(calService.lastSyncDescription)
                    .font(themeManager.font(named: theme.fontMono, size: 8))
                    .foregroundColor(theme.textMuted)
                Button(action: { calService.manualRefresh() }) {
                    Image(systemName: "arrow.clockwise")
                        .font(.system(size: 9))
                        .foregroundColor(theme.accent)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 4)
    }
}

// MARK: - FlightManifestRow

struct FlightManifestRow: View {
    let meeting: Meeting
    var priorityRank: Int? = nil
    @EnvironmentObject var themeManager: ThemeManager
    @ObservedObject private var calService = GoogleCalendarService.shared

    var statusColor: Color {
        let t = themeManager.current
        switch meeting.status {
        case .standby:          return t.statusWaiting
        case .launching, .airborne: return t.statusActive
        case .departed, .missed: return t.statusDone
        }
    }

    var statusText: String {
        let t = themeManager.current
        switch meeting.status {
        case .standby:  return t.labelParked
        case .launching: return t.labelLaunched
        case .airborne: return t.labelAirborne
        case .departed, .missed: return t.labelCompleted
        }
    }

    var isHighlighted: Bool { calService.highlightedMeetingIds.contains(meeting.id) }
    var showTimeBadge: Bool { calService.updatedTimeMeetingIds.contains(meeting.id) }

    var body: some View {
        let theme = themeManager.current
        HStack(spacing: 8) {
            Circle().fill(meeting.color).frame(width: 8, height: 8)

            // Time + optional "Updated" badge + priority rank
            HStack(spacing: 4) {
                if let rank = priorityRank {
                    Text("①②③④⑤".map { String($0) }[min(rank - 1, 4)])
                        .font(.system(size: 9))
                        .foregroundColor(theme.warningColor)
                }
                Text(meeting.timeString)
                    .font(themeManager.font(named: theme.fontMono, size: 10))
                    .foregroundColor(priorityRank != nil ? theme.warningColor : theme.textPrimary.opacity(0.7))
                if showTimeBadge {
                    Text("↑")
                        .font(.system(size: 8, weight: .bold))
                        .foregroundColor(theme.accent)
                        .transition(.scale.combined(with: .opacity))
                }
            }
            .frame(width: 60, alignment: .leading)

            Text(meeting.title)
                .font(themeManager.font(named: theme.fontMono, size: 10))
                .foregroundColor(theme.textSecondary)
                .lineLimit(1)

            if let url = meeting.meetingLink,
               meeting.status != .departed, meeting.status != .missed {
                Button(action: { NSWorkspace.shared.open(url) }) {
                    HStack(spacing: 3) {
                        Image(systemName: "video.fill")
                            .font(.system(size: 7))
                        Text("JOIN")
                            .font(themeManager.font(named: theme.fontMono, size: 7, weight: .bold))
                    }
                    .foregroundColor(.white)
                    .padding(.horizontal, 5)
                    .padding(.vertical, 3)
                    .background(theme.accent)
                    .clipShape(RoundedRectangle(cornerRadius: 4))
                }
                .buttonStyle(.plain)
            }

            Spacer()

            Text(statusText)
                .font(themeManager.font(named: theme.fontMono, size: 9))
                .foregroundColor(statusColor)
                .padding(.horizontal, 5)
                .padding(.vertical, 2)
                .background(statusColor.opacity(0.1))
                .clipShape(RoundedRectangle(cornerRadius: 3))
                .lineLimit(1)
        }
        .padding(.horizontal, 6)
        .padding(.vertical, 3)
        .background(
            RoundedRectangle(cornerRadius: 5)
                .fill(isHighlighted ? themeManager.current.accent.opacity(0.12) : Color.clear)
                .animation(.easeInOut(duration: 0.5), value: isHighlighted)
        )
        .padding(.horizontal, -6)  // cancel the visual padding so rows stay left-aligned
    }
}
