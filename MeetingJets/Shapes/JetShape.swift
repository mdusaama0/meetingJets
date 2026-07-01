import SwiftUI

// MARK: - Original fighter jet shapes (kept intact)

struct JetShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let w = rect.width
        let h = rect.height

        // Fuselage (main body)
        path.move(to: CGPoint(x: w * 0.95, y: h * 0.42))
        path.addLine(to: CGPoint(x: w * 0.75, y: h * 0.35))
        path.addLine(to: CGPoint(x: w * 0.5, y: h * 0.33))
        path.addLine(to: CGPoint(x: w * 0.15, y: h * 0.38))
        path.addLine(to: CGPoint(x: w * 0.05, y: h * 0.45))
        path.addLine(to: CGPoint(x: w * 0.05, y: h * 0.58))
        path.addLine(to: CGPoint(x: w * 0.15, y: h * 0.62))
        path.addLine(to: CGPoint(x: w * 0.5, y: h * 0.67))
        path.addLine(to: CGPoint(x: w * 0.75, y: h * 0.65))
        path.addLine(to: CGPoint(x: w * 0.95, y: h * 0.58))
        path.closeSubpath()

        // Main wing (upper)
        path.move(to: CGPoint(x: w * 0.55, y: h * 0.35))
        path.addLine(to: CGPoint(x: w * 0.30, y: h * 0.05))
        path.addLine(to: CGPoint(x: w * 0.18, y: h * 0.05))
        path.addLine(to: CGPoint(x: w * 0.25, y: h * 0.38))
        path.closeSubpath()

        // Main wing (lower)
        path.move(to: CGPoint(x: w * 0.55, y: h * 0.65))
        path.addLine(to: CGPoint(x: w * 0.30, y: h * 0.95))
        path.addLine(to: CGPoint(x: w * 0.18, y: h * 0.95))
        path.addLine(to: CGPoint(x: w * 0.25, y: h * 0.62))
        path.closeSubpath()

        // Tail fin (upper)
        path.move(to: CGPoint(x: w * 0.20, y: h * 0.38))
        path.addLine(to: CGPoint(x: w * 0.10, y: h * 0.18))
        path.addLine(to: CGPoint(x: w * 0.08, y: h * 0.18))
        path.addLine(to: CGPoint(x: w * 0.08, y: h * 0.45))
        path.closeSubpath()

        // Tail fin (lower)
        path.move(to: CGPoint(x: w * 0.20, y: h * 0.62))
        path.addLine(to: CGPoint(x: w * 0.10, y: h * 0.82))
        path.addLine(to: CGPoint(x: w * 0.08, y: h * 0.82))
        path.addLine(to: CGPoint(x: w * 0.08, y: h * 0.55))
        path.closeSubpath()

        return path
    }
}

struct JetCockpitShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let w = rect.width
        let h = rect.height
        path.addEllipse(in: CGRect(x: w * 0.62, y: h * 0.36, width: w * 0.20, height: h * 0.28))
        return path
    }
}

struct JetShineShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let w = rect.width
        let h = rect.height
        path.move(to: CGPoint(x: w * 0.90, y: h * 0.37))
        path.addCurve(
            to: CGPoint(x: w * 0.35, y: h * 0.34),
            control1: CGPoint(x: w * 0.75, y: h * 0.32),
            control2: CGPoint(x: w * 0.55, y: h * 0.31)
        )
        path.addLine(to: CGPoint(x: w * 0.35, y: h * 0.40))
        path.addCurve(
            to: CGPoint(x: w * 0.90, y: h * 0.43),
            control1: CGPoint(x: w * 0.55, y: h * 0.37),
            control2: CGPoint(x: w * 0.75, y: h * 0.39)
        )
        path.closeSubpath()
        return path
    }
}

// MARK: - Additional jet shapes

