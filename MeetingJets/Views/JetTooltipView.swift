import SwiftUI

struct JetTooltipView: View {
    @ObservedObject var windowManager: WindowManager

    var body: some View {
        ZStack {
            if let meeting = windowManager.tooltipMeeting {
                TooltipCard(meeting: meeting)
                    .transition(.asymmetric(
                        insertion: .opacity.combined(with: .move(edge: .leading)),
                        removal: .opacity
                    ))
            }
        }
        .animation(.easeOut(duration: 0.15), value: windowManager.tooltipMeeting?.id)
    }
}

private struct TooltipCard: View {
    let meeting: Meeting
    @EnvironmentObject var themeManager: ThemeManager

    var statusText: String {
        let theme = themeManager.current
        switch meeting.status {
        case .standby:          return theme.labelParked
        case .launching:        return theme.labelLaunched
        case .airborne:         return theme.labelAirborne
        case .departed, .missed: return theme.labelCompleted
        }
    }

    var body: some View {
        let theme = themeManager.current
        ZStack {
            RoundedRectangle(cornerRadius: 10)
                .fill(theme.backgroundPrimary.opacity(0.97))
                .overlay(
                    RoundedRectangle(cornerRadius: 10)
                        .stroke(meeting.color.opacity(0.75), lineWidth: 1.5)
                )
                .shadow(color: meeting.color.opacity(0.35), radius: 14, x: 0, y: 0)

            // Left accent bar
            HStack(spacing: 0) {
                RoundedRectangle(cornerRadius: 3)
                    .fill(meeting.color)
                    .frame(width: 3)
                    .padding(.vertical, 12)
                    .padding(.leading, 8)
                Spacer()
            }

            VStack(alignment: .leading, spacing: 7) {
                // Title
                HStack(spacing: 6) {
                    Circle()
                        .fill(meeting.color)
                        .frame(width: 7, height: 7)
                    Text(meeting.title.uppercased())
                        .font(themeManager.font(named: theme.fontMono, size: 11, weight: .bold))
                        .foregroundColor(theme.textPrimary)
                        .lineLimit(2)
                }

                Rectangle()
                    .fill(meeting.color.opacity(0.25))
                    .frame(height: 1)

                // Time
                HStack(spacing: 5) {
                    Image(systemName: "clock.fill")
                        .font(.system(size: 9))
                        .foregroundColor(theme.accent.opacity(0.85))
                    Text(meeting.timeString)
                        .font(themeManager.font(named: theme.fontMono, size: 10))
                        .foregroundColor(theme.accent)
                }

                // Status
                HStack(spacing: 5) {
                    Image(systemName: "antenna.radiowaves.left.and.right")
                        .font(.system(size: 9))
                        .foregroundColor(meeting.color.opacity(0.85))
                    Text(statusText)
                        .font(themeManager.font(named: theme.fontMono, size: 10, weight: .semibold))
                        .foregroundColor(meeting.color)
                        .lineLimit(1)
                }

                // Tap hint
                Text("CLICK JET TO LAUNCH  →")
                    .font(themeManager.font(named: theme.fontMono, size: 8))
                    .foregroundColor(theme.textMuted)
                    .padding(.top, 1)
            }
            .padding(.leading, 18)
            .padding(.trailing, 12)
            .padding(.vertical, 12)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}
