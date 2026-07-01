import SwiftUI

struct RadarView: View {
    let meetings: [Meeting]
    @EnvironmentObject var themeManager: ThemeManager

    var body: some View {
        switch themeManager.current.radarStyle {
        case .military:
            AnyView(MilitaryRadar(meetings: meetings))
        case .minimal:
            AnyView(MinimalRadar(meetings: meetings))
        case .neonRing:
            AnyView(NeonRingRadar(meetings: meetings))
        case .cookie:
            AnyView(CookieRadar(meetings: meetings))
        case .crystalBall:
            AnyView(CrystalBallRadar(meetings: meetings))
        case .vanityMirror:
            AnyView(VanityMirrorRadar(meetings: meetings))
        case .ensoCircle:
            AnyView(EnsoCircleRadar(meetings: meetings))
        case .yarnBall:
            AnyView(YarnBallRadar(meetings: meetings))
        case .sketchCircle:
            AnyView(SketchCircleRadar(meetings: meetings))
        case .pokedex:
            AnyView(MilitaryRadar(meetings: meetings))
        }
    }
}

private func cosC(_ x: Double) -> CGFloat { CGFloat(cos(x)) }
private func sinC(_ x: Double) -> CGFloat { CGFloat(sin(x)) }

private func activeMeetings(_ meetings: [Meeting]) -> [Meeting] {
    meetings.filter { $0.status == .standby || $0.status == .airborne }
}

private func blipPosition(index: Int, total: Int, center: CGPoint, radius: CGFloat) -> CGPoint {
    guard total > 0 else { return center }
    let angle = (Double(index) / Double(total)) * 2.0 * .pi - .pi / 2.0
    let rDouble = Double(radius) * (0.4 + Double(index % 3) * 0.2)
    let rx = CGFloat(rDouble * cos(angle))
    let ry = CGFloat(rDouble * sin(angle))
    return CGPoint(x: center.x + rx, y: center.y + ry)
}

private struct RadarBlips: View {
    let meetings: [Meeting]
    let center: CGPoint
    let radius: CGFloat
    let color: Color
    var dotSize: CGFloat = 5

    var body: some View {
        let active = activeMeetings(meetings)
        ForEach(Array(active.enumerated()), id: \.element.id) { idx, _ in
            Circle()
                .fill(color)
                .frame(width: dotSize, height: dotSize)
                .position(blipPosition(index: idx, total: max(1, active.count), center: center, radius: radius))
        }
    }
}

private struct ScallopedBorder: View {
    let radius: CGFloat
    let color: Color

    var body: some View {
        ForEach(0..<14, id: \.self) { i in
            Circle()
                .fill(color)
                .frame(width: 8, height: 8)
                .offset(x: radius)
                .rotationEffect(.degrees(Double(i) * (360.0 / 14.0)))
        }
    }
}

private struct MirrorGlint: View {
    let center: CGPoint
    let radius: CGFloat
    let angle: Double

    var body: some View {
        Path { p in
            p.move(to: center)
            let rad = (angle - 90.0) * .pi / 180.0
            p.addLine(to: CGPoint(
                x: center.x + radius * 0.7 * cosC(rad),
                y: center.y + radius * 0.7 * sinC(rad)
            ))
        }
        .stroke(Color.white.opacity(0.8), lineWidth: 2)
    }
}

private struct YarnBallLines: View {
    let center: CGPoint
    let radius: CGFloat
    let color: Color

    var body: some View {
        ForEach(0..<12, id: \.self) { i in
            YarnBallLine(index: i, center: center, radius: radius)
                .stroke(color.opacity(0.45), lineWidth: 1)
        }
    }
}

private struct YarnBallLine: Shape {
    let index: Int
    let center: CGPoint
    let radius: CGFloat