struct PaperAirplaneShape: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        let w = rect.width
        let h = rect.height
        // Upper wing (triangle)
        p.move(to: CGPoint(x: w * 0.98, y: h * 0.5))
        p.addLine(to: CGPoint(x: w * 0.05, y: h * 0.15))
        p.addLine(to: CGPoint(x: w * 0.45, y: h * 0.5))
        p.closeSubpath()
        // Lower wing (triangle)
        p.move(to: CGPoint(x: w * 0.98, y: h * 0.5))
        p.addLine(to: CGPoint(x: w * 0.05, y: h * 0.85))
        p.addLine(to: CGPoint(x: w * 0.45, y: h * 0.5))
        p.closeSubpath()
        // Folded back wing - inner triangle
        p.move(to: CGPoint(x: w * 0.98, y: h * 0.5))
        p.addLine(to: CGPoint(x: w * 0.25, y: h * 0.55))
        p.addLine(to: CGPoint(x: w * 0.45, y: h * 0.5))
        p.closeSubpath()
        return p
    }
}

struct PaperAirplaneCreaseShape: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        p.move(to: CGPoint(x: rect.width * 0.98, y: rect.height * 0.5))
        p.addLine(to: CGPoint(x: rect.width * 0.05, y: rect.height * 0.5))
        return p
    }
}

struct CraneShape: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        let w = rect.width; let h = rect.height
        // Body / head pointing right
        p.move(to: CGPoint(x: w * 0.95, y: h * 0.45))
        p.addLine(to: CGPoint(x: w * 0.70, y: h * 0.50))
        p.addLine(to: CGPoint(x: w * 0.50, y: h * 0.55))
        // Pointed tail going left-down
        p.addLine(to: CGPoint(x: w * 0.05, y: h * 0.95))
        p.addLine(to: CGPoint(x: w * 0.40, y: h * 0.62))
        p.addLine(to: CGPoint(x: w * 0.65, y: h * 0.58))
        p.closeSubpath()

        // Upper angular wing
        p.move(to: CGPoint(x: w * 0.55, y: h * 0.50))
        p.addLine(to: CGPoint(x: w * 0.20, y: h * 0.05))
        p.addLine(to: CGPoint(x: w * 0.40, y: h * 0.40))
        p.addLine(to: CGPoint(x: w * 0.60, y: h * 0.45))
        p.closeSubpath()

        // Lower angular wing
        p.move(to: CGPoint(x: w * 0.55, y: h * 0.60))
        p.addLine(to: CGPoint(x: w * 0.20, y: h * 0.98))
        p.addLine(to: CGPoint(x: w * 0.50, y: h * 0.70))
        p.addLine(to: CGPoint(x: w * 0.60, y: h * 0.62))
        p.closeSubpath()
        return p
    }
}

struct BowLoopShape: Shape {
    let isLeft: Bool
    func path(in rect: CGRect) -> Path {
        var p = Path()
        // Teardrop oval
        p.addEllipse(in: rect)
        return p
    }
}

struct BowView: View {
    let color: Color
    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height
            ZStack {
                // Left loop (rotated outward)
                Ellipse()
                    .fill(color)
                    .frame(width: w * 0.4, height: h * 0.65)
                    .rotationEffect(.degrees(-25))
                    .position(x: w * 0.28, y: h * 0.45)
                // Right loop (rotated outward)
                Ellipse()
                    .fill(color)
                    .frame(width: w * 0.4, height: h * 0.65)
                    .rotationEffect(.degrees(25))
                    .position(x: w * 0.62, y: h * 0.45)
                // Knot center
                Ellipse()
                    .fill(color.opacity(0.85))
                    .frame(width: w * 0.14, height: h * 0.36)
                    .position(x: w * 0.45, y: h * 0.45)
                // Ribbon tail 1 (left-down)
                Path { path in
                    path.move(to: CGPoint(x: w * 0.45, y: h * 0.55))
                    path.addQuadCurve(to: CGPoint(x: w * 0.02, y: h * 0.95),
                                      control: CGPoint(x: w * 0.2, y: h * 0.80))
                    path.addLine(to: CGPoint(x: w * 0.10, y: h * 0.78))
                    path.addQuadCurve(to: CGPoint(x: w * 0.45, y: h * 0.55),
                                      control: CGPoint(x: w * 0.25, y: h * 0.70))
                }
                .fill(color)
                // Ribbon tail 2 (left-up)
                Path { path in
                    path.move(to: CGPoint(x: w * 0.45, y: h * 0.50))
                    path.addQuadCurve(to: CGPoint(x: w * 0.05, y: h * 0.05),
                                      control: CGPoint(x: w * 0.20, y: h * 0.18))
                    path.addLine(to: CGPoint(x: w * 0.18, y: h * 0.20))
                    path.addQuadCurve(to: CGPoint(x: w * 0.45, y: h * 0.50),
                                      control: CGPoint(x: w * 0.30, y: h * 0.35))
                }
                .fill(color)
            }
        }
    }
}

