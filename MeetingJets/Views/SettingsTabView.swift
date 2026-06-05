import SwiftUI

struct SettingsTabView: View {
    @EnvironmentObject var themeManager: ThemeManager
    @ObservedObject var settings: AppSettings
    @ObservedObject private var authService   = GoogleAuthService.shared
    @ObservedObject private var calService    = GoogleCalendarService.shared
    @ObservedObject private var loginManager  = LaunchAtLoginManager.shared
    @State private var showSignOutAlert = false
    @State private var showExitDemoAlert = false
    @State private var showAbout = false
    var onBack: () -> Void

    var body: some View {
        let isSticker = themeManager.current.popoverStyle == .sticker
        let theme = themeManager.current

        ScrollView(.vertical, showsIndicators: false) {
            VStack(alignment: .leading, spacing: 0) {
                // ── Header ──────────────────────────────────────
                HStack(alignment: .center) {
                    Button(action: onBack) {
                        HStack(spacing: 4) {
                            Image(systemName: "chevron.left")
                                .font(.system(size: 12, weight: .semibold))
                            Text(isSticker ? "Back" : "BACK")
                                .font(isSticker
                                    ? .custom("Marker Felt Wide", size: 13)
                                    : .system(size: 11, weight: .semibold, design: .monospaced))
                        }
                        .foregroundColor(theme.accent)
                    }
                    .buttonStyle(.plain)
                    Spacer()
                    Text(isSticker ? "Settings" : "SETTINGS")
                        .font(isSticker
                            ? .custom("Marker Felt Wide", size: 16)
                            : .system(size: 13, weight: .bold, design: .monospaced))
                        .foregroundColor(theme.textPrimary)
                    Spacer()
                    Color.clear.frame(width: 50)
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 8)

                Divider().opacity(0.25).padding(.horizontal, 16)

                // ── Account section ──────────────────────────────
                accountSection(isSticker: isSticker)

                // ── Theme section ────────────────────────────────
                sectionHeader(isSticker ? "Theme" : "THEME").padding(.top, 10)
                HStack(spacing: 10) {
                    ForEach(ThemeManager.allThemes, id: \.id) { t in
                        StickerThemeCard(theme: t, isActive: theme.id == t.id)
                            .onTapGesture { themeManager.select(t) }
                    }
                }
                .padding(.horizontal, 16).padding(.top, 8)

                // ── Calendar section ─────────────────────────────
                if case .signedIn = authService.authState {
                    calendarSection(isSticker: isSticker)
                }

                // ── Launch section ───────────────────────────────
                launchSection(isSticker: isSticker)

                // ── Animations section ───────────────────────────
                sectionHeader(isSticker ? "Animations" : "ANIMATIONS").padding(.top, 16)
                HStack(spacing: 12) {
                    ZStack {
                        RoundedRectangle(cornerRadius: 10).fill(theme.accent.opacity(0.12)).frame(width: 40, height: 40)
                        Image(systemName: "airplane").font(.system(size: 18)).foregroundColor(theme.accent)
                    }
                    VStack(alignment: .leading, spacing: 2) {
                        Text(isSticker ? "Jet Fly Animation" : "JET FLY ANIMATION")
                            .font(isSticker ? .custom("Marker Felt Wide", size: 13) : .system(size: 11, weight: .bold, design: .monospaced))
                            .foregroundColor(theme.textPrimary)
                        Text("Show jet flying across screen")
                            .font(isSticker ? .custom("Marker Felt Wide", size: 10) : .system(size: 9, design: .monospaced))
                            .foregroundColor(theme.textMuted)
                    }
                    Spacer()
                    OnOffToggle(isOn: $settings.isFlyEnabled, accent: theme.accent)
                }
                .padding(.horizontal, 16).padding(.top, 10).padding(.bottom, 4)

                // ── Dock Position ────────────────────────────────
                sectionHeader(isSticker ? "Dock Position" : "DOCK POSITION").padding(.top, 16)
                HStack(spacing: 8) {
                    ForEach(DockPosition.allCases, id: \.self) { pos in
                        Button(action: { settings.dockPosition = pos }) {
                            VStack(spacing: 4) {
                                Image(systemName: pos.icon).font(.system(size: 15))
                                Text(isSticker ? pos.label : pos.label.uppercased())
                                    .font(isSticker ? .custom("Marker Felt Wide", size: 9) : .system(size: 8, weight: .semibold, design: .monospaced))
                            }
                            .foregroundColor(settings.dockPosition == pos ? theme.accent : theme.textMuted)
                            .frame(maxWidth: .infinity).padding(.vertical, 8)
                            .background(RoundedRectangle(cornerRadius: 8).fill(settings.dockPosition == pos ? theme.accent.opacity(0.12) : Color.clear))
                            .overlay(RoundedRectangle(cornerRadius: 8).stroke(settings.dockPosition == pos ? theme.accent.opacity(0.5) : theme.textMuted.opacity(0.2), lineWidth: 1))
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, 16).padding(.top, 10)

                // ── Data section ─────────────────────────────────
                dataSection(isSticker: isSticker)

                // ── System section ────────────────────────────────
                systemSection(isSticker: isSticker)
                    .padding(.bottom, 20)
            }
        }
        .frame(maxWidth: .infinity, alignment: .topLeading)
        .background(themeManager.current.backgroundPrimary)
        .alert("Sign out?", isPresented: $showSignOutAlert) {
            Button("Sign Out", role: .destructive) { GoogleAuthService.shared.signOut() }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("Your jets will be grounded.")
        }
        .alert("Exit demo mode?", isPresented: $showExitDemoAlert) {
            Button("Exit Demo", role: .destructive) { settings.useDemoData = false }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("Demo jets will be cleared. Sign in to load your real meetings.")
        }
    }

    // MARK: - Sub-sections

    @ViewBuilder
    private func accountSection(isSticker: Bool) -> some View {
        let theme = themeManager.current
        sectionHeader(isSticker ? "Account" : "ACCOUNT").padding(.top, 10)

        VStack(spacing: 8) {
            if case .signedIn(let email) = authService.authState {
                HStack(spacing: 8) {
                    Circle().fill(Color.green).frame(width: 8, height: 8)
                    Text(email)
                        .font(isSticker ? .custom("Marker Felt Wide", size: 11) : themeManager.font(named: theme.fontMono, size: 10))
                        .foregroundColor(theme.textPrimary)
                        .lineLimit(1).truncationMode(.middle)
                    Spacer()
                    Button("Sign Out") { showSignOutAlert = true }
                        .font(isSticker ? .custom("Marker Felt Wide", size: 10) : .system(size: 9, design: .monospaced))
                        .foregroundColor(.red)
                        .buttonStyle(.plain)
                }
            } else {
                HStack(spacing: 8) {
                    Circle().fill(theme.textMuted.opacity(0.5)).frame(width: 8, height: 8)
                    Text(settings.useDemoData ? "Demo mode" : "Not signed in")
                        .font(isSticker ? .custom("Marker Felt Wide", size: 11) : themeManager.font(named: theme.fontMono, size: 10))
                        .foregroundColor(theme.textMuted)
                    Spacer()
                    if settings.useDemoData {
                        Button("Exit Demo") { showExitDemoAlert = true }
                            .font(isSticker ? .custom("Marker Felt Wide", size: 10) : .system(size: 9, design: .monospaced))
                            .foregroundColor(.red)
                            .buttonStyle(.plain)
                    }
                }
            }
        }
        .padding(.horizontal, 16).padding(.top, 8)
    }

    @ViewBuilder
    private func calendarSection(isSticker: Bool) -> some View {
        sectionHeader(isSticker ? "Calendars" : "CALENDARS").padding(.top, 16)
        CalendarPickerView()
            .padding(.horizontal, 16).padding(.top, 8)
    }

    @ViewBuilder
    private func launchSection(isSticker: Bool) -> some View {
        let theme = themeManager.current
        sectionHeader(isSticker ? "Launch Timing" : "LAUNCH TIMING").padding(.top, 16)

        VStack(alignment: .leading, spacing: 10) {
            // Lead time picker
            VStack(alignment: .leading, spacing: 6) {
                Text(isSticker ? "Notify before meeting" : "NOTIFY BEFORE MEETING")
                    .font(isSticker ? .custom("Marker Felt Wide", size: 11) : .system(size: 9, weight: .semibold, design: .monospaced))
                    .foregroundColor(theme.textMuted)

                HStack(spacing: 6) {
                    ForEach([0, 30, 60, 120, 300], id: \.self) { secs in
                        Button(action: { settings.leadTime = secs }) {
                            Text(leadLabel(secs, isSticker: isSticker))
                                .font(isSticker ? .custom("Marker Felt Wide", size: 9) : .system(size: 8, weight: .semibold, design: .monospaced))
                                .foregroundColor(settings.leadTime == secs ? theme.accent : theme.textMuted)
                                .padding(.horizontal, 6).padding(.vertical, 4)
                                .background(RoundedRectangle(cornerRadius: 6).fill(settings.leadTime == secs ? theme.accent.opacity(0.12) : Color.clear))
                                .overlay(RoundedRectangle(cornerRadius: 6).stroke(settings.leadTime == secs ? theme.accent.opacity(0.5) : theme.textMuted.opacity(0.2), lineWidth: 1))
                        }
                        .buttonStyle(.plain)
                    }
                }
            }

            Divider().opacity(0.2)

            // Auto-join toggle
            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(isSticker ? "Auto-join meetings" : "AUTO-JOIN MEETINGS")
                        .font(isSticker ? .custom("Marker Felt Wide", size: 11) : themeManager.font(named: theme.fontMono, size: 10))
                        .foregroundColor(theme.textPrimary)
                    Text("Opens the meeting link when the jet launches")
                        .font(isSticker ? .custom("Marker Felt Wide", size: 9) : .system(size: 8, design: .monospaced))
                        .foregroundColor(theme.textMuted)
                }
                Spacer()
                OnOffToggle(isOn: $settings.autoJoinMeetings, accent: theme.accent)
            }

            // Open link timing — only when auto-join is on
            if settings.autoJoinMeetings {
                VStack(alignment: .leading, spacing: 6) {
                    Text(isSticker ? "Open link" : "OPEN LINK")
                        .font(isSticker ? .custom("Marker Felt Wide", size: 11) : .system(size: 9, weight: .semibold, design: .monospaced))
                        .foregroundColor(theme.textMuted)

                    HStack(spacing: 6) {
                        ForEach(AutoJoinTiming.allCases, id: \.self) { timing in
                            Button(action: { settings.autoJoinTiming = timing }) {
                                Text(timing.label)
                                    .font(isSticker ? .custom("Marker Felt Wide", size: 9) : .system(size: 8, weight: .semibold, design: .monospaced))
                                    .foregroundColor(settings.autoJoinTiming == timing ? theme.accent : theme.textMuted)
                                    .padding(.horizontal, 6).padding(.vertical, 4)
                                    .background(RoundedRectangle(cornerRadius: 6).fill(settings.autoJoinTiming == timing ? theme.accent.opacity(0.12) : Color.clear))
                                    .overlay(RoundedRectangle(cornerRadius: 6).stroke(settings.autoJoinTiming == timing ? theme.accent.opacity(0.5) : theme.textMuted.opacity(0.2), lineWidth: 1))
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
                .transition(.opacity.combined(with: .move(edge: .top)))
            }
        }
        .animation(.easeInOut(duration: 0.15), value: settings.autoJoinMeetings)
        .padding(.horizontal, 16).padding(.top, 8)
    }

    @ViewBuilder
    private func dataSection(isSticker: Bool) -> some View {
        let theme = themeManager.current
        sectionHeader(isSticker ? "Data" : "DATA").padding(.top, 16)

        VStack(alignment: .leading, spacing: 8) {
            // Demo data toggle
            HStack {
                Text(isSticker ? "Use demo data" : "USE DEMO DATA")
                    .font(isSticker ? .custom("Marker Felt Wide", size: 11) : themeManager.font(named: theme.fontMono, size: 10))
                    .foregroundColor(theme.textPrimary)
                Spacer()
                OnOffToggle(isOn: $settings.useDemoData, accent: theme.accent)
            }

            // Notify on changes toggle
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text(isSticker ? "Notify on changes" : "NOTIFY ON CHANGES")
                        .font(isSticker ? .custom("Marker Felt Wide", size: 11) : themeManager.font(named: theme.fontMono, size: 10))
                        .foregroundColor(theme.textPrimary)
                    Text("Alert when a meeting is rescheduled")
                        .font(isSticker ? .custom("Marker Felt Wide", size: 9) : .system(size: 8, design: .monospaced))
                        .foregroundColor(theme.textMuted)
                }
                Spacer()
                OnOffToggle(isOn: $settings.notifyOnChanges, accent: theme.accent)
            }

            if case .signedIn = authService.authState, !settings.useDemoData {
                HStack(spacing: 8) {
                    SyncDotView()
                    Text("Synced \(calService.lastSyncDescription)")
                        .font(isSticker ? .custom("Marker Felt Wide", size: 10) : themeManager.font(named: theme.fontMono, size: 9))
                        .foregroundColor(syncStatusColor(theme: theme))
                    Spacer()
                    Button(action: { calService.manualRefresh() }) {
                        HStack(spacing: 4) {
                            Image(systemName: "arrow.clockwise").font(.system(size: 10))
                            Text(isSticker ? "Refresh" : "REFRESH")
                                .font(isSticker ? .custom("Marker Felt Wide", size: 10) : .system(size: 9, design: .monospaced))
                        }
                        .foregroundColor(theme.accent)
                        .padding(.horizontal, 8).padding(.vertical, 4)
                        .background(theme.accent.opacity(0.12))
                        .clipShape(RoundedRectangle(cornerRadius: 6))
                    }
                    .buttonStyle(.plain)
                    .disabled(calService.syncStatus == .syncing)
                }
                if let err = calService.fetchError {
                    Text(err).font(.system(size: 9)).foregroundColor(.red).lineLimit(2)
                }
            }
        }
        .padding(.horizontal, 16).padding(.top, 8)
    }

    @ViewBuilder
    private func systemSection(isSticker: Bool) -> some View {
        let theme = themeManager.current
        sectionHeader(isSticker ? "System" : "SYSTEM").padding(.top, 16)

        VStack(alignment: .leading, spacing: 10) {
            // Launch at login
            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(isSticker ? "Launch at login" : "LAUNCH AT LOGIN")
                        .font(isSticker ? .custom("Marker Felt Wide", size: 11) : themeManager.font(named: theme.fontMono, size: 10))
                        .foregroundColor(theme.textPrimary)
                    Text("Start MeetingJets when you log in")
                        .font(isSticker ? .custom("Marker Felt Wide", size: 9) : .system(size: 8, design: .monospaced))
                        .foregroundColor(theme.textMuted)
                }
                Spacer()
                OnOffToggle(isOn: Binding(
                    get: { loginManager.isEnabled },
                    set: { loginManager.toggle($0) }
                ), accent: theme.accent)
            }
            if let err = loginManager.errorMessage {
                Text(err)
                    .font(.system(size: 8))
                    .foregroundColor(theme.accent.opacity(0.8))
                    .fixedSize(horizontal: false, vertical: true)
            }

            Divider().opacity(0.2)

            // Show in Dock
            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(isSticker ? "Show in Dock" : "SHOW IN DOCK")
                        .font(isSticker ? .custom("Marker Felt Wide", size: 11) : themeManager.font(named: theme.fontMono, size: 10))
                        .foregroundColor(theme.textPrimary)
                    Text("Show app icon in the macOS Dock")
                        .font(isSticker ? .custom("Marker Felt Wide", size: 9) : .system(size: 8, design: .monospaced))
                        .foregroundColor(theme.textMuted)
                }
                Spacer()
                OnOffToggle(isOn: $settings.showInDock, accent: theme.accent)
            }