    func path(in rect: CGRect) -> Path {
        var p = Path()
        let a1 = Double(index) * 30.0
        let a2 = a1 + 150.0
        let r1 = (a1 - 90.0) * .pi / 180.0
        let r2 = (a2 - 90.0) * .pi / 180.0
        p.move(to: CGPoint(x: center.x + radius * cosC(r1), y: center.y + radius * sinC(r1)))
        p.addLine(to: CGPoint(x: center.x + radius * cosC(r2), y: center.y + radius * sinC(r2)))
        return p
    }
}

// MARK: - Sweep helper

struct SweepShape: Shape {
    var angle: Double
    let radius: CGFloat
    var animatableData: Double {
        get { angle }
        set { angle = newValue }
    }

    func path(in rect: CGRect) -> Path {
        var path = Path()
        let center = CGPoint(x: rect.midX, y: rect.midY)
        let startAngle = Angle(degrees: angle - 60 - 90)
        let endAngle = Angle(degrees: angle - 90)
        path.move(to: center)
        path.addArc(center: center, radius: radius, startAngle: startAngle, endAngle: endAngle, clockwise: false)
        path.closeSubpath()
        return path
    }
}

// MARK: - Military (original)

struct MilitaryRadar: View {
    let meetings: [Meeting]
    @EnvironmentObject var themeManager: ThemeManager
    @State private var sweepAngle: Double = 0

    var body: some View {
        let theme = themeManager.current
        GeometryReader { geo in
            let size = min(geo.size.width, geo.size.height)
            let center = CGPoint(x: geo.size.width / 2, y: geo.size.height / 2)
            let radius = size / 2 - 4
            let active = activeMeetings(meetings)

            ZStack {
                Circle().fill(theme.radarBackgroundColor)

                ForEach([0.25, 0.5, 0.75, 1.0], id: \.self) { fraction in
                    Circle()
                        .stroke(theme.radarSweepColor.opacity(0.15), lineWidth: 0.5)
                        .frame(width: size * fraction, height: size * fraction)
                }

                Path { p in
                    p.move(to: CGPoint(x: center.x, y: center.y - radius))
                    p.addLine(to: CGPoint(x: center.x, y: center.y + radius))
                    p.move(to: CGPoint(x: center.x - radius, y: center.y))
                    p.addLine(to: CGPoint(x: center.x + radius, y: center.y))
                }
                .stroke(theme.radarSweepColor.opacity(0.12), lineWidth: 0.5)

                SweepShape(angle: sweepAngle, radius: radius)
                    .fill(
                        AngularGradient(
                            gradient: Gradient(colors: [
                                theme.radarSweepColor.opacity(0.4),
                                theme.radarSweepColor.opacity(0.0)
                            ]),
                            center: .center,
                            startAngle: .degrees(sweepAngle - 60),
                            endAngle: .degrees(sweepAngle)
                        )
                    )
                    .frame(width: size, height: size)

                Path { p in
                    p.move(to: center)
                    let rad = (sweepAngle - 90.0) * .pi / 180.0
                    let endX = center.x + radius * cosC(rad)
                    let endY = center.y + radius * sinC(rad)
                    p.addLine(to: CGPoint(x: endX, y: endY))
                }
                .stroke(theme.radarSweepColor.opacity(0.8), lineWidth: 1.5)

                ForEach(Array(active.enumerated()), id: \.element.id) { idx, meeting in
                    Circle()
                        .fill(meeting.color)
                        .frame(width: 6, height: 6)
                        .position(blipPosition(index: idx, total: max(1, active.count), center: center, radius: radius * 0.8))
                }

                Circle().fill(theme.radarBlipColor).frame(width: 4, height: 4).position(center)
            }
            .clipShape(Circle())
            .overlay(Circle().stroke(theme.radarSweepColor.opacity(0.4), lineWidth: 1))
        }
        .onAppear {
            withAnimation(.linear(duration: 3.0).repeatForever(autoreverses: false)) {
                sweepAngle = 360
            }
        }
    }
}

// MARK: - Minimal

