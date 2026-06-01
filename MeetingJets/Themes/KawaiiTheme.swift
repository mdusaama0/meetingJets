import SwiftUI

struct KawaiiTheme: AppTheme {
    var id = "kawaii"; var displayName = "Kawaii"; var icon = "🍰"; var category: ThemeCategory = .girly
    var backgroundPrimary = Color(hex: "#FFF0F5"); var backgroundSecondary = Color(hex: "#F0FFF0")
    var backgroundDock = Color(hex: "#FFF5FA").opacity(0.97)
    var textPrimary = Color(hex: "#FF69B4"); var textSecondary = Color(hex: "#DDA0DD"); var textMuted = Color(hex: "#E8C8E8")
    var accent = Color(hex: "#FF69B4"); var accentSecondary = Color(hex: "#FFD700")
    var statusWaiting = Color(hex: "#FFB6C1"); var statusActive = Color(hex: "#FF69B4"); var statusDone = Color(hex: "#98FB98")
    var jetColors: [Color] = [Color(hex: "#FFB6C1"),Color(hex: "#ADD8E6"),Color(hex: "#98FB98"),Color(hex: "#DDA0DD"),Color(hex: "#FFDAB9"),Color(hex: "#E6E6FA"),Color(hex: "#FFC0CB"),Color(hex: "#B0E0E6")]
    var bannerGradientStart = Color(hex: "#FFB6C1"); var bannerGradientEnd = Color(hex: "#ADD8E6")
    var fontHeader = "Helvetica Neue Rounded"; var fontBody = "Helvetica Neue"; var fontMono = "Helvetica Neue"; var fontBanner = "Helvetica Neue Rounded"
    var jetShape: JetShapeType = .cupcake; var jetSize = CGSize(width: 55, height: 65)
    var runwayStyle: RunwayStyle = .rainbow; var runwayLabel = "✨ SWEET RUNWAY ✨"; var runwayMarkingColor = Color(hex: "#FF69B4")
    var radarStyle: RadarStyle = .cookie; var radarSweepColor = Color(hex: "#FF69B4"); var radarBlipColor = Color(hex: "#FF69B4"); var radarBackgroundColor = Color(hex: "#D2A679")
    var bannerStyle: BannerStyle = .speechBubble; var bannerFont = "Helvetica Neue Rounded"; var bannerTextColor = Color(hex: "#FF69B4"); var bannerRotation = 0.0
    var launchEffect: LaunchEffect = .cottonCandy; var particleType: ParticleType = .hearts
    var idleAnimation: IdleAnimation = .wiggle; var idleAmplitude: CGFloat = 5; var idleDuration = 1.5; var flyDuration = 6.0; var wobbleAmplitude: CGFloat = 6
    var labelWaiting = "waiting ✨"; var labelLaunched = "wheee! 🧁"; var labelCompleted = "yay! 🌈"; var labelNextLaunch = "Next treat:"; var labelParked = "chillin ✨"; var labelAirborne = "wheee! 🧁"
    var backgroundEffect: BackgroundEffect = .floatingHearts
}
