import SwiftUI

struct BackgroundEffectView: View {
    let effect: BackgroundEffect
    let primaryColor: Color
    let accentColor: Color

    var body: some View {
        Group {
            switch effect {
            case .scanlines: ScanlinesView()
            case .stars: AnimatedStarsView(color: accentColor)
            case .fallingPetals: FallingPetalsView(color: accentColor)
            case .floatingHearts: FloatingHeartsView(color: accentColor)
            case .pixelGrid: PixelGridView(color: primaryColor)
            case .paperTexture: PaperTextureView()
            case .neonGrid: NeonGridView(color: accentColor)
            case .constellations: ConstellationsView(color: accentColor)
            case .cozyRoom: CozyRoomView()
            case .grassScene: GrassSceneView()
            case .none: EmptyView()
            }
        }
        .allowsHitTesting(false)
    }
}

// MARK: - Scanlines

struct ScanlinesView: View {
    var body: some View {
        Canvas { context, size in
            let spacing: CGFloat = 3
            var y: CGFloat = 0
            while y < size.height {
                let line = Path(CGRect(x: 0, y: y, width: size.width, height: 1))
                context.fill(line, with: .color(Color.black.opacity(0.06)))
                y += spacing
            }
        }
    }
}

// MARK: - Animated stars (twinkling)

struct AnimatedStarsView: View {
    let color: Color
    @State private var phases: [Double] = (0..<30).map { _ in Double.random(in: 0...1) }
    @State private var positions: [CGPoint] = (0..<30).map { _ in CGPoint(x: CGFloat.random(in: 0...1), y: CGFloat.random(in: 0...1)) }
    @State private var sizes: [CGFloat] = (0..<30).map { _ in CGFloat.random(in: 1...3) }

    var body: some View {
        TimelineView(.animation(minimumInterval: 0.08)) { timeline in
            let t = timeline.date.timeIntervalSinceReferenceDate
            Canvas { context, size in
                for i in 0..<positions.count {
                    let phase = phases[i]
                    let speed = 0.5 + Double(i % 5) * 0.3
                    let alpha = (sin(t * speed + phase * 6.28) + 1.0) / 2.0
                    let pos = CGPoint(x: positions[i].x * size.width, y: positions[i].y * size.height)
                    let r = sizes[i]
                    let rect = CGRect(x: pos.x - r/2, y: pos.y - r/2, width: r, height: r)
                    context.fill(Path(ellipseIn: rect), with: .color(color.opacity(0.4 + alpha * 0.6)))
                }
            }
        }
    }
}

// MARK: - Falling petals

private struct PetalState {
    var x: CGFloat
    var startY: CGFloat
    var speed: CGFloat
    var rotation: Double
    var drift: CGFloat
}

struct FallingPetalsView: View {
    let color: Color
    private let petals: [PetalState] = (0..<20).map { _ in
        PetalState(
            x: CGFloat.random(in: 0...1),
            startY: CGFloat.random(in: -0.2...1.0),
            speed: CGFloat.random(in: 0.02...0.06),
            rotation: Double.random(in: 0...360),
            drift: CGFloat.random(in: -0.05...0.05)
        )
    }

    var body: some View {
        TimelineView(.animation) { timeline in
            let t = timeline.date.timeIntervalSinceReferenceDate
            GeometryReader { geo in
                ZStack {
                    ForEach(0..<petals.count, id: \.self) { i in
                        let p = petals[i]
                        let progress = (CGFloat(t.truncatingRemainder(dividingBy: 10)) * p.speed + p.startY).truncatingRemainder(dividingBy: 1.2)
                        let y = progress * geo.size.height
                        let x = (p.x + p.drift * sin(CGFloat(t) + CGFloat(i))) * geo.size.width
                        PetalShape()
                            .fill(color.opacity(0.7))
                            .frame(width: 10, height: 14)
                            .rotationEffect(.degrees(p.rotation + Double(t) * 30 + Double(i * 20)))
                            .position(x: x, y: y)
                    }
                }
            }
        }
    }
}

// MARK: - Floating hearts

struct FloatingHeartsView: View {
    let color: Color
    private let count = 15
    private let xs: [CGFloat] = (0..<15).map { _ in CGFloat.random(in: 0...1) }
    private let phases: [Double] = (0..<15).map { _ in Double.random(in: 0...10) }
    private let speeds: [CGFloat] = (0..<15).map { _ in CGFloat.random(in: 0.03...0.07) }

    var body: some View {
        TimelineView(.animation) { timeline in
            let t = timeline.date.timeIntervalSinceReferenceDate
            GeometryReader { geo in
                ZStack {
                    ForEach(0..<count, id: \.self) { i in
                        let progress = ((CGFloat(t) * speeds[i]) + CGFloat(phases[i])).truncatingRemainder(dividingBy: 1.2)
                        let y = (1.1 - progress) * geo.size.height
                        let x = (xs[i] + 0.03 * sin(CGFloat(t) + CGFloat(i * 2))) * geo.size.width
                        Text("♡")
                            .font(.system(size: 12))
                            .foregroundColor(color.opacity(0.5))
                            .position(x: x, y: y)
                    }
                }
            }
        }
    }
}