struct MinimalRadar: View {
    let meetings: [Meeting]
    @EnvironmentObject var themeManager: ThemeManager
    var body: some View {
        let theme = themeManager.current
        GeometryReader { geo in
            let size = min(geo.size.width, geo.size.height)
            let center = CGPoint(x: geo.size.width / 2, y: geo.size.height / 2)
            let radius = size / 2 - 4
            let active = activeMeetings(meetings)
            ZStack {
                Circle()
                    .stroke(theme.accent.opacity(0.4), lineWidth: 1)
                    .frame(width: size, height: size)
                ForEach(Array(active.enumerated()), id: \.element.id) { idx, meeting in
                    Circle()
                        .fill(meeting.color)
                        .frame(width: 5, height: 5)
                        .position(blipPosition(index: idx, total: max(1, active.count), center: center, radius: radius * 0.75))
                }
                Circle().fill(theme.accent).frame(width: 3, height: 3).position(center)
            }
        }
    }
}

// MARK: - Neon ring

struct NeonRingRadar: View {
    let meetings: [Meeting]
    @EnvironmentObject var themeManager: ThemeManager
    @State private var pulse: CGFloat = 1.0
    @State private var sweepAngle: Double = 0
    var body: some View {
        let theme = themeManager.current
        GeometryReader { geo in
            let size = min(geo.size.width, geo.size.height)
            let center = CGPoint(x: geo.size.width / 2, y: geo.size.height / 2)
            let radius = size / 2 - 6
            let active = activeMeetings(meetings)
            ZStack {
                Circle().fill(theme.radarBackgroundColor)
                Circle()
                    .stroke(theme.radarSweepColor, lineWidth: 2)
                    .shadow(color: theme.radarSweepColor.opacity(0.8), radius: 6)
                    .frame(width: size - 4, height: size - 4)
                Circle()
                    .stroke(theme.radarSweepColor.opacity(0.6 * Double(2 - pulse)), lineWidth: 1)
                    .frame(width: size * pulse, height: size * pulse)
                Path { p in
                    p.move(to: center)
                    let rad = (sweepAngle - 90.0) * .pi / 180.0
                    p.addLine(to: CGPoint(
                        x: center.x + radius * cosC(rad),
                        y: center.y + radius * sinC(rad)
                    ))
                }
                .stroke(theme.radarSweepColor.opacity(0.7), lineWidth: 1.5)
                ForEach(Array(active.enumerated()), id: \.element.id) { idx, meeting in
                    Circle()
                        .fill(meeting.color)
                        .frame(width: 6, height: 6)
                        .shadow(color: meeting.color.opacity(0.9), radius: 3)
                        .position(blipPosition(index: idx, total: max(1, active.count), center: center, radius: radius * 0.75))
                }
            }
            .clipShape(Circle())
        }
        .onAppear {
            withAnimation(.easeOut(duration: 1.5).repeatForever(autoreverses: false)) {
                pulse = 1.6
            }
            withAnimation(.linear(duration: 3.0).repeatForever(autoreverses: false)) {
                sweepAngle = 360
            }
        }
    }
}

// MARK: - Cookie

struct CookieRadar: View {
    let meetings: [Meeting]
    @EnvironmentObject var themeManager: ThemeManager
    private let chips: [(CGFloat, CGFloat)] = [
        (0.30, 0.30), (0.65, 0.25), (0.20, 0.55), (0.70, 0.55),
        (0.45, 0.40), (0.55, 0.70), (0.35, 0.78), (0.80, 0.78)
    ]
    var body: some View {
        let theme = themeManager.current
        GeometryReader { geo in
            let size = min(geo.size.width, geo.size.height)
            let center = CGPoint(x: geo.size.width / 2, y: geo.size.height / 2)
            let radius = size / 2 - 4
            let active = activeMeetings(meetings)
            ZStack {
                Circle().fill(Color(hex: "#D2A679"))
                    .overlay(Circle().stroke(Color(hex: "#8B5A2B"), lineWidth: 2))
                ForEach(0..<chips.count, id: \.self) { i in
                    Circle()
                        .fill(Color(hex: "#5C3317"))
                        .frame(width: 8, height: 8)
                        .position(x: chips[i].0 * geo.size.width, y: chips[i].1 * geo.size.height)
                }
                ForEach(Array(active.enumerated()), id: \.element.id) { idx, meeting in
                    Circle()
                        .fill(theme.radarBlipColor)
                        .frame(width: 6, height: 6)
                        .position(blipPosition(index: idx, total: max(1, active.count), center: center, radius: radius * 0.6))
                }
            }
            .clipShape(Circle())
        }
    }
}

