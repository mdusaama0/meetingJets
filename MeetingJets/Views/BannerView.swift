import SwiftUI

struct BannerView: View {
    let meeting: Meeting
    let ropeLength: CGFloat = 30
    @EnvironmentObject var themeManager: ThemeManager

    var body: some View {
        let theme = themeManager.current
        VStack(spacing: 0) {
            // Rope connecting jet to banner
            Rectangle()
                .fill(theme.accent.opacity(0.6))
                .frame(width: 2, height: ropeLength)

            Group {
                switch theme.bannerStyle {
                case .militaryFlag: MilitaryFlagBanner(meeting: meeting)
                case .frostedPill: FrostedPillBanner(meeting: meeting)
                case .neonSign: NeonSignBanner(meeting: meeting)
                case .stickyNote: StickyNoteBanner(meeting: meeting)
                case .envelope: EnvelopeBanner(meeting: meeting)
                case .speechBubble: SpeechBubbleBanner(meeting: meeting)
                case .battleTextBox: BattleTextBoxBanner(meeting: meeting)
                case .scroll: ScrollBanner(meeting: meeting)
                case .ribbon: RibbonBanner(meeting: meeting)
                case .fish: FishBanner(meeting: meeting)
                }
            }
            .rotationEffect(.degrees(theme.bannerRotation))
        }
    }
}

// MARK: - Banner variants

struct MilitaryFlagBanner: View {
    let meeting: Meeting
    @EnvironmentObject var themeManager: ThemeManager
    var body: some View {
        let theme = themeManager.current
        Text(meeting.title.uppercased())
            .font(themeManager.font(named: theme.fontBanner, size: 18, weight: .bold))
            .foregroundColor(theme.bannerTextColor)
            .padding(.horizontal, 18)
            .padding(.vertical, 10)
            .background(
                RoundedRectangle(cornerRadius: 8)
                    .fill(meeting.color)
                    .shadow(color: .black.opacity(0.4), radius: 6, x: 0, y: 3)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 8)
                    .stroke(Color.white.opacity(0.4), lineWidth: 1.5)
            )
    }
}

struct FrostedPillBanner: View {
    let meeting: Meeting
    @EnvironmentObject var themeManager: ThemeManager
    var body: some View {
        let theme = themeManager.current
        Text(meeting.title)
            .font(themeManager.font(named: theme.fontBanner, size: 16, weight: .semibold))
            .foregroundColor(theme.bannerTextColor)
            .padding(.horizontal, 20)
            .padding(.vertical, 10)
            .background(.ultraThinMaterial)
            .clipShape(Capsule())
            .overlay(Capsule().stroke(Color.white.opacity(0.5), lineWidth: 0.5))
            .shadow(color: .black.opacity(0.2), radius: 6, x: 0, y: 2)
    }
}

struct NeonSignBanner: View {
    let meeting: Meeting
    @EnvironmentObject var themeManager: ThemeManager
    var body: some View {
        let theme = themeManager.current
        Text(meeting.title.uppercased())
            .font(themeManager.font(named: theme.fontBanner, size: 17, weight: .bold))
            .foregroundColor(theme.bannerTextColor)
            .shadow(color: theme.bannerTextColor.opacity(0.9), radius: 6)
            .shadow(color: theme.bannerTextColor.opacity(0.7), radius: 12)
            .padding(.horizontal, 20)
            .padding(.vertical, 10)
            .background(
                RoundedRectangle(cornerRadius: 6)
                    .fill(Color.black.opacity(0.85))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 6)
                    .stroke(Color(hex: "#FFD700"), lineWidth: 1)
            )
    }
}

struct StickyNoteBanner: View {
    let meeting: Meeting
    @EnvironmentObject var themeManager: ThemeManager
    var body: some View {
        let theme = themeManager.current
        Text(meeting.title)
            .font(themeManager.font(named: theme.fontBanner, size: 16))
            .foregroundColor(theme.bannerTextColor)
            .padding(.horizontal, 18)
            .padding(.vertical, 14)
            .frame(minWidth: 90, minHeight: 60)
            .background(
                Rectangle()
                    .fill(Color(hex: "#FFF176"))
                    .shadow(color: .black.opacity(0.25), radius: 4, x: 2, y: 3)
            )
    }
}

