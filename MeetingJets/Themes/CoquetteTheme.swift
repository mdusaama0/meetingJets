import SwiftUI

struct CoquetteTheme: AppTheme {
    var id = "coquette"; var displayName = "Coquette"; var icon = "🎀"; var category: ThemeCategory = .girly
    var backgroundPrimary = Color(hex: "#FFF5F0"); var backgroundSecondary = Color(hex: "#FFEEE8")
    var backgroundDock = Color(hex: "#FFF0EA").opacity(0.97)
    var textPrimary = Color(hex: "#8B6B61"); var textSecondary = Color(hex: "#C4A69D"); var textMuted = Color(hex: "#DDD0CC")
    var accent = Color(hex: "#E8A0BF"); var accentSecondary = Color(hex: "#B08D7B")
    var statusWaiting = Color(hex: "#E8A0BF"); var statusActive = Color(hex: "#D4607A"); var statusDone = Color(hex: "#B08D7B")
    var jetColors: [Color] = [Color(hex: "#E8A0BF"),Color(hex: "#F0C4D0"),Color(hex: "#D4A0A0"),Color(hex: "#C4B0D0"),Color(hex: "#E0B0B0"),Color(hex: "#F0D0D0"),Color(hex: "#D0A0C0"),Color(hex: "#E0C0D0")]
    var bannerGradientStart = Color(hex: "#E8A0BF"); var bannerGradientEnd = Color(hex: "#F0D0D0")
    var fontHeader = "Georgia-Bold"; var fontBody = "Georgia"; var fontMono = "Georgia-Italic"; var fontBanner = "Zapf Chancery"
    var jetShape: JetShapeType = .bow; var jetSize = CGSize(width: 88, height: 50)
    var runwayStyle: RunwayStyle = .velvet; var runwayLabel = "THE VELVET SHELF"; var runwayMarkingColor = Color(hex: "#F0D0D0")
    var radarStyle: RadarStyle = .vanityMirror; var radarSweepColor = Color(hex: "#E8A0BF"); var radarBlipColor = Color(hex: "#D4607A"); var radarBackgroundColor = Color(hex: "#FFF5F0")
    var bannerStyle: BannerStyle = .envelope; var bannerFont = "Zapf Chancery"; var bannerTextColor = Color(hex: "#8B6B61"); var bannerRotation = -1.5
    var launchEffect: LaunchEffect = .perfumePuff; var particleType: ParticleType = .hearts
    var idleAnimation: IdleAnimation = .sway; var idleAmplitude: CGFloat = 4; var idleDuration = 3.0; var flyDuration = 6.0; var wobbleAmplitude: CGFloat = 5
    var labelWaiting = "waiting 🎀"; var labelLaunched = "she's off 💌"; var labelCompleted = "done 🪞"; var labelNextLaunch = "Next darling:"; var labelParked = "resting 🎀"; var labelAirborne = "flying 💌"
    var backgroundEffect: BackgroundEffect = .floatingHearts
}