struct CatView: View {
    let color: Color
    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height
            ZStack {
                // Tail curling up at left
                Path { p in
                    p.move(to: CGPoint(x: w * 0.20, y: h * 0.60))
                    p.addQuadCurve(to: CGPoint(x: w * 0.05, y: h * 0.20),
                                   control: CGPoint(x: w * 0.05, y: h * 0.55))
                }
                .stroke(color, style: StrokeStyle(lineWidth: 4, lineCap: .round))

                // Oval body pointing right
                Ellipse()
                    .fill(color)
                    .frame(width: w * 0.55, height: h * 0.42)
                    .position(x: w * 0.50, y: h * 0.62)

                // Legs
                ForEach(0..<2, id: \.self) { i in
                    RoundedRectangle(cornerRadius: 2)
                        .fill(color)
                        .frame(width: w * 0.07, height: h * 0.15)
                        .position(x: w * (0.40 + Double(i) * 0.22), y: h * 0.85)
                }

                // Round head
                Circle()
                    .fill(color)
                    .frame(width: w * 0.45, height: w * 0.45)
                    .position(x: w * 0.72, y: h * 0.45)

                // Ears (triangles)
                Path { p in
                    p.move(to: CGPoint(x: w * 0.60, y: h * 0.28))
                    p.addLine(to: CGPoint(x: w * 0.55, y: h * 0.10))
                    p.addLine(to: CGPoint(x: w * 0.70, y: h * 0.22))
                    p.closeSubpath()
                }
                .fill(color)
                Path { p in
                    p.move(to: CGPoint(x: w * 0.84, y: h * 0.28))
                    p.addLine(to: CGPoint(x: w * 0.90, y: h * 0.10))
                    p.addLine(to: CGPoint(x: w * 0.75, y: h * 0.22))
                    p.closeSubpath()
                }
                .fill(color)

                // Eyes
                Circle().fill(Color.black).frame(width: 3, height: 3)
                    .position(x: w * 0.68, y: h * 0.42)
                Circle().fill(Color.black).frame(width: 3, height: 3)
                    .position(x: w * 0.78, y: h * 0.42)

                // Whiskers
                ForEach(0..<3, id: \.self) { i in
                    let offset = Double(i - 1) * 0.04
                    Path { p in
                        p.move(to: CGPoint(x: w * 0.66, y: h * (0.52 + offset)))
                        p.addLine(to: CGPoint(x: w * 0.50, y: h * (0.50 + offset)))
                    }
                    .stroke(color.opacity(0.7), lineWidth: 0.6)
                    Path { p in
                        p.move(to: CGPoint(x: w * 0.80, y: h * (0.52 + offset)))
                        p.addLine(to: CGPoint(x: w * 0.96, y: h * (0.50 + offset)))
                    }
                    .stroke(color.opacity(0.7), lineWidth: 0.6)
                }
            }
        }
    }
}

struct PokeballView: View {
    var body: some View {
        GeometryReader { geo in
            let size = min(geo.size.width, geo.size.height)
            ZStack {
                // Top half red
                Circle()
                    .fill(Color(hex: "#FF0000"))
                    .frame(width: size, height: size)
                    .mask(
                        Rectangle()
                            .frame(width: size, height: size / 2)
                            .offset(y: -size / 4)
                    )
                // Bottom half white
                Circle()
                    .fill(Color.white)
                    .frame(width: size, height: size)
                    .mask(
                        Rectangle()
                            .frame(width: size, height: size / 2)
                            .offset(y: size / 4)
                    )
                // Outer outline
                Circle()
                    .stroke(Color.black, lineWidth: 2)
                    .frame(width: size, height: size)
                // Horizontal band
                Rectangle()
                    .fill(Color.black)
                    .frame(width: size, height: size * 0.08)
                // Center white button bg
                Circle()
                    .fill(Color.white)
                    .frame(width: size * 0.32, height: size * 0.32)
                    .overlay(
                        Circle().stroke(Color.black, lineWidth: 2)
                    )
                // Inner small black dot
                Circle()
                    .fill(Color.white)
                    .frame(width: size * 0.18, height: size * 0.18)
                    .overlay(Circle().stroke(Color.black, lineWidth: 1.5))
            }
            .frame(width: geo.size.width, height: geo.size.height)
        }
    }
}