// MARK: - Crystal ball

struct CrystalBallRadar: View {
    let meetings: [Meeting]
    @EnvironmentObject var themeManager: ThemeManager
    @State private var swirl: Double = 0
    var body: some View {
        let theme = themeManager.current
        GeometryReader { geo in
            let size = min(geo.size.width, geo.size.height)
            let center = CGPoint(x: geo.size.width / 2, y: geo.size.height / 2)
            let radius = size / 2 - 4
            let active = activeMeetings(meetings)
            ZStack {
                Circle()
                    .fill(
                        RadialGradient(
                            gradient: Gradient(colors: [theme.radarSweepColor.opacity(0.4), theme.radarBackgroundColor]),
                            center: .topLeading,
                            startRadius: 4,
                            endRadius: size
                        )
                    )
                Circle()
                    .stroke(Color.white.opacity(0.3), lineWidth: 1.5)
                Path { p in
                    p.addArc(center: center, radius: radius * 0.7,
                             startAngle: .degrees(swirl),
                             endAngle: .degrees(swirl + 100),
                             clockwise: false)
                }
                .stroke(theme.radarSweepColor.opacity(0.7), lineWidth: 2)
                ForEach(Array(active.enumerated()), id: \.element.id) { idx, meeting in
                    Circle()
                        .fill(theme.radarBlipColor)
                        .frame(width: 5, height: 5)
                        .position(blipPosition(index: idx, total: max(1, active.count), center: center, radius: radius * 0.6))
                }
                // Highlight (glass shine)
                Ellipse()
                    .fill(Color.white.opacity(0.25))
                    .frame(width: size * 0.35, height: size * 0.18)
                    .position(x: center.x - size * 0.15, y: center.y - size * 0.25)
            }
            .clipShape(Circle())
        }
        .onAppear {
            withAnimation(.linear(duration: 4.0).repeatForever(autoreverses: false)) {
                swirl = 360
            }
        }
    }
}

// MARK: - Vanity mirror

struct VanityMirrorRadar: View {
    let meetings: [Meeting]
    @EnvironmentObject var themeManager: ThemeManager
    @State private var glintAngle: Double = 0

    var body: some View {
        let theme = themeManager.current
        GeometryReader { geo in
            let size = min(geo.size.width, geo.size.height)
            let center = CGPoint(x: geo.size.width / 2, y: geo.size.height / 2)
            let radius = size / 2 - 4
            ZStack {
                Circle().fill(theme.radarBackgroundColor)
                ScallopedBorder(radius: radius, color: theme.radarSweepColor.opacity(0.7))
                Circle().fill(Color.white.opacity(0.4))
                    .frame(width: size * 0.85, height: size * 0.85)
                MirrorGlint(center: center, radius: radius, angle: glintAngle)
                RadarBlips(
                    meetings: meetings,
                    center: center,
                    radius: radius * 0.55,
                    color: theme.radarBlipColor
                )
            }
            .clipShape(Circle())
        }
        .onAppear {
            withAnimation(.linear(duration: 4.0).repeatForever(autoreverses: false)) {
                glintAngle = 360
            }
        }
    }
}

// MARK: - Enso circle (brushstroke)

