import SwiftUI

struct FlyingJetOverlayView: View {
    @ObservedObject var windowManager: WindowManager
    @EnvironmentObject var themeManager: ThemeManager

    @State private var jetX:      CGFloat = -200
    @State private var jetY:      CGFloat = 0     // lead jet Y (for particle trail)
    @State private var wobbleY:   CGFloat = 0     // shared wobble — whole formation moves together
    @State private var isAnimating = false
    @State private var currentLeadId: UUID? = nil
    @State private var showLaunchEffect = false

    let jetWidth:  CGFloat = 140
    let jetHeight: CGFloat = 70
    let biplaneW:  CGFloat = 540
    let biplaneH:  CGFloat = 160

    var body: some View {
        let theme     = themeManager.current
        let isSticker = theme.popoverStyle == .sticker
        GeometryReader { geo in
            ZStack {
                Color.clear

                let formation = windowManager.currentFormation
                if !formation.isEmpty && isAnimating {
                    ForEach(Array(formation.enumerated()), id: \.element.id) { rank, meeting in
                        let yFrac = formationY(rank: rank, total: formation.count)
                        let xOff  = formationXOffset(rank: rank)

                        if isSticker && !meeting.imageName.isEmpty {
                            BiplaneWithBannerView(meeting: meeting, w: biplaneW, h: biplaneH)
                                .position(x: jetX + xOff, y: geo.size.height * yFrac + wobbleY)
                        } else {
                            // Particle trail + launch effect only for the lead jet
                            if rank == 0 {
                                ParticleTrailView(
                                    particleType: theme.particleType,
                                    jetColor:     meeting.color,
                                    jetX:         $jetX,
                                    jetY:         $jetY
                                )
                                if showLaunchEffect {
                                    LaunchEffectView(
                                        effect:    theme.launchEffect,
                                        color:     meeting.color,
                                        isVisible: $showLaunchEffect
                                    )
                                    .position(x: 100, y: geo.size.height * yFrac)
                                }
                            }

                            ZStack(alignment: .topLeading) {
                                BannerView(meeting: meeting)
                                    .offset(x: -10, y: jetHeight * 0.5)
                                ThemedJetShapeView(
                                    shape: theme.jetShape,
                                    color: meeting.color,
                                    size:  CGSize(width: jetWidth, height: jetHeight)
                                )
                            }
                            .position(x: jetX + xOff, y: geo.size.height * yFrac + wobbleY)
                        }
                    }
                }
            }
            .onChange(of: windowManager.currentFormation.first?.id) { newId in
                if let id = newId, id != currentLeadId {
                    currentLeadId = id
                    let count = windowManager.currentFormation.count
                    startFlyAnimation(in: geo.size, isSticker: isSticker, count: count)
                }
            }
        }
        .ignoresSafeArea()
    }

    // MARK: - Formation geometry

    /// Y as a fraction of screen height for each rank in a formation.
    private func formationY(rank: Int, total: Int) -> CGFloat {
        let table: [[CGFloat]] = [
            [0.38],                               // 1 jet
            [0.33, 0.50],                         // 2 jets — wingman
            [0.28, 0.20, 0.44],                   // 3 jets — V
            [0.28, 0.20, 0.42, 0.15],             // 4 jets
            [0.28, 0.20, 0.42, 0.15, 0.52],       // 5 jets
        ]
        let row = min(total - 1, table.count - 1)
        return rank < table[row].count ? table[row][rank] : 0.38
    }

    /// Horizontal offset behind the lead jet (negative = further left/behind).
    private func formationXOffset(rank: Int) -> CGFloat {
        CGFloat(rank) * -100
    }

    // MARK: - Animation

    private func startFlyAnimation(in size: CGSize, isSticker: Bool, count: Int) {
        let theme = themeManager.current
        let flyingWidth = isSticker ? biplaneW : jetWidth
        // Start far enough left that even the rearmost jet is off-screen
        let maxBack = CGFloat(max(count - 1, 0)) * 100
        jetX   = -(flyingWidth / 2 + maxBack + 50)
        jetY   = size.height * formationY(rank: 0, total: count)
        wobbleY = 0
        isAnimating = true
        showLaunchEffect = !isSticker

        let amp = theme.wobbleAmplitude
        withAnimation(.easeInOut(duration: 0.5).repeatForever(autoreverses: true)) {
            wobbleY = amp
        }

        let duration = theme.flyDuration
        withAnimation(.linear(duration: duration)) {
            jetX = size.width + flyingWidth / 2 + 100
        }

        // Keep jetY in sync for the particle trail
        if !isSticker {
            Timer.scheduledTimer(withTimeInterval: 0.05, repeats: true) { timer in
                jetY = size.height * self.formationY(rank: 0, total: self.windowManager.currentFormation.count) + self.wobbleY
                if !self.isAnimating { timer.invalidate() }
            }
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + duration + 0.5) {
            isAnimating = false
        }
    }
}

// MARK: - Aerial ribbon banner shape

struct AerialBannerShape: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        let notch = rect.height * 0.30
        let point = rect.height * 0.42
        p.move(to: CGPoint(x: notch,              y: 0))
        p.addLine(to: CGPoint(x: rect.width - point, y: 0))
        p.addLine(to: CGPoint(x: rect.width,         y: rect.midY))
        p.addLine(to: CGPoint(x: rect.width - point, y: rect.height))
        p.addLine(to: CGPoint(x: notch,              y: rect.height))
        p.addLine(to: CGPoint(x: 0,                  y: rect.midY))
        p.closeSubpath()
        return p
    }
}

// MARK: - Biplane with aerial banner (sticker theme)

struct BiplaneWithBannerView: View {
    let meeting: Meeting
    let w: CGFloat
    let h: CGFloat

    private let bannerW: CGFloat = 235
    private let ropeW:   CGFloat = 48
    private let bannerH: CGFloat = 56

    var body: some View {
        let jetW  = w - bannerW - ropeW
        let name  = meeting.imageName.replacingOccurrences(of: "biplane-", with: "jet-")
        let notch = bannerH * 0.30
        let point = bannerH * 0.42

        HStack(alignment: .center, spacing: 0) {
            ZStack {
                AerialBannerShape().fill(Color.white)
                    .shadow(color: .black.opacity(0.18), radius: 5, x: 0, y: 3)
                AerialBannerShape().stroke(Color(hex: "#D0C8B8"), lineWidth: 1)
                Text(meeting.title.uppercased())
                    .font(.custom("Marker Felt Wide", size: 14))
                    .foregroundColor(Color(hex: "#1A1A1A"))
                    .lineLimit(1).minimumScaleFactor(0.45)
                    .frame(maxWidth: .infinity)
                    .padding(.leading, notch + 10)
                    .padding(.trailing, point + 8)
            }
            .frame(width: bannerW, height: bannerH)

            Rectangle().fill(Color(hex: "#222222")).frame(width: ropeW, height: 2)

            Image(name).resizable().aspectRatio(contentMode: .fit)
                .frame(width: jetW, height: h)
        }
        .frame(width: w, height: h)
    }
}
