import SwiftUI

struct LaunchEffectView: View {
    let effect: LaunchEffect
    let color: Color
    @Binding var isVisible: Bool

    @State private var scale: CGFloat = 0
    @State private var opacity: Double = 1
    @State private var rotation: Double = 0

    var body: some View {
        Group {
            switch effect {
            case .explosion:
                ExplosionBurstView(color: color, scale: scale, opacity: opacity)
            case .perfumePuff:
                PerfumePuffView(color: color, scale: scale, opacity: opacity)
            case .cottonCandy:
                CottonCandyBurstView(color: color, scale: scale, opacity: opacity)
            case .magicBurst:
                MagicBurstView(color: color, scale: scale, opacity: opacity, rotation: rotation)
            case .catScramble:
                CatScrambleView(color: color, scale: scale, opacity: opacity)
            case .glitterBurst:
                GlitterBurstView(color: color, scale: scale, opacity: opacity)
            case .pixelBurst:
                PixelBurstView(color: color, scale: scale, opacity: opacity)
            case .neonFlash:
                NeonFlashView(color: color, scale: scale, opacity: opacity)
            case .petalScatter:
                PetalScatterView(color: color, scale: scale, opacity: opacity)
            case .pokeballOpen:
                PokeballOpenView(color: color, scale: scale, opacity: opacity)
            }
        }
        .onAppear {
            withAnimation(.easeOut(duration: 0.5)) { scale = 2.5; opacity = 0 }
            withAnimation(.linear(duration: 0.6)) { rotation = 360 }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.7) { isVisible = false }
        }
    }
}

// MARK: - Burst views

struct ExplosionBurstView: View {
    let color: Color
    let scale: CGFloat
    let opacity: Double
    var body: some View {
        ZStack {
            Circle()
                .fill(RadialGradient(gradient: Gradient(colors: [Color(hex: "#FFCC00"), Color(hex: "#FF6B35"), Color.clear]),
                                     center: .center, startRadius: 0, endRadius: 30))
                .frame(width: 60, height: 60)
            ForEach(0..<8, id: \.self) { i in
                Rectangle()
                    .fill(Color(hex: "#FF6B35"))
                    .frame(width: 28, height: 2)
                    .offset(x: 22)
                    .rotationEffect(.degrees(Double(i) * 45))
            }
        }
        .scaleEffect(scale)
        .opacity(opacity)
    }
}

struct PerfumePuffView: View {
    let color: Color
    let scale: CGFloat
    let opacity: Double
    var body: some View {
        ZStack {
            ForEach(0..<3, id: \.self) { i in
                Circle()
                    .fill(color.opacity(0.45))
                    .frame(width: 38, height: 38)
                    .offset(x: CGFloat([-8, 8, 0][i]), y: CGFloat([4, 4, -8][i]))
                    .blur(radius: 3)
            }
        }
        .scaleEffect(scale)
        .opacity(opacity)
    }
}

struct CottonCandyBurstView: View {
    let color: Color
    let scale: CGFloat
    let opacity: Double
    private let palette: [Color] = [Color(hex: "#FFB6C1"), Color(hex: "#ADD8E6"), Color(hex: "#FFDAB9"), Color(hex: "#E6E6FA"), Color(hex: "#98FB98")]
    var body: some View {
        ZStack {
            ForEach(0..<5, id: \.self) { i in
                Circle()
                    .fill(palette[i].opacity(0.7))
                    .frame(width: 32, height: 32)
                    .offset(x: CGFloat([-10, 12, -6, 10, 0][i]), y: CGFloat([-6, -4, 8, 6, 0][i]))
                    .blur(radius: 2)
            }
        }
        .scaleEffect(scale)
        .opacity(opacity)
    }
}

