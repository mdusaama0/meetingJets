import SwiftUI

struct RunwayDockView: View {
    @ObservedObject var scheduler: SchedulerService
    @ObservedObject var windowManager: WindowManager
    @EnvironmentObject var themeManager: ThemeManager
    @ObservedObject private var settings = AppSettings.shared

    var parkedMeetings: [Meeting] {
        scheduler.meetings.filter { $0.status == .standby }
    }

    var body: some View {
        let theme = themeManager.current
        ZStack {
            RoundedRectangle(cornerRadius: 14)
                .fill(theme.backgroundDock)
                .overlay(
                    RoundedRectangle(cornerRadius: 14)
                        .stroke(theme.accent.opacity(0.5), lineWidth: 1.5)
                )

            BackgroundEffectView(
                effect: theme.backgroundEffect,
                primaryColor: theme.backgroundPrimary,
                accentColor: theme.accent
            )
            .clipShape(RoundedRectangle(cornerRadius: 14))
            .opacity(0.6)
            .allowsHitTesting(false)

            if settings.dockPosition.isHorizontal {
                horizontalContent(theme: theme)
            } else {
                verticalContent(theme: theme)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .clipShape(RoundedRectangle(cornerRadius: 14))
    }

    @ViewBuilder
    private func horizontalContent(theme: any AppTheme) -> some View {
        HStack(spacing: 0) {
            // Compact left header strip
            VStack(spacing: 3) {
                Image(systemName: "airplane")
                    .font(.system(size: 12, weight: .bold))
                    .foregroundColor(theme.textPrimary.opacity(0.85))
                    .rotationEffect(.degrees(-45))
                Text("ATC")
                    .font(themeManager.font(named: theme.fontMono, size: 6))
                    .foregroundColor(theme.textMuted)
            }
            .frame(width: 32)
            .padding(.leading, 4)

            Rectangle()
                .fill(theme.accent.opacity(0.3))
                .frame(width: 1)
                .padding(.vertical, 10)

            if parkedMeetings.isEmpty {
                HStack {
                    Spacer()
                    VStack(spacing: 4) {
                        Image(systemName: "checkmark.seal.fill")
                            .foregroundColor(theme.statusDone)
                            .font(.system(size: 14))
                        Text("ALL CLEAR")
                            .font(themeManager.font(named: theme.fontMono, size: 7))
                            .foregroundColor(theme.textMuted)
                    }
                    Spacer()
                }
            } else {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 0) {
                        ForEach(Array(parkedMeetings.enumerated()), id: \.element.id) { idx, meeting in
                            HorizontalJetCell(
                                meeting: meeting,
                                bobbingDelay: Double(idx) * 0.4,
                                conflictRank: scheduler.conflictRank(for: meeting),
                                onTap: {
                                    if let url = meeting.meetingLink { NSWorkspace.shared.open(url) }
                                    else { windowManager.manualLaunch(meeting: meeting) }
                                },
                                onHoverIn: { windowManager.showTooltip(for: meeting) },
                                onHoverOut: { windowManager.scheduleHideTooltip() }
                            )
                            if idx < parkedMeetings.count - 1 {
                                Rectangle()
                                    .fill(theme.accent.opacity(0.25))
                                    .frame(width: 1)
                                    .padding(.vertical, 14)
                            }
                        }
                    }
                    .padding(.horizontal, 6)
                }
            }
        }
    }