struct EnsoCircleRadar: View {
    let meetings: [Meeting]
    @EnvironmentObject var themeManager: ThemeManager
    var body: some View {
        let theme = themeManager.current
        GeometryReader { geo in
            let size = min(geo.size.width, geo.size.height)
            let center = CGPoint(x: geo.size.width / 2, y: geo.size.height / 2)
            let radius = size / 2 - 6
            let active = activeMeetings(meetings)
            ZStack {
                Circle().fill(theme.radarBackgroundColor)
                // Brushstroke ring - taper using multiple arcs
                ForEach(0..<6, id: \.self) { i in
                    Path { p in
                        let start = Double(i) * 60 - 90
                        let end = start + 60
                        p.addArc(center: center, radius: radius,
                                 startAngle: .degrees(start), endAngle: .degrees(end),
                                 clockwise: false)
                    }
                    .stroke(theme.radarSweepColor.opacity(0.85),
                            style: StrokeStyle(lineWidth: 1 + CGFloat(i) * 0.8, lineCap: .round))
                }
                ForEach(Array(active.enumerated()), id: \.element.id) { idx, meeting in
                    Circle()
                        .fill(theme.radarBlipColor)
                        .frame(width: 5, height: 5)
                        .position(blipPosition(index: idx, total: max(1, active.count), center: center, radius: radius * 0.6))
                }
            }
            .clipShape(Circle())
        }
    }
}

// MARK: - Yarn ball

struct YarnBallRadar: View {
    let meetings: [Meeting]
    @EnvironmentObject var themeManager: ThemeManager

    var body: some View {
        let theme = themeManager.current
        GeometryReader { geo in
            let size = min(geo.size.width, geo.size.height)
            let center = CGPoint(x: geo.size.width / 2, y: geo.size.height / 2)
            let radius = size / 2 - 4
            ZStack {
                Circle().fill(theme.radarBackgroundColor)
                YarnBallLines(center: center, radius: radius, color: theme.radarSweepColor)
                RadarBlips(
                    meetings: meetings,
                    center: center,
                    radius: radius * 0.5,
                    color: theme.radarBlipColor
                )
            }
            .clipShape(Circle())
            .overlay(Circle().stroke(theme.accent.opacity(0.6), lineWidth: 1))
        }
    }
}

// MARK: - Sketch circle (wobbly)

struct SketchCircleRadar: View {
    let meetings: [Meeting]
    @EnvironmentObject var themeManager: ThemeManager
    var body: some View {
        let theme = themeManager.current
        GeometryReader { geo in
            let size = min(geo.size.width, geo.size.height)
            let center = CGPoint(x: geo.size.width / 2, y: geo.size.height / 2)
            let radius = size / 2 - 4
            let active = activeMeetings(meetings)
            ZStack {
                Circle().fill(theme.radarBackgroundColor)
                WobblyCircle()
                    .stroke(theme.radarSweepColor, style: StrokeStyle(lineWidth: 1.5, lineCap: .round, lineJoin: .round))
                ForEach(Array(active.enumerated()), id: \.element.id) { idx, meeting in
                    Circle()
                        .fill(theme.radarBlipColor)
                        .frame(width: 6, height: 6)
                        .position(blipPosition(index: idx, total: max(1, active.count), center: center, radius: radius * 0.55))
                }
            }
            .clipShape(Circle())
        }
    }
}

struct WobblyCircle: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        let center = CGPoint(x: rect.midX, y: rect.midY)
        let r = min(rect.width, rect.height) / 2 - 4
        let segments = 24
        for i in 0...segments {
            let frac = Double(i) / Double(segments)
            let angle = frac * 2 * .pi
            let wobble = sin(angle * 5) * 1.5
            let radius = r + CGFloat(wobble)
            let x = center.x + radius * CGFloat(cos(angle))
            let y = center.y + radius * CGFloat(sin(angle))
            if i == 0 { p.move(to: CGPoint(x: x, y: y)) }
            else { p.addLine(to: CGPoint(x: x, y: y)) }
        }
        return p
    }
}