struct CupcakeView: View {
    let color: Color
    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height
            ZStack {
                // Frosting dome (top)
                Path { p in
                    p.move(to: CGPoint(x: w * 0.1, y: h * 0.55))
                    p.addQuadCurve(to: CGPoint(x: w * 0.9, y: h * 0.55),
                                   control: CGPoint(x: w * 0.5, y: h * 0.05))
                    p.closeSubpath()
                }
                .fill(color)

                // Corrugated base
                Path { p in
                    p.move(to: CGPoint(x: w * 0.15, y: h * 0.55))
                    p.addLine(to: CGPoint(x: w * 0.85, y: h * 0.55))
                    p.addLine(to: CGPoint(x: w * 0.75, y: h * 0.98))
                    let segments = 6
                    let startX = w * 0.75
                    let endX = w * 0.25
                    let segWidth = (startX - endX) / CGFloat(segments)
                    for i in 0...segments {
                        let x = startX - CGFloat(i) * segWidth
                        let y = h * (i % 2 == 0 ? 0.92 : 0.98)
                        p.addLine(to: CGPoint(x: x, y: y))
                    }
                    p.addLine(to: CGPoint(x: w * 0.15, y: h * 0.55))
                    p.closeSubpath()
                }
                .fill(Color(hex: "#D4A574"))

                // Wings on sides
                Ellipse()
                    .fill(color.opacity(0.6))
                    .frame(width: w * 0.22, height: h * 0.12)
                    .position(x: w * 0.10, y: h * 0.40)
                Ellipse()
                    .fill(color.opacity(0.6))
                    .frame(width: w * 0.22, height: h * 0.12)
                    .position(x: w * 0.90, y: h * 0.40)

                // Eyes
                Circle().fill(Color.black).frame(width: 4, height: 4)
                    .position(x: w * 0.38, y: h * 0.35)
                Circle().fill(Color.black).frame(width: 4, height: 4)
                    .position(x: w * 0.62, y: h * 0.35)

                // Cherry on top
                Circle()
                    .fill(Color(hex: "#FF0033"))
                    .frame(width: w * 0.16, height: w * 0.16)
                    .position(x: w * 0.5, y: h * 0.12)
            }
        }
    }
}

struct BroomstickView: View {
    let color: Color
    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height
            ZStack {
                // Stick (angled)
                Path { p in
                    p.move(to: CGPoint(x: w * 0.95, y: h * 0.40))
                    p.addLine(to: CGPoint(x: w * 0.25, y: h * 0.60))
                    p.addLine(to: CGPoint(x: w * 0.25, y: h * 0.66))
                    p.addLine(to: CGPoint(x: w * 0.95, y: h * 0.46))
                    p.closeSubpath()
                }
                .fill(Color(hex: "#8B5A2B"))

                // Bristles (fan of lines at the left end)
                ForEach(0..<8, id: \.self) { i in
                    let angle = Double(i - 4) * 8.0
                    Path { p in
                        p.move(to: CGPoint(x: w * 0.25, y: h * 0.63))
                        p.addLine(to: CGPoint(x: w * 0.02, y: h * 0.63))
                    }
                    .stroke(Color(hex: "#D4A017"), lineWidth: 2)
                    .rotationEffect(.degrees(angle), anchor: UnitPoint(x: 0.25, y: 0.63))
                }

                // Witch hat above right
                Path { p in
                    p.move(to: CGPoint(x: w * 0.70, y: h * 0.18))
                    p.addLine(to: CGPoint(x: w * 0.55, y: h * 0.50))
                    p.addLine(to: CGPoint(x: w * 0.88, y: h * 0.50))
                    p.closeSubpath()
                }
                .fill(color)
                // Brim
                Ellipse()
                    .fill(color)
                    .frame(width: w * 0.42, height: h * 0.10)
                    .position(x: w * 0.71, y: h * 0.50)
                // Hat band
                Rectangle()
                    .fill(Color(hex: "#FFD700"))
                    .frame(width: w * 0.28, height: 3)
                    .position(x: w * 0.70, y: h * 0.44)
            }
        }
    }
}

