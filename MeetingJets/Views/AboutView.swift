import SwiftUI

struct AboutView: View {
    @EnvironmentObject var themeManager: ThemeManager
    @Environment(\.dismiss) private var dismiss

    private var version: String {
        Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "1.0"
    }
    private var build: String {
        Bundle.main.object(forInfoDictionaryKey: "CFBundleVersion") as? String ?? "1"
    }

    var body: some View {
        let theme = themeManager.current
        let isSticker = theme.popoverStyle == .sticker

        VStack(spacing: 16) {
            HStack {
                Spacer()
                Button(action: { dismiss() }) {
                    Image(systemName: "xmark.circle.fill")
                        .font(.system(size: 18))
                        .foregroundColor(theme.textMuted.opacity(0.6))
                }
                .buttonStyle(.plain)
            }
            .padding(.bottom, -8)
            // App icon
            if let img = NSImage(named: "AppIcon") {
                Image(nsImage: img)
                    .resizable()
                    .frame(width: 80, height: 80)
                    .clipShape(RoundedRectangle(cornerRadius: 18))
                    .shadow(color: theme.accent.opacity(0.3), radius: 12)
            } else {
                ZStack {
                    RoundedRectangle(cornerRadius: 18)
                        .fill(LinearGradient(
                            colors: [theme.accent, theme.accentSecondary],
                            startPoint: .topLeading, endPoint: .bottomTrailing))
                        .frame(width: 80, height: 80)
                    Image(systemName: "airplane")
                        .font(.system(size: 36, weight: .bold))
                        .foregroundColor(.white)
                }
            }

            Text("MeetingJets")
                .font(isSticker
                    ? .custom("Marker Felt Wide", size: 22)
                    : themeManager.font(named: theme.fontHeader, size: 20, weight: .bold))
                .foregroundColor(theme.textPrimary)

            VStack(spacing: 4) {
                Text("Version \(version) (\(build))")
                    .font(themeManager.font(named: theme.fontMono, size: 11))
                    .foregroundColor(theme.textMuted)

                Text("Your meetings, now with wings ✈️")
                    .font(isSticker
                        ? .custom("Marker Felt Wide", size: 12)
                        : themeManager.font(named: theme.fontBody, size: 11))
                    .foregroundColor(theme.textSecondary)
                    .multilineTextAlignment(.center)

                Text("Made with ☕ and questionable ideas")
                    .font(.system(size: 10))
                    .foregroundColor(theme.textMuted)
            }

            Divider()
                .background(theme.accent.opacity(0.2))
                .padding(.horizontal, 20)

            HStack(spacing: 12) {
                Link("Privacy Policy", destination: URL(string: "https://meetingjets.stacktreelabs.com/privacy.html")!)
                    .font(.system(size: 10))
                    .foregroundColor(theme.accent)

                Text("·")
                    .font(.system(size: 10))
                    .foregroundColor(theme.textMuted)

                Link("Terms of Service", destination: URL(string: "https://meetingjets.stacktreelabs.com/terms.html")!)
                    .font(.system(size: 10))
                    .foregroundColor(theme.accent)
            }
        }
        .padding(28)
        .frame(width: 280)
        .background(theme.backgroundPrimary)
    }
}