    @ViewBuilder
    private func verticalContent(theme: any AppTheme) -> some View {
        VStack(spacing: 0) {
            // Header
            VStack(spacing: 2) {
                Image(systemName: "airplane")
                    .font(.system(size: 13, weight: .bold))
                    .foregroundColor(theme.textPrimary.opacity(0.85))
                Text(theme.runwayLabel.split(separator: "•").first.map { String($0).trimmingCharacters(in: .whitespaces) } ?? theme.runwayLabel)
                    .font(themeManager.font(named: theme.fontMono, size: 7))
                    .foregroundColor(theme.textPrimary.opacity(0.7))
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
                if theme.runwayLabel.contains("•") {
                    Text(theme.runwayLabel.split(separator: "•").last.map { String($0).trimmingCharacters(in: .whitespaces) } ?? "")
                        .font(themeManager.font(named: theme.fontMono, size: 6))
                        .foregroundColor(theme.textMuted)
                        .lineLimit(1)
                        .minimumScaleFactor(0.6)
                }
            }
            .padding(.top, 10)
            .padding(.bottom, 5)
            .padding(.horizontal, 4)

            DockDashes()
                .padding(.horizontal, 10)
                .padding(.bottom, 5)

            Rectangle()
                .fill(theme.accent.opacity(0.3))
                .frame(height: 1)
                .padding(.horizontal, 8)

            if parkedMeetings.isEmpty {
                Spacer()
                VStack(spacing: 5) {
                    Image(systemName: "checkmark.seal.fill")
                        .foregroundColor(theme.statusDone)
                        .font(.system(size: 16))
                    Text("ALL\nCLEAR")
                        .font(themeManager.font(named: theme.fontMono, size: 7))
                        .foregroundColor(theme.textMuted)
                        .multilineTextAlignment(.center)
                }
                Spacer()
            } else {
                ScrollView(.vertical, showsIndicators: false) {
                    VStack(spacing: 0) {
                        ForEach(Array(parkedMeetings.enumerated()), id: \.element.id) { idx, meeting in
                            VerticalJetCell(
                                meeting: meeting,
                                bobbingDelay: Double(idx) * 0.4,
                                conflictRank: scheduler.conflictRank(for: meeting),
                                onTap: {
                                    if let url = meeting.meetingLink { NSWorkspace.shared.open(url) }
                                    else { windowManager.manualLaunch(meeting: meeting) }
                                },
                                onHoverIn: { windowManager.showTooltip(for: meeting) },
                                onHoverOut: { windowManager.scheduleHideTooltip() }
                            )
                            if idx < parkedMeetings.count - 1 {
                                Rectangle()
                                    .fill(theme.accent.opacity(0.25))
                                    .frame(height: 1)
                                    .padding(.horizontal, 12)
                            }
                        }
                    }
                    .padding(.vertical, 6)
                }
            }

            Rectangle()
                .fill(theme.accent.opacity(0.3))
                .frame(height: 1)
                .padding(.horizontal, 8)

            DockDashes()
                .padding(.horizontal, 10)
                .padding(.top, 5)
                .padding(.bottom, 8)
        }
    }
}

struct DockDashes: View {
    @EnvironmentObject var themeManager: ThemeManager
    var body: some View {
        HStack(spacing: 4) {
            ForEach(0..<5, id: \.self) { _ in
                Rectangle()
                    .fill(themeManager.current.runwayMarkingColor.opacity(0.7))
                    .frame(width: 10, height: 3)
                    .cornerRadius(1)
            }
        }
    }
}

struct HorizontalJetCell: View {
    let meeting: Meeting
    let bobbingDelay: Double
    let conflictRank: Int?         // nil = no conflict
    let onTap: () -> Void
    let onHoverIn: () -> Void
    let onHoverOut: () -> Void

    @State private var isHovered = false
    @State private var pulse = false
    @EnvironmentObject var themeManager: ThemeManager
    @ObservedObject private var calService = GoogleCalendarService.shared

    private var isHighlighted: Bool { calService.highlightedMeetingIds.contains(meeting.id) }
    private var isRemoving:    Bool { calService.removingMeetingIds.contains(meeting.id) }
    private var isNew:         Bool { calService.newMeetingIds.contains(meeting.id) }