struct PixelPlaneView: View {
    let color: Color
    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height
            let p: CGFloat = max(w / 14.0, 4) // pixel size
            // Pixel art plane silhouette (rows of rectangles)
            // Coords are (col, row) relative to a 13x6 grid
            let pixels: [(Int, Int)] = [
                // Nose
                (12, 2), (12, 3),
                // Front body
                (11, 2), (11, 3),
                (10, 2), (10, 3),
                (9, 2), (9, 3),
                // Center body & cockpit
                (8, 2), (8, 3),
                (7, 1), (7, 2), (7, 3), (7, 4),
                (6, 1), (6, 2), (6, 3), (6, 4),
                // Wings (vertical)
                (5, 0), (5, 1), (5, 2), (5, 3), (5, 4), (5, 5),
                // Tail body
                (4, 2), (4, 3),
                (3, 2), (3, 3),
                // Tail fins
                (2, 1), (2, 2), (2, 3), (2, 4),
                (1, 1), (1, 4)
            ]
            ZStack(alignment: .topLeading) {
                ForEach(0..<pixels.count, id: \.self) { i in
                    let px = pixels[i]
                    Rectangle()
                        .fill(color)
                        .frame(width: p, height: p)
                        .position(x: CGFloat(px.0) * p + p/2, y: CGFloat(px.1) * p + p/2)
                }
            }
            .frame(width: w, height: h, alignment: .center)
        }
    }
}

struct PencilDoodleShape: Shape {
    // Same as fighter jet but with control points wobbly
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let w = rect.width
        let h = rect.height
        // Fuselage as wavy curves
        path.move(to: CGPoint(x: w * 0.95, y: h * 0.42))
        path.addCurve(
            to: CGPoint(x: w * 0.10, y: h * 0.45),
            control1: CGPoint(x: w * 0.70, y: h * 0.30),
            control2: CGPoint(x: w * 0.30, y: h * 0.34)
        )
        path.addLine(to: CGPoint(x: w * 0.05, y: h * 0.50))
        path.addLine(to: CGPoint(x: w * 0.05, y: h * 0.60))
        path.addLine(to: CGPoint(x: w * 0.12, y: h * 0.62))
        path.addCurve(
            to: CGPoint(x: w * 0.95, y: h * 0.58),
            control1: CGPoint(x: w * 0.30, y: h * 0.70),
            control2: CGPoint(x: w * 0.70, y: h * 0.68)
        )
        path.closeSubpath()

        // Upper wing
        path.move(to: CGPoint(x: w * 0.55, y: h * 0.35))
        path.addCurve(
            to: CGPoint(x: w * 0.25, y: h * 0.06),
            control1: CGPoint(x: w * 0.45, y: h * 0.20),
            control2: CGPoint(x: w * 0.32, y: h * 0.14)
        )
        path.addLine(to: CGPoint(x: w * 0.18, y: h * 0.06))
        path.addLine(to: CGPoint(x: w * 0.25, y: h * 0.40))
        path.closeSubpath()

        // Lower wing
        path.move(to: CGPoint(x: w * 0.55, y: h * 0.65))
        path.addCurve(
            to: CGPoint(x: w * 0.25, y: h * 0.94),
            control1: CGPoint(x: w * 0.45, y: h * 0.80),
            control2: CGPoint(x: w * 0.32, y: h * 0.86)
        )
        path.addLine(to: CGPoint(x: w * 0.18, y: h * 0.94))
        path.addLine(to: CGPoint(x: w * 0.25, y: h * 0.60))
        path.closeSubpath()

        // Tail fin
        path.move(to: CGPoint(x: w * 0.20, y: h * 0.38))
        path.addLine(to: CGPoint(x: w * 0.10, y: h * 0.18))
        path.addLine(to: CGPoint(x: w * 0.08, y: h * 0.18))
        path.addLine(to: CGPoint(x: w * 0.08, y: h * 0.45))
        path.closeSubpath()

        return path
    }
}

// MARK: - Themed dispatcher view

struct ThemedJetShapeView: View {
    let shape: JetShapeType
    let color: Color
    let size: CGSize