struct EnvelopeBanner: View {
    let meeting: Meeting
    @EnvironmentObject var themeManager: ThemeManager
    var body: some View {
        let theme = themeManager.current
        ZStack {
            VStack(spacing: 0) {
                // Triangle flap top
                Triangle()
                    .fill(Color(hex: "#FFF8E7"))
                    .frame(height: 16)
                    .overlay(Triangle().stroke(theme.accent.opacity(0.5), lineWidth: 0.5))
                // Body
                Rectangle()
                    .fill(Color(hex: "#FFF8E7"))
                    .overlay(Rectangle().stroke(theme.accent.opacity(0.5), lineWidth: 0.5))
            }
            Text(meeting.title)
                .font(themeManager.font(named: theme.fontBanner, size: 14))
                .foregroundColor(theme.bannerTextColor)
                .padding(.horizontal, 14)
                .padding(.top, 16)
        }
        .frame(minWidth: 130, minHeight: 50)
        .shadow(color: .black.opacity(0.2), radius: 4, x: 0, y: 2)
    }
}

struct Triangle: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        p.move(to: CGPoint(x: rect.minX, y: rect.minY))
        p.addLine(to: CGPoint(x: rect.maxX, y: rect.minY))
        p.addLine(to: CGPoint(x: rect.midX, y: rect.maxY))
        p.closeSubpath()
        return p
    }
}

struct SpeechBubbleBanner: View {
    let meeting: Meeting
    @EnvironmentObject var themeManager: ThemeManager
    var body: some View {
        let theme = themeManager.current
        Text(meeting.title)
            .font(themeManager.font(named: theme.fontBanner, size: 15, weight: .semibold))
            .foregroundColor(theme.bannerTextColor)
            .padding(.horizontal, 18)
            .padding(.vertical, 10)
            .background(
                ZStack(alignment: .bottomLeading) {
                    RoundedRectangle(cornerRadius: 16)
                        .fill(Color.white)
                        .overlay(RoundedRectangle(cornerRadius: 16).stroke(Color(hex: "#FF69B4"), lineWidth: 1.5))
                    // Pointer
                    Path { p in
                        p.move(to: CGPoint(x: 10, y: 36))
                        p.addLine(to: CGPoint(x: 4, y: 50))
                        p.addLine(to: CGPoint(x: 22, y: 36))
                        p.closeSubpath()
                    }
                    .fill(Color.white)
                    .overlay(
                        Path { p in
                            p.move(to: CGPoint(x: 10, y: 36))
                            p.addLine(to: CGPoint(x: 4, y: 50))
                            p.addLine(to: CGPoint(x: 22, y: 36))
                        }
                        .stroke(Color(hex: "#FF69B4"), lineWidth: 1.5)
                    )
                }
            )
            .shadow(color: .black.opacity(0.15), radius: 4, x: 0, y: 2)
    }
}

struct BattleTextBoxBanner: View {
    let meeting: Meeting
    @EnvironmentObject var themeManager: ThemeManager
    var body: some View {
        let theme = themeManager.current
        Text(meeting.title)
            .font(themeManager.font(named: theme.fontBanner, size: 12))
            .foregroundColor(theme.bannerTextColor)
            .padding(.horizontal, 18)
            .padding(.vertical, 12)
            .background(
                RoundedRectangle(cornerRadius: 6)
                    .fill(Color.white)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 6)
                    .stroke(Color(hex: "#1A1A1A"), lineWidth: 3)
            )
            .shadow(color: .black.opacity(0.25), radius: 4, x: 2, y: 3)
    }
}