struct MagicBurstView: View {
    let color: Color
    let scale: CGFloat
    let opacity: Double
    let rotation: Double
    var body: some View {
        ZStack {
            ForEach(0..<10, id: \.self) { i in
                Circle()
                    .fill(i % 2 == 0 ? Color(hex: "#9B59B6") : Color(hex: "#FFD700"))
                    .frame(width: 4, height: 4)
                    .offset(x: 24)
                    .rotationEffect(.degrees(Double(i) * 36))
            }
            ForEach(0..<8, id: \.self) { i in
                Circle()
                    .fill(Color(hex: "#FFD700"))
                    .frame(width: 3, height: 3)
                    .offset(x: 14)
                    .rotationEffect(.degrees(Double(i) * 45 + 22))
            }
        }
        .rotationEffect(.degrees(rotation))
        .scaleEffect(scale)
        .opacity(opacity)
    }
}

struct CatScrambleView: View {
    let color: Color
    let scale: CGFloat
    let opacity: Double
    var body: some View {
        ZStack {
            ForEach(0..<6, id: \.self) { i in
                Text("!")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundColor(Color(hex: "#FFD700"))
                    .offset(x: 22)
                    .rotationEffect(.degrees(Double(i) * 60))
            }
            ForEach(0..<4, id: \.self) { i in
                FurTuftShape()
                    .stroke(color, lineWidth: 0.8)
                    .frame(width: 12, height: 8)
                    .offset(x: 16)
                    .rotationEffect(.degrees(Double(i) * 90 + 45))
            }
        }
        .scaleEffect(scale)
        .opacity(opacity)
    }
}

struct GlitterBurstView: View {
    let color: Color
    let scale: CGFloat
    let opacity: Double
    var body: some View {
        ZStack {
            ForEach(0..<20, id: \.self) { i in
                Diamond()
                    .fill(Color(hex: "#FFD700"))
                    .frame(width: 4, height: 4)
                    .offset(x: 18 + CGFloat(i % 3) * 4)
                    .rotationEffect(.degrees(Double(i) * 18))
            }
        }
        .scaleEffect(scale)
        .opacity(opacity)
    }
}

struct PixelBurstView: View {
    let color: Color
    let scale: CGFloat
    let opacity: Double
    private let palette: [Color] = [Color(hex: "#FC9003"), Color(hex: "#FF4466"), Color(hex: "#38B764"), Color(hex: "#73EFF7"), Color(hex: "#FFCD75"), Color(hex: "#B13E53")]
    var body: some View {
        ZStack {
            ForEach(0..<12, id: \.self) { i in
                Rectangle()
                    .fill(palette[i % palette.count])
                    .frame(width: 5, height: 5)
                    .offset(x: 18)
                    .rotationEffect(.degrees(Double(i) * 30))
            }
        }
        .scaleEffect(scale)
        .opacity(opacity)
    }
}

struct NeonFlashView: View {
    let color: Color
    let scale: CGFloat
    let opacity: Double
    var body: some View {
        ZStack {
            Circle()
                .stroke(color, lineWidth: 2)
                .frame(width: 60, height: 60)
            Circle()
                .fill(Color.white.opacity(0.65))
                .frame(width: 30, height: 30)
        }
        .scaleEffect(scale)
        .opacity(opacity)
    }
}

struct PetalScatterView: View {
    let color: Color
    let scale: CGFloat
    let opacity: Double
    private let palette: [Color] = [Color(hex: "#FFB7C5"), Color(hex: "#FF92A5"), Color(hex: "#FADADD")]
    var body: some View {
        ZStack {
            ForEach(0..<12, id: \.self) { i in
                PetalShape()
                    .fill(palette[i % palette.count].opacity(0.85))
                    .frame(width: 8, height: 12)
                    .offset(x: 22)
                    .rotationEffect(.degrees(Double(i) * 30))
            }
        }
        .scaleEffect(scale)
        .opacity(opacity)
    }
}

struct PokeballOpenView: View {
    let color: Color
    let scale: CGFloat
    let opacity: Double
    var body: some View {
        ZStack {
            Circle()
                .fill(Color.white)
                .frame(width: 50, height: 50)
            Circle()
                .stroke(Color(hex: "#FF0000"), lineWidth: 2)
                .frame(width: 60, height: 60)
        }
        .scaleEffect(scale)
        .opacity(opacity)
    }
}
