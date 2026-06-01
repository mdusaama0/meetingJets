import SwiftUI

private let sF = "Marker Felt Wide"

private let rowPalette: [Color] = [
    Color(hex: "#FFFDE7"),
    Color(hex: "#FCE4EC"),
    Color(hex: "#E3F2FD"),
    Color(hex: "#E8F5E9"),
    Color(hex: "#F3E5F5"),
    Color(hex: "#FFF3E0"),
]

private let timeFmt: DateFormatter = {
    let f = DateFormatter()
    f.dateFormat = "h:mm a"
    return f
}()

struct StickerPopoverView: View {
    @ObservedObject var scheduler: SchedulerService
    @ObservedObject var windowManager: WindowManager
    @EnvironmentObject var themeManager: ThemeManager
    @ObservedObject private var settings    = AppSettings.shared
    @ObservedObject private var calService  = GoogleCalendarService.shared
    @ObservedObject private var authService = GoogleAuthService.shared

    @State private var showSettings = false

    var nextUpMeeting: Meeting? {
        scheduler.meetings.filter { $0.status == .standby }.min(by: { $0.startTime < $1.startTime })
    }

    // scheduler.nextLaunchCountdown ticks every second via SchedulerService.tick(),
    // which drives re-renders since scheduler is @ObservedObject. We read Date()
    // directly so there is no stale state and no separate Combine timer needed.
    var countdownString: String {
        _ = scheduler.nextLaunchCountdown  // establish the 1-second re-render dependency
        guard let m = nextUpMeeting else { return "--:--" }
        let diff = max(0, m.startTime.timeIntervalSince(Date()))
        let mins = Int(diff) / 60
        let secs = Int(diff) % 60
        return String(format: "%02d:%02d", mins, secs)
    }