struct ScrollBanner: View {
    let meeting: Meeting
    @EnvironmentObject var themeManager: ThemeManager
    var body: some View {
        let theme = themeManager.current
        HStack(spacing: 0) {
            Circle()
                .fill(Color(hex: "#D4A574"))
                .frame(width: 14, height: 14)
                .overlay(Circle().stroke(Color(hex: "#8B5A2B"), lineWidth: 1))
            Text(meeting.title)
                .font(themeManager.font(named: theme.fontBanner, size: 14, weight: .semibold))
                .foregroundColor(theme.bannerTextColor)
                .padding(.horizontal, 14)
                .padding(.vertical, 8)
                .background(Color(hex: "#F4E4BC"))
                .overlay(Rectangle().stroke(Color(hex: "#8B5A2B").opacity(0.3), lineWidth: 0.5))
            Circle()
                .fill(Color(hex: "#D4A574"))
                .frame(width: 14, height: 14)
                .overlay(Circle().stroke(Color(hex: "#8B5A2B"), lineWidth: 1))
        }
        .shadow(color: .black.opacity(0.25), radius: 5, x: 0, y: 2)
    }
}

struct RibbonBanner: View {
    let meeting: Meeting
    @EnvironmentObject var themeManager: ThemeManager
    var body: some View {
        let theme = themeManager.current
        Text(meeting.title)
            .font(themeManager.font(named: theme.fontBanner, size: 15, weight: .semibold))
            .foregroundColor(theme.bannerTextColor)
            .padding(.horizontal, 22)
            .padding(.vertical, 10)
            .background(
                WavyRibbonShape()
                    .fill(LinearGradient(
                        colors: [theme.bannerGradientStart, theme.bannerGradientEnd],
                        startPoint: .leading, endPoint: .trailing))
            )
            .shadow(color: .black.opacity(0.2), radius: 4, x: 0, y: 2)
    }
}

struct WavyRibbonShape: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        let waveHeight: CGFloat = 3
        p.move(to: CGPoint(x: rect.minX, y: rect.minY + waveHeight))
        p.addQuadCurve(to: CGPoint(x: rect.midX, y: rect.minY),
                       control: CGPoint(x: rect.width * 0.25, y: rect.minY - waveHeight))
        p.addQuadCurve(to: CGPoint(x: rect.maxX, y: rect.minY + waveHeight),
                       control: CGPoint(x: rect.width * 0.75, y: rect.minY + 2 * waveHeight))
        p.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY - waveHeight))
        p.addQuadCurve(to: CGPoint(x: rect.midX, y: rect.maxY),
                       control: CGPoint(x: rect.width * 0.75, y: rect.maxY - 2 * waveHeight))
        p.addQuadCurve(to: CGPoint(x: rect.minX, y: rect.maxY - waveHeight),
                       control: CGPoint(x: rect.width * 0.25, y: rect.maxY + waveHeight))
        p.closeSubpath()
        return p
    }
}

struct FishBanner: View {
    let meeting: Meeting
    @EnvironmentObject var themeManager: ThemeManager
    var body: some View {
        let theme = themeManager.current
        ZStack {
            FishShape()
                .fill(Color(hex: "#C0C0C0"))
                .overlay(FishShape().stroke(Color(hex: "#888888"), lineWidth: 1))
            Text(meeting.title)
                .font(themeManager.font(named: theme.fontBanner, size: 13, weight: .semibold))
                .foregroundColor(theme.bannerTextColor)
                .padding(.horizontal, 14)
                .padding(.vertical, 8)
                .padding(.trailing, 18)
        }
        .frame(minWidth: 150, minHeight: 44)
        .shadow(color: .black.opacity(0.2), radius: 4, x: 0, y: 2)
    }
}

struct FishShape: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        let w = rect.width
        let h = rect.height
        // Body oval (left portion)
        let bodyRect = CGRect(x: 0, y: h * 0.1, width: w * 0.85, height: h * 0.8)
        p.addEllipse(in: bodyRect)
        // Tail triangle (right)
        var tail = Path()
        tail.move(to: CGPoint(x: w * 0.78, y: h * 0.5))
        tail.addLine(to: CGPoint(x: w, y: h * 0.1))
        tail.addLine(to: CGPoint(x: w, y: h * 0.9))
        tail.closeSubpath()
        p.addPath(tail)
        return p
    }
}