    var body: some View {
        ZStack {
            switch shape {
            case .fighterJet:
                JetShape()
                    .fill(color)
                    .frame(width: size.width, height: size.height)
                JetCockpitShape()
                    .fill(Color(hex: "#A8D8EA").opacity(0.85))
                    .frame(width: size.width, height: size.height)
                JetShineShape()
                    .fill(Color.white.opacity(0.18))
                    .frame(width: size.width, height: size.height)
            case .paperAirplane:
                PaperAirplaneShape()
                    .fill(color)
                    .frame(width: size.width, height: size.height)
                PaperAirplaneCreaseShape()
                    .stroke(Color.black.opacity(0.25), lineWidth: 0.8)
                    .frame(width: size.width, height: size.height)
            case .crane:
                CraneShape()
                    .fill(color)
                    .frame(width: size.width, height: size.height)
            case .bow:
                BowView(color: color)
                    .frame(width: size.width, height: size.height)
            case .cat:
                CatView(color: color)
                    .frame(width: size.width, height: size.height)
            case .pokeball:
                PokeballView()
                    .frame(width: size.width, height: size.height)
            case .cupcake:
                CupcakeView(color: color)
                    .frame(width: size.width, height: size.height)
            case .broomstick:
                BroomstickView(color: color)
                    .frame(width: size.width, height: size.height)
            case .pixelPlane:
                PixelPlaneView(color: color)
                    .frame(width: size.width, height: size.height)
            case .pencilDoodle:
                PencilDoodleShape()
                    .stroke(color, style: StrokeStyle(lineWidth: 1.8, lineCap: .round, lineJoin: .round))
                    .frame(width: size.width, height: size.height)
            }
        }
        .frame(width: size.width, height: size.height)
    }
}

// MARK: - Idle animation helpers

private struct IdleAnimatedJet: View {
    let shape: JetShapeType
    let color: Color
    let size: CGSize
    let idleAnimation: IdleAnimation
    let amplitude: CGFloat
    let duration: Double
    let bobbingDelay: Double

    @State private var offset: CGFloat = 0
    @State private var rotation: Double = 0
    @State private var scale: CGFloat = 1.0

    var body: some View {
        ThemedJetShapeView(shape: shape, color: color, size: size)
            .offset(y: (idleAnimation == .bob || idleAnimation == .hover || idleAnimation == .breathe) ? offset : 0)
            .offset(x: (idleAnimation == .sway) ? offset : 0)
            .rotationEffect(.degrees((idleAnimation == .wiggle || idleAnimation == .wobble) ? rotation : 0))
            .scaleEffect(idleAnimation == .breathe ? scale : 1.0)
            .onAppear {
                DispatchQueue.main.asyncAfter(deadline: .now() + bobbingDelay) {
                    startIdleAnimation()
                }
            }
    }

    private func startIdleAnimation() {
        switch idleAnimation {
        case .bob:
            withAnimation(.easeInOut(duration: duration).repeatForever(autoreverses: true)) {
                offset = -amplitude
            }
        case .sway:
            withAnimation(.easeInOut(duration: duration).repeatForever(autoreverses: true)) {
                offset = amplitude
            }
        case .wiggle:
            withAnimation(.easeInOut(duration: duration).repeatForever(autoreverses: true)) {
                rotation = Double(amplitude)
            }
        case .wobble:
            withAnimation(.easeInOut(duration: duration).repeatForever(autoreverses: true)) {
                rotation = Double(amplitude)
            }
        case .hover:
            withAnimation(.easeInOut(duration: duration).repeatForever(autoreverses: true)) {
                offset = -amplitude
            }
        case .breathe:
            withAnimation(.easeInOut(duration: duration).repeatForever(autoreverses: true)) {
                scale = 1.0 + amplitude / 100.0
            }
        }
    }
}

// MARK: - Public themed JetView

struct JetView: View {
    let meeting: Meeting
    let size: CGSize
    var onTap: (() -> Void)? = nil
    let bobbingDelay: Double

    @EnvironmentObject var themeManager: ThemeManager

    var body: some View {
        let theme = themeManager.current
        IdleAnimatedJet(
            shape: theme.jetShape,
            color: meeting.color,
            size: size,
            idleAnimation: theme.idleAnimation,
            amplitude: theme.idleAmplitude,
            duration: theme.idleDuration,
            bobbingDelay: bobbingDelay
        )
        .onTapGesture { onTap?() }
        .help(meeting.title)
    }
}