    var body: some View {
        ZStack(alignment: .top) {
            Color(hex: "#F2ECD8")

            if showSettings {
                SettingsTabView(settings: settings, onBack: { withAnimation(.easeInOut(duration: 0.2)) { showSettings = false } })
                    .transition(.move(edge: .trailing).combined(with: .opacity))
            } else {
                ZStack(alignment: .topLeading) {
                    StickerHatch().allowsHitTesting(false)
                    RoundedRectangle(cornerRadius: 22).stroke(Color(hex: "#1E1B4B"), lineWidth: 3.5).allowsHitTesting(false)

                    mainContent
                }
                .transition(.move(edge: .leading).combined(with: .opacity))
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .clipShape(RoundedRectangle(cornerRadius: 22))
        .overlay(RoundedRectangle(cornerRadius: 22).stroke(Color(hex: "#1E1B4B"), lineWidth: 3.5).allowsHitTesting(false))
        .animation(.easeInOut(duration: 0.2), value: showSettings)
    }

    // MARK: - Main content

    private var mainContent: some View {
        ScrollView(.vertical, showsIndicators: false) {
            VStack(alignment: .leading, spacing: 0) {
                headerRow
                StickerDash().padding(.horizontal, 16).padding(.vertical, 10)
                nextSection.padding(.horizontal, 16).padding(.bottom, 14)
                rowList.padding(.horizontal, 16)
                launchBtn.padding(.horizontal, 16).padding(.top, 10).padding(.bottom, 18)
            }
        }
    }

    // MARK: - Header

    private var headerRow: some View {
        HStack(alignment: .center, spacing: 6) {
            Text("MeetingJets")
                .font(.custom(sF, size: 26))
                .foregroundColor(Color(hex: "#1A1A1A"))

            Image("jet-coral")
                .resizable()
                .aspectRatio(contentMode: .fit)
                .frame(height: 26)
                .offset(y: -2)

            Spacer()

            Text("\(scheduler.meetings.count) Today!")
                .font(.custom(sF, size: 11))
                .foregroundColor(Color(hex: "#1A1A1A"))
                .padding(.horizontal, 10).padding(.vertical, 5)
                .background(Color(hex: "#FAD836"))
                .clipShape(RoundedRectangle(cornerRadius: 10))
                .overlay(RoundedRectangle(cornerRadius: 10).stroke(Color(hex: "#1E1B4B"), lineWidth: 1.5))

            // Sync indicator
            if calService.isFetching {
                ProgressView().progressViewStyle(.circular).scaleEffect(0.5)
            }
            // Settings gear
            Button(action: { withAnimation(.easeInOut(duration: 0.2)) { showSettings = true } }) {
                Image(systemName: "gearshape.fill")
                    .font(.system(size: 16))
                    .foregroundColor(Color(hex: "#555555"))
                    .padding(6)
                    .background(Color(hex: "#E0D8C0"))
                    .clipShape(Circle())
            }
            .buttonStyle(.plain)
            // Quit app
            Button(action: { NSApplication.shared.terminate(nil) }) {
                Image(systemName: "power")
                    .font(.system(size: 16))
                    .foregroundColor(Color(hex: "#555555"))
                    .padding(6)
                    .background(Color(hex: "#E0D8C0"))
                    .clipShape(Circle())
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 16).padding(.top, 16).padding(.bottom, 8)
    }

    // MARK: - Next Up

    private var nextSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("NEXT UP! ⚡")
                .font(.custom(sF, size: 12))
                .foregroundColor(.white)
                .padding(.horizontal, 14).padding(.vertical, 5)
                .background(Color(hex: "#E8674A"))
                .clipShape(RoundedRectangle(cornerRadius: 10))

            if let meeting = nextUpMeeting {
                Text(meeting.title.uppercased())
                    .font(.custom(sF, size: 24))
                    .foregroundColor(Color(hex: "#1A1A1A"))
                    .lineLimit(1)
                    .padding(.top, 2)

                HStack(alignment: .center, spacing: 10) {
                    Image(systemName: "clock")
                        .font(.system(size: 28, weight: .bold))
                        .foregroundColor(Color(hex: "#1A1A1A"))

                    Text(countdownString)
                        .font(.custom(sF, size: 34))
                        .foregroundColor(Color(hex: "#E8674A"))
                        .monospacedDigit()
                }
                .padding(.top, 2)
            } else {
                Text("All done! ✈")
                    .font(.custom(sF, size: 20))
                    .foregroundColor(Color(hex: "#888888"))
                    .padding(.top, 4)
            }
        }
    }

    // MARK: - Meeting rows

    private var rowList: some View {
        VStack(spacing: 8) {
            ForEach(Array(scheduler.meetings.enumerated()), id: \.element.id) { idx, meeting in
                StickerMeetingRow(meeting: meeting, rowColor: rowPalette[idx % rowPalette.count])
            }
        }
    }

    // MARK: - Launch All

    private var launchBtn: some View {
        Button(action: { scheduler.launchAll() }) {
            Text("LAUNCH ALL ✈")
                .font(.custom(sF, size: 13))
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 10)
                .background(Color(hex: "#E8674A"))
                .clipShape(RoundedRectangle(cornerRadius: 16))
                .overlay(RoundedRectangle(cornerRadius: 16).stroke(Color(hex: "#1E1B4B"), lineWidth: 2))
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Meeting Row

struct StickerMeetingRow: View {
    let meeting: Meeting
    let rowColor: Color

    var isDeparted: Bool { meeting.status == .departed }

    var body: some View {
        HStack(spacing: 10) {
            Image(meeting.imageName.isEmpty ? "jet-coral" : meeting.imageName.replacingOccurrences(of: "biplane-", with: "jet-"))
                .resizable()
                .aspectRatio(contentMode: .fit)
                .frame(height: 34)

            Text(timeFmt.string(from: meeting.startTime))
                .font(.custom(sF, size: 12))
                .foregroundColor(Color(hex: "#333333"))
                .frame(width: 58, alignment: .leading)

            Text(meeting.title.uppercased())
                .font(.custom(sF, size: 12))
                .foregroundColor(isDeparted ? Color(hex: "#888888") : Color(hex: "#1A1A1A"))
                .strikethrough(isDeparted, color: Color(hex: "#666666"))
                .lineLimit(1)

            Spacer()

            if isDeparted {
                Text("✓")
                    .font(.custom(sF, size: 16))
                    .foregroundColor(Color(hex: "#555555"))
            }
        }
        .padding(.horizontal, 14).padding(.vertical, 12)
        .background(rowColor)
        .clipShape(RoundedRectangle(cornerRadius: 18))
        .overlay(RoundedRectangle(cornerRadius: 18).stroke(Color(hex: "#1E1B4B"), lineWidth: 2))
        .shadow(color: Color(hex: "#1E1B4B").opacity(0.2), radius: 0, x: 3, y: 3)
    }
}

// MARK: - Decorative helpers

struct StickerDash: View {
    var body: some View {
        GeometryReader { geo in
            Path { p in
                p.move(to: CGPoint(x: 0, y: 0.5))
                p.addLine(to: CGPoint(x: geo.size.width, y: 0.5))
            }
            .stroke(Color(hex: "#B8A888"), style: StrokeStyle(lineWidth: 1.5, dash: [6, 4]))
        }
        .frame(height: 1)
    }
}

struct StickerHatch: View {
    var body: some View {
        Canvas { ctx, size in
            let spacing: CGFloat = 14
            let c = Color(hex: "#C8BCA0").opacity(0.35)
            var x: CGFloat = -size.height
            while x < size.width + size.height {
                let path = Path { p in
                    p.move(to: CGPoint(x: x, y: 0))
                    p.addLine(to: CGPoint(x: x + size.height, y: size.height))
                }
                ctx.stroke(path, with: .color(c), lineWidth: 1)
                x += spacing
            }
        }
    }
}