// MARK: - Pixel grid

struct PixelGridView: View {
    let color: Color
    var body: some View {
        Canvas { context, size in
            let step: CGFloat = 16
            var x: CGFloat = 0
            while x < size.width {
                context.fill(Path(CGRect(x: x, y: 0, width: 1, height: size.height)), with: .color(Color.white.opacity(0.05)))
                x += step
            }
            var y: CGFloat = 0
            while y < size.height {
                context.fill(Path(CGRect(x: 0, y: y, width: size.width, height: 1)), with: .color(Color.white.opacity(0.05)))
                y += step
            }
        }
    }
}

// MARK: - Paper texture (notebook ruled lines)

struct PaperTextureView: View {
    var body: some View {
        Canvas { context, size in
            // Blue ruled lines
            let spacing: CGFloat = 28
            var y: CGFloat = 28
            while y < size.height {
                context.fill(Path(CGRect(x: 0, y: y, width: size.width, height: 0.8)), with: .color(Color(hex: "#3B7BBD").opacity(0.18)))
                y += spacing
            }
            // Red vertical margin line at ~15% from left
            let x = size.width * 0.15
            context.fill(Path(CGRect(x: x, y: 0, width: 0.9, height: size.height)), with: .color(Color(hex: "#D04545").opacity(0.20)))
        }
    }
}

// MARK: - Neon grid (perspective)

struct NeonGridView: View {
    let color: Color
    var body: some View {
        TimelineView(.animation(minimumInterval: 0.05)) { timeline in
            let t = timeline.date.timeIntervalSinceReferenceDate
            Canvas { context, size in
                let horizon = size.height * 0.6
                let vp = CGPoint(x: size.width / 2, y: horizon)

                // Sun (semicircle with stripes)
                let sunR: CGFloat = size.width * 0.12
                let sunRect = CGRect(x: vp.x - sunR, y: vp.y - sunR, width: sunR * 2, height: sunR * 2)
                context.fill(
                    Path(ellipseIn: sunRect),
                    with: .linearGradient(
                        Gradient(colors: [color.opacity(0.8), color.opacity(0.4)]),
                        startPoint: CGPoint(x: vp.x, y: vp.y - sunR),
                        endPoint: CGPoint(x: vp.x, y: vp.y)
                    )
                )
                // Sun stripes
                for i in 0..<5 {
                    let stripeY = vp.y - sunR * 0.1 - CGFloat(i) * sunR * 0.18
                    let stripeRect = CGRect(x: vp.x - sunR, y: stripeY, width: sunR * 2, height: 3)
                    context.fill(Path(stripeRect), with: .color(Color.black.opacity(0.5)))
                }

                // Horizontal grid lines below horizon (perspective)
                let lineCount = 12
                let scrollPhase = CGFloat((t * 0.5).truncatingRemainder(dividingBy: 1.0))
                for i in 0..<lineCount {
                    let progress = (CGFloat(i) / CGFloat(lineCount) + scrollPhase).truncatingRemainder(dividingBy: 1.0)
                    let easedProgress = progress * progress
                    let y = horizon + easedProgress * (size.height - horizon)
                    let opacity = max(0, 0.3 - Double(progress) * 0.3) + 0.05
                    context.stroke(
                        Path { path in
                            path.move(to: CGPoint(x: 0, y: y))
                            path.addLine(to: CGPoint(x: size.width, y: y))
                        },
                        with: .color(color.opacity(opacity)),
                        lineWidth: 1
                    )
                }

                // Vertical grid lines converging
                let cols = 11
                for i in 0..<cols {
                    let fx = CGFloat(i) / CGFloat(cols - 1)
                    let startX = fx * size.width
                    context.stroke(
                        Path { path in
                            path.move(to: CGPoint(x: startX, y: size.height))
                            path.addLine(to: vp)
                        },
                        with: .color(color.opacity(0.15)),
                        lineWidth: 0.8
                    )
                }
            }
        }
    }
}

// MARK: - Constellations

struct ConstellationsView: View {
    let color: Color
    private let constellations: [[CGPoint]] = (0..<6).map { _ in
        let baseX = CGFloat.random(in: 0.1...0.9)
        let baseY = CGFloat.random(in: 0.1...0.9)
        let count = Int.random(in: 3...5)
        return (0..<count).map { _ in
            CGPoint(
                x: baseX + CGFloat.random(in: -0.08...0.08),
                y: baseY + CGFloat.random(in: -0.08...0.08)
            )
        }
    }

