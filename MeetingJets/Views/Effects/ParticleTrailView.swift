import SwiftUI

struct ParticleTrailView: View {
    let particleType: ParticleType
    let jetColor: Color
    @Binding var jetX: CGFloat
    @Binding var jetY: CGFloat

    @State private var particles: [TrailParticle] = []
    @State private var spawnTimer: Timer?

    var body: some View {
        ZStack {
            ForEach(particles) { p in
                particleShape(for: p)
                    .position(x: p.x, y: p.y)
                    .opacity(p.opacity)
                    .scaleEffect(p.scale)
            }
        }
        .onAppear { startSpawning() }
        .onDisappear { spawnTimer?.invalidate(); spawnTimer = nil }
    }

    @ViewBuilder
    private func particleShape(for p: TrailParticle) -> some View {
        switch particleType {
        case .smoke:
            Circle().fill(Color.gray.opacity(0.5)).frame(width: 8, height: 8)
        case .hearts:
            Text("♡").font(.system(size: 10)).foregroundColor(jetColor)
        case .sparkles:
            Image(systemName: "sparkle").font(.system(size: 8)).foregroundColor(jetColor)
        case .petals:
            PetalShape().fill(jetColor.opacity(0.7)).frame(width: 8, height: 10)
        case .fur:
            FurTuftShape().stroke(jetColor.opacity(0.6), lineWidth: 0.8).frame(width: 10, height: 8)
        case .stars:
            StarShape(points: 4).fill(jetColor).frame(width: 6, height: 6)
        case .pixels:
            Rectangle().fill(jetColor.opacity(0.8)).frame(width: 4, height: 4)
        case .goldDust:
            Rectangle().fill(Color(hex: "#FFD700").opacity(0.9)).frame(width: 2, height: 2)
        case .evolutionDiamonds:
            Diamond().fill(Color.white.opacity(0.9)).frame(width: 6, height: 6)
        }
    }

    private func startSpawning() {
        spawnTimer?.invalidate()
        let timer = Timer.scheduledTimer(withTimeInterval: 0.08, repeats: true) { _ in
            spawnParticle()
            updateParticles()
        }
        RunLoop.main.add(timer, forMode: .common)
        spawnTimer = timer
    }

    private func spawnParticle() {
        let p = TrailParticle(
            x: jetX - 20 + CGFloat.random(in: -5...5),
            y: jetY + CGFloat.random(in: -8...8),
            vx: CGFloat.random(in: -15 ... -5),
            vy: CGFloat.random(in: -3...3),
            opacity: 0.8,
            scale: 1.0
        )
        particles.append(p)
        if particles.count > 40 { particles.removeFirst() }
    }

    private func updateParticles() {
        for i in particles.indices {
            particles[i].x += particles[i].vx * 0.08
            particles[i].y += particles[i].vy * 0.08
            particles[i].opacity *= 0.9
            particles[i].scale += 0.03
        }
        particles.removeAll { $0.opacity < 0.05 }
    }
}

struct TrailParticle: Identifiable {
    let id = UUID()
    var x, y, vx, vy, opacity, scale: CGFloat
}

// MARK: - Particle shapes

struct FurTuftShape: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        let cx = rect.midX; let cy = rect.midY
        for i in 0..<5 {
            let angle = (Double(i) / 5.0) * Double.pi
            let ex = cx + rect.width * 0.5 * CGFloat(cos(angle))
            let ey = cy - rect.height * 0.5 * CGFloat(abs(sin(angle)))
            p.move(to: CGPoint(x: cx, y: cy))
            p.addLine(to: CGPoint(x: ex, y: ey))
        }
        return p
    }
}

struct StarShape: Shape {
    let points: Int
    func path(in rect: CGRect) -> Path {
        var p = Path()
        let cx = rect.midX; let cy = rect.midY
        let r1 = min(rect.width, rect.height) / 2
        let r2 = r1 * 0.4
        for i in 0..<(points * 2) {
            let angle = (Double(i) / Double(points * 2)) * 2 * Double.pi - Double.pi / 2
            let r = i % 2 == 0 ? r1 : r2
            let x = cx + r * CGFloat(cos(angle))
            let y = cy + r * CGFloat(sin(angle))
            if i == 0 { p.move(to: CGPoint(x: x, y: y)) }
            else { p.addLine(to: CGPoint(x: x, y: y)) }
        }
        p.closeSubpath()
        return p
    }
}

struct Diamond: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        p.move(to: CGPoint(x: rect.midX, y: rect.minY))
        p.addLine(to: CGPoint(x: rect.maxX, y: rect.midY))
        p.addLine(to: CGPoint(x: rect.midX, y: rect.maxY))
        p.addLine(to: CGPoint(x: rect.minX, y: rect.midY))
        p.closeSubpath()
        return p
    }
}