    var body: some View {
        let theme = themeManager.current
        let isSticker = theme.popoverStyle == .sticker
        VStack(spacing: 3) {
            ZStack(alignment: .topTrailing) {
                if isSticker && !meeting.imageName.isEmpty {
                    let jetName = meeting.imageName.replacingOccurrences(of: "biplane-", with: "jet-")
                    Image(jetName)
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                        .frame(width: 50)
                        .scaleEffect(isHovered ? 1.06 : 1.0)
                        .animation(.spring(response: 0.25, dampingFraction: 0.6), value: isHovered)
                } else {
                    JetView(
                        meeting: meeting,
                        size: CGSize(width: 60, height: 30),
                        onTap: onTap,
                        bobbingDelay: bobbingDelay
                    )
                    .scaleEffect(isHovered ? 1.08 : 1.0)
                    .animation(.spring(response: 0.25, dampingFraction: 0.6), value: isHovered)
                }
                if meeting.meetingLink != nil {
                    LinkBadge(accent: theme.accent)
                        .offset(x: 4, y: -4)
                }
            }

            Text(meeting.title)
                .font(isSticker
                    ? .custom("Marker Felt Wide", size: 9)
                    : themeManager.font(named: theme.fontMono, size: 7, weight: .semibold))
                .foregroundColor(isHovered ? meeting.color : meeting.color.opacity(0.85))
                .lineLimit(2)
                .multilineTextAlignment(.center)
                .frame(maxWidth: 88)
                .animation(.easeInOut(duration: 0.15), value: isHovered)

            Text(meeting.timeString)
                .font(isSticker
                    ? .custom("Marker Felt Wide", size: 8)
                    : themeManager.font(named: theme.fontMono, size: 7))
                .foregroundColor(isHovered ? theme.textPrimary : theme.textPrimary.opacity(0.7))
                .animation(.easeInOut(duration: 0.15), value: isHovered)
        }
        .frame(width: 92)
        .padding(.vertical, 8)
        .contentShape(Rectangle())
        .background(
            RoundedRectangle(cornerRadius: 8)
                .fill(isHovered ? meeting.color.opacity(0.08) : Color.clear)
                .animation(.easeInOut(duration: 0.15), value: isHovered)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 8)
                .stroke(isHighlighted ? themeManager.current.accent : themeManager.current.warningColor,
                        lineWidth: (isHighlighted || (conflictRank != nil && pulse)) ? 2 : 0)
                .opacity(isHighlighted ? 0.9 : (conflictRank != nil ? (pulse ? 0.9 : 0.3) : 0))
                .animation(.easeInOut(duration: 0.4).repeatCount(3, autoreverses: true), value: isHighlighted)
                .animation(.easeInOut(duration: 0.75).repeatForever(autoreverses: true), value: pulse)
        )
        .opacity(isRemoving ? 0 : 1)
        .offset(x: isRemoving ? -12 : (isNew ? 20 : 0))
        .animation(.easeOut(duration: 0.4), value: isRemoving)
        .animation(.spring(response: 0.4), value: isNew)
        .onTapGesture { onTap() }
        .cursor(.pointingHand)
        .onHover { inside in
            isHovered = inside
            if inside { onHoverIn() } else { onHoverOut() }
        }
        .onAppear { if conflictRank != nil { pulse = true } }
        .onChange(of: conflictRank) { rank in pulse = (rank != nil) }
    }
}

struct VerticalJetCell: View {
    let meeting: Meeting
    let bobbingDelay: Double
    let conflictRank: Int?
    let onTap: () -> Void
    let onHoverIn: () -> Void
    let onHoverOut: () -> Void

    @State private var isHovered = false
    @State private var pulse = false
    @EnvironmentObject var themeManager: ThemeManager
    @ObservedObject private var calService = GoogleCalendarService.shared

    private var isHighlighted: Bool { calService.highlightedMeetingIds.contains(meeting.id) }
    private var isRemoving:    Bool { calService.removingMeetingIds.contains(meeting.id) }
    private var isNew:         Bool { calService.newMeetingIds.contains(meeting.id) }

