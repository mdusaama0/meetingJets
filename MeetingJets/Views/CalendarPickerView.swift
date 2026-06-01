import SwiftUI

struct CalendarPickerView: View {
    @EnvironmentObject var themeManager: ThemeManager
    @ObservedObject private var calService = GoogleCalendarService.shared

    var body: some View {
        let theme = themeManager.current
        let isSticker = theme.popoverStyle == .sticker

        VStack(alignment: .leading, spacing: 8) {
            if calService.calendars.isEmpty {
                HStack {
                    Spacer()
                    Text("No calendars found")
                        .font(themeManager.font(named: theme.fontMono, size: 10))
                        .foregroundColor(theme.textMuted)
                    Spacer()
                }
                .padding(.vertical, 8)
            } else {
                ForEach(calService.calendars) { cal in
                    CalendarRow(calendar: cal, isSticker: isSticker)
                }
            }
        }
    }
}

private struct CalendarRow: View {
    let calendar: GoogleCalendar
    let isSticker: Bool
    @EnvironmentObject var themeManager: ThemeManager
    @ObservedObject private var calService = GoogleCalendarService.shared

    var isEnabled: Bool {
        calService.enabledCalendarIDs.contains(calendar.id)
    }

    var body: some View {
        let theme = themeManager.current
        HStack(spacing: 10) {
            Circle()
                .fill(calendar.color)
                .frame(width: 10, height: 10)
                .overlay(Circle().stroke(calendar.color.opacity(0.5), lineWidth: 1))

            VStack(alignment: .leading, spacing: 1) {
                Text(calendar.summary)
                    .font(isSticker
                        ? .custom("Marker Felt Wide", size: 11)
                        : themeManager.font(named: theme.fontMono, size: 10))
                    .foregroundColor(theme.textPrimary)
                    .lineLimit(1)
                if calendar.isPrimary {
                    Text("Primary")
                        .font(.system(size: 8))
                        .foregroundColor(theme.textMuted)
                }
            }
            Spacer()
            Toggle("", isOn: Binding(
                get: { isEnabled },
                set: { calService.toggleCalendar(calendar.id, enabled: $0) }
            ))
            .toggleStyle(.switch)
            .controlSize(.mini)
            .tint(calendar.color)
        }
        .padding(.vertical, 2)
    }
}