            Divider().opacity(0.2)

            // About button
            Button(action: { showAbout = true }) {
                HStack {
                    Image(systemName: "info.circle")
                        .font(.system(size: 12))
                    Text(isSticker ? "About MeetingJets" : "ABOUT MEETINGJETS")
                        .font(isSticker ? .custom("Marker Felt Wide", size: 11) : themeManager.font(named: theme.fontMono, size: 10))
                }
                .foregroundColor(theme.accent)
            }
            .buttonStyle(.plain)
            .sheet(isPresented: $showAbout) {
                AboutView().environmentObject(themeManager)
            }
        }
        .padding(.horizontal, 16).padding(.top, 8)
    }

    private func syncStatusColor(theme: any AppTheme) -> Color {
        switch calService.syncStatus {
        case .error:   return .red
        case .offline: return .orange
        default:       return theme.textMuted
        }
    }

    // MARK: - Helpers

    private func leadLabel(_ secs: Int, isSticker: Bool) -> String {
        switch secs {
        case 0:   return isSticker ? "At start" : "NOW"
        case 30:  return "30s"
        case 60:  return "1m"
        case 120: return "2m"
        case 300: return "5m"
        default:  return "\(secs)s"
        }
    }

    @ViewBuilder
    private func sectionHeader(_ title: String) -> some View {
        Text(title)
            .font(themeManager.current.popoverStyle == .sticker
                ? .custom("Marker Felt Wide", size: 11)
                : .system(size: 9, weight: .semibold, design: .monospaced))
            .foregroundColor(themeManager.current.textMuted)
            .padding(.horizontal, 16)
    }
}