    var body: some View {
        let theme = themeManager.current
        let isSticker = theme.popoverStyle == .sticker
        VStack(spacing: isSticker ? 4 : 3) {
            Text(meeting.title)
                .font(isSticker
                    ? .custom("Marker Felt Wide", size: 10)
                    : themeManager.font(named: theme.fontMono, size: 7, weight: .semibold))
                .foregroundColor(isHovered ? meeting.color : meeting.color.opacity(0.85))
                .lineLimit(2)
                .multilineTextAlignment(.center)
                .frame(maxWidth: .infinity)
                .padding(.horizontal, 4)
                .animation(.easeInOut(duration: 0.15), value: isHovered)

            ZStack(alignment: .topTrailing) {
                if isSticker && !meeting.imageName.isEmpty {
                    let jetName = meeting.imageName.replacingOccurrences(of: "biplane-", with: "jet-")
                    Image(jetName)
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                        .frame(width: 54)
                        .scaleEffect(isHovered ? 1.06 : 1.0)
                        .animation(.spring(response: 0.25, dampingFraction: 0.6), value: isHovered)
                        .onTapGesture { onTap() }
                        .cursor(.pointingHand)
                } else {
                    JetView(
                        meeting: meeting,
                        size: CGSize(width: 78, height: 39),
                        onTap: onTap,
                        bobbingDelay: bobbingDelay
                    )
                    .scaleEffect(isHovered ? 1.08 : 1.0)
                    .animation(.spring(response: 0.25, dampingFraction: 0.6), value: isHovered)
                    .cursor(.pointingHand)
                }
                if meeting.meetingLink != nil {
                    LinkBadge(accent: theme.accent)
                        .offset(x: 4, y: -4)
                }
                // Priority rank badge (top-left, shown only in conflict groups)
                if let rank = conflictRank {
                    PriorityBadge(rank: rank, accent: theme.accent)
                        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                        .offset(x: -4, y: -4)
                }
            }

            Text(meeting.timeString)
                .font(isSticker
                    ? .custom("Marker Felt Wide", size: 9)
                    : themeManager.font(named: theme.fontMono, size: 7))
                .foregroundColor(isHovered ? theme.textPrimary : theme.textPrimary.opacity(0.7))
                .animation(.easeInOut(duration: 0.15), value: isHovered)
        }
        .padding(.vertical, 8)
        .padding(.horizontal, 5)
        .contentShape(Rectangle())
        .background(
            RoundedRectangle(cornerRadius: 8)
                .fill(isHovered ? meeting.color.opacity(0.08) : Color.clear)
                .padding(.horizontal, 4)
                .animation(.easeInOut(duration: 0.15), value: isHovered)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 8)
                .stroke(isHighlighted ? theme.accent : theme.warningColor,
                        lineWidth: (isHighlighted || (conflictRank != nil && pulse)) ? 2 : 0)
                .opacity(isHighlighted ? 0.9 : (conflictRank != nil ? (pulse ? 0.9 : 0.3) : 0))
                .animation(.easeInOut(duration: 0.4).repeatCount(3, autoreverses: true), value: isHighlighted)
                .animation(.easeInOut(duration: 0.75).repeatForever(autoreverses: true), value: pulse)
        )
        .opacity(isRemoving ? 0 : 1)
        .offset(x: isRemoving ? -12 : (isNew ? 20 : 0))
        .animation(.easeOut(duration: 0.4), value: isRemoving)
        .animation(.spring(response: 0.4), value: isNew)
        .onHover { inside in
            isHovered = inside
            if inside { onHoverIn() } else { onHoverOut() }
        }
        .onAppear { if conflictRank != nil { pulse = true } }
        .onChange(of: conflictRank) { rank in pulse = (rank != nil) }
    }
}

// Priority rank badge (1st, 2nd, 3rd) for conflict group jets
struct PriorityBadge: View {
    let rank: Int
    let accent: Color
    var body: some View {
        Text("\(rank)")
            .font(.system(size: 8, weight: .bold))
            .foregroundColor(.white)
            .padding(3)
            .background(Circle().fill(rank == 1 ? Color(hex: "#FFD700") : accent))
    }
}

// Small camera badge shown on jets that have a meeting link
struct LinkBadge: View {
    let accent: Color
    var body: some View {
        Image(systemName: "video.fill")
            .font(.system(size: 7, weight: .bold))
            .foregroundColor(.white)
            .padding(3)
            .background(Circle().fill(accent))
    }
}

extension View {
    func cursor(_ cursor: NSCursor) -> some View {
        self.onHover { inside in
            if inside { cursor.push() } else { NSCursor.pop() }
        }
    }
}
