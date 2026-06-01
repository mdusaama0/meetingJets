import SwiftUI

struct StatusBoardView: View {
    @ObservedObject var scheduler: SchedulerService
    @EnvironmentObject var themeManager: ThemeManager

    var body: some View {
        let theme = themeManager.current
        VStack(spacing: 8) {
            // Status counters
            HStack(spacing: 0) {
                StatusCounter(label: theme.labelParked.uppercased(), value: scheduler.parkedCount, color: theme.statusWaiting)
                Divider().background(theme.accent.opacity(0.2)).frame(width: 1)
                StatusCounter(label: theme.labelAirborne.uppercased(), value: scheduler.airborneCount, color: theme.statusActive)
                Divider().background(theme.accent.opacity(0.2)).frame(width: 1)
                StatusCounter(label: "DONE", value: scheduler.completedCount, color: theme.statusDone)
                if scheduler.conflictCount > 0 {
                    Divider().background(theme.accent.opacity(0.2)).frame(width: 1)
                    ConflictCounter(count: scheduler.conflictCount)
                }
            }
            .background(theme.backgroundSecondary.opacity(0.6))
            .clipShape(RoundedRectangle(cornerRadius: 6))
            .overlay(RoundedRectangle(cornerRadius: 6).stroke(theme.accent.opacity(0.2), lineWidth: 1))

            // Countdown
            CountdownView(seconds: scheduler.nextLaunchCountdown)
        }
    }
}

struct ConflictCounter: View {
    let count: Int
    @EnvironmentObject var themeManager: ThemeManager
    @State private var pulse = false

    var body: some View {
        let theme = themeManager.current
        VStack(spacing: 2) {
            Text("⚠️ \(count)")
                .font(themeManager.font(named: theme.fontMono, size: 16, weight: .bold))
                .foregroundColor(theme.warningColor)
                .opacity(pulse ? 1.0 : 0.4)
                .animation(.easeInOut(duration: 0.75).repeatForever(autoreverses: true), value: pulse)
            Text(theme.conflictLabel)
                .font(themeManager.font(named: theme.fontMono, size: 7))
                .foregroundColor(theme.warningColor.opacity(0.8))
                .lineLimit(1).minimumScaleFactor(0.5)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 8).padding(.horizontal, 2)
        .onAppear { pulse = true }
    }
}

struct StatusCounter: View {
    let label: String
    let value: Int
    let color: Color
    @EnvironmentObject var themeManager: ThemeManager

    var body: some View {
        let theme = themeManager.current
        VStack(spacing: 2) {
            Text("\(value)")
                .font(themeManager.font(named: theme.fontMono, size: 22, weight: .bold))
                .foregroundColor(color)
            Text(label)
                .font(themeManager.font(named: theme.fontMono, size: 7))
                .foregroundColor(theme.textPrimary.opacity(0.6))
                .lineLimit(1)
                .minimumScaleFactor(0.6)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 8)
        .padding(.horizontal, 2)
    }
}

struct CountdownView: View {
    let seconds: TimeInterval
    @State private var blink = false
    @EnvironmentObject var themeManager: ThemeManager

    var formattedTime: String {
        if seconds <= 0 { return "T-00:00" }
        let mins = Int(seconds) / 60
        let secs = Int(seconds) % 60
        return String(format: "T-%02d:%02d", mins, secs)
    }

    var body: some View {
        let theme = themeManager.current
        HStack(spacing: 6) {
            Circle()
                .fill(seconds > 0 ? theme.statusDone : theme.statusActive)
                .frame(width: 6, height: 6)
                .opacity(blink ? 1.0 : 0.2)

            Text("\(theme.labelNextLaunch) \(formattedTime)")
                .font(themeManager.font(named: theme.fontMono, size: 10))
                .foregroundColor(theme.textPrimary)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 6)
        .background(theme.backgroundSecondary.opacity(0.6))
        .clipShape(RoundedRectangle(cornerRadius: 6))
        .overlay(RoundedRectangle(cornerRadius: 6).stroke(theme.accent.opacity(0.2), lineWidth: 1))
        .onAppear {
            withAnimation(.easeInOut(duration: 0.5).repeatForever()) {
                blink.toggle()
            }
        }
    }
}