// MARK: - Custom ON/OFF toggle

struct OnOffToggle: View {
    @Binding var isOn: Bool
    let accent: Color

    var body: some View {
        Button(action: { withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) { isOn.toggle() } }) {
            ZStack {
                Capsule()
                    .fill(isOn ? accent : Color(hex: "#AAAAAA").opacity(0.4))
                    .frame(width: 62, height: 30)
                HStack(spacing: 0) {
                    Text("ON")
                        .font(.system(size: 9, weight: .bold, design: .monospaced))
                        .foregroundColor(isOn ? .white : .clear)
                        .frame(width: 31)
                    Text("OFF")
                        .font(.system(size: 9, weight: .bold, design: .monospaced))
                        .foregroundColor(isOn ? .clear : Color(hex: "#555555"))
                        .frame(width: 31)
                }
                .frame(width: 62)
                Circle()
                    .fill(.white)
                    .frame(width: 24, height: 24)
                    .shadow(color: .black.opacity(0.2), radius: 2, x: 0, y: 1)
                    .offset(x: isOn ? 16 : -16)
            }
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Sync status dot

struct SyncDotView: View {
    @ObservedObject private var calService = GoogleCalendarService.shared
    @State private var pulse = false

    var dotColor: Color {
        switch calService.syncStatus {
        case .success:           return .green
        case .error:             return .red
        case .offline:           return .orange
        case .syncing, .idle:    return .gray
        }
    }

    var body: some View {
        Circle()
            .fill(dotColor)
            .frame(width: 7, height: 7)
            .scaleEffect(pulse ? 1.5 : 1.0)
            .opacity(pulse ? 0.5 : 1.0)
            .animation(.easeInOut(duration: 0.5), value: pulse)
            .onChange(of: calService.syncStatus) { status in
                if status == .success {
                    pulse = true
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { pulse = false }
                }
            }
    }
}

struct StickerThemeCard: View {
    let theme: any AppTheme
    let isActive: Bool
    @EnvironmentObject var themeManager: ThemeManager

    var body: some View {
        VStack(spacing: 6) {
            ZStack {
                RoundedRectangle(cornerRadius: 12)
                    .fill(LinearGradient(colors: [theme.backgroundPrimary, theme.backgroundSecondary],
                                        startPoint: .topLeading, endPoint: .bottomTrailing))
                Text(theme.icon).font(.system(size: 24))
                if isActive {
                    RoundedRectangle(cornerRadius: 12).stroke(theme.accent, lineWidth: 2.5)
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 12)).foregroundColor(theme.accent)
                        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topTrailing)
                        .padding(6)
                }
            }
            .frame(height: 64)
            .overlay(RoundedRectangle(cornerRadius: 12).stroke(isActive ? theme.accent : Color.gray.opacity(0.25), lineWidth: isActive ? 2.5 : 1))
            Text(theme.displayName)
                .font(.custom("Marker Felt Wide", size: 11))
                .foregroundColor(isActive ? themeManager.current.textPrimary : themeManager.current.textMuted)
                .lineLimit(1)
        }
    }
}