    var body: some View {
        Canvas { context, size in
            for group in constellations {
                let pts = group.map { CGPoint(x: $0.x * size.width, y: $0.y * size.height) }
                // Lines between consecutive
                var linePath = Path()
                for i in 0..<pts.count - 1 {
                    linePath.move(to: pts[i])
                    linePath.addLine(to: pts[i + 1])
                }
                context.stroke(linePath, with: .color(color.opacity(0.18)), lineWidth: 0.5)
                // Dots
                for p in pts {
                    let r: CGFloat = 2.5
                    context.fill(Path(ellipseIn: CGRect(x: p.x - r/2, y: p.y - r/2, width: r, height: r)),
                                 with: .color(color.opacity(0.75)))
                }
            }
        }
    }
}

// MARK: - Cozy room

struct CozyRoomView: View {
    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height
            ZStack(alignment: .topLeading) {
                // Window
                Rectangle()
                    .fill(Color(hex: "#A8D8EA").opacity(0.45))
                    .frame(width: w * 0.35, height: h * 0.30)
                    .position(x: w * 0.6, y: h * 0.22)
                    .overlay(
                        Rectangle()
                            .stroke(Color(hex: "#8B6A4A").opacity(0.5), lineWidth: 1.5)
                            .frame(width: w * 0.35, height: h * 0.30)
                            .position(x: w * 0.6, y: h * 0.22)
                    )
                // Window cross
                Path { p in
                    p.move(to: CGPoint(x: w * 0.6, y: h * 0.07))
                    p.addLine(to: CGPoint(x: w * 0.6, y: h * 0.37))
                    p.move(to: CGPoint(x: w * 0.42, y: h * 0.22))
                    p.addLine(to: CGPoint(x: w * 0.78, y: h * 0.22))
                }
                .stroke(Color(hex: "#8B6A4A").opacity(0.4), lineWidth: 1)

                // Curtain (left)
                Path { p in
                    p.move(to: CGPoint(x: w * 0.43, y: h * 0.07))
                    p.addQuadCurve(to: CGPoint(x: w * 0.46, y: h * 0.37),
                                   control: CGPoint(x: w * 0.40, y: h * 0.20))
                    p.addLine(to: CGPoint(x: w * 0.43, y: h * 0.07))
                }
                .fill(Color(hex: "#D4A574").opacity(0.3))

                // Plant pot
                Rectangle()
                    .fill(Color(hex: "#A0522D").opacity(0.45))
                    .frame(width: w * 0.10, height: h * 0.06)
                    .position(x: w * 0.15, y: h * 0.95)
                // Plant leaves
                ForEach(0..<3, id: \.self) { i in
                    Ellipse()
                        .fill(Color(hex: "#3E7B3E").opacity(0.45))
                        .frame(width: w * 0.04, height: h * 0.10)
                        .rotationEffect(.degrees(Double(i - 1) * 25))
                        .position(x: w * (0.13 + Double(i) * 0.02), y: h * 0.85)
                }
            }
        }
    }
}

// MARK: - Grass scene

struct GrassSceneView: View {
    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height
            ZStack(alignment: .bottom) {
                // Grass strip
                Rectangle()
                    .fill(Color(hex: "#4CAF50").opacity(0.55))
                    .frame(width: w, height: h * 0.25)

                // Dirt path band
                Rectangle()
                    .fill(Color(hex: "#A1887F").opacity(0.45))
                    .frame(width: w, height: h * 0.07)
                    .offset(y: -h * 0.05)

                // Clouds (top)
                Group {
                    Capsule()
                        .fill(Color.white.opacity(0.7))
                        .frame(width: w * 0.20, height: h * 0.07)
                        .position(x: w * 0.20, y: h * 0.12)
                    Capsule()
                        .fill(Color.white.opacity(0.7))
                        .frame(width: w * 0.25, height: h * 0.08)
                        .position(x: w * 0.75, y: h * 0.22)
                    Capsule()
                        .fill(Color.white.opacity(0.5))
                        .frame(width: w * 0.15, height: h * 0.05)
                        .position(x: w * 0.50, y: h * 0.30)
                }
            }
        }
    }
}

// MARK: - Petal shape (reused)

struct PetalShape: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        p.move(to: CGPoint(x: rect.midX, y: rect.minY))
        p.addCurve(to: CGPoint(x: rect.midX, y: rect.maxY),
                   control1: CGPoint(x: rect.maxX, y: rect.height * 0.3),
                   control2: CGPoint(x: rect.maxX, y: rect.height * 0.7))
        p.addCurve(to: CGPoint(x: rect.midX, y: rect.minY),
                   control1: CGPoint(x: rect.minX, y: rect.height * 0.7),
                   control2: CGPoint(x: rect.minX, y: rect.height * 0.3))
        return p
    }
}
