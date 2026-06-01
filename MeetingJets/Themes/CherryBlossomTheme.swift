import SwiftUI

struct CherryBlossomTheme: AppTheme {
    var id = "cherryblossom"; var displayName = "Cherry Blossom"; var icon = "🌸"; var category: ThemeCategory = .girly
    var backgroundPrimary = Color(hex: "#F7F0F5"); var backgroundSecondary = Color(hex: "#EDE4E8")
    var backgroundDock = Color(hex: "#F5EDF2").opacity(0.97)
    var textPrimary = Color(hex: "#5C4A4F"); var textSecondary = Color(hex: "#9B8A8F"); var textMuted = Color(hex: "#C4B0B5")
    var accent = Color(hex: "#FFB7C5"); var accentSecondary = Color(hex: "#FF92A5")
    var statusWaiting = Color(hex: "#FFB7C5"); var statusActive = Color(hex: "#FF92A5"); var statusDone = Color(hex: "#9B8A8F")
    var jetColors: [Color] = [Color(hex: "#FFB7C5"),Color(hex: "#FF92A5"),Color(hex: "#E8D0D5"),Color(hex: "#D4B0B8"),Color(hex: "#F0C0C8"),Color(hex: "#FADADD"),Color(hex: "#C8A0A8"),Color(hex: "#E0B8C0")]
    var bannerGradientStart = Color(hex: "#FFB7C5"); var bannerGradientEnd = Color(hex: "#FADADD")
    var fontHeader = "Georgia-Bold"; var fontBody = "Georgia"; var fontMono = "Georgia"; var fontBanner = "Zapf Chancery"
    var jetShape: JetShapeType = .crane; var jetSize = CGSize(width: 90, height: 52)
    var runwayStyle: RunwayStyle = .bridge; var runwayLabel = "SAKURA PATH"; var runwayMarkingColor = Color(hex: "#FFB7C5")
    var radarStyle: RadarStyle = .ensoCircle; var radarSweepColor = Color(hex: "#FF92A5"); var radarBlipColor = Color(hex: "#FFB7C5"); var radarBackgroundColor = Color(hex: "#F7F0F5")
    var bannerStyle: BannerStyle = .ribbon; var bannerFont = "Zapf Chancery"; var bannerTextColor = Color(hex: "#5C4A4F"); var bannerRotation = -1.0
    var launchEffect: LaunchEffect = .petalScatter; var particleType: ParticleType = .petals
    var idleAnimation: IdleAnimation = .hover; var idleAmplitude: CGFloat = 4; var idleDuration = 4.0; var flyDuration = 6.5; var wobbleAmplitude: CGFloat = 5
    var labelWaiting = "waiting 🌸"; var labelLaunched = "in flight 🕊️"; var labelCompleted = "arrived 🏯"; var labelNextLaunch = "Next bloom:"; var labelParked = "resting 🌸"; var labelAirborne = "soaring 🕊️"
    var backgroundEffect: BackgroundEffect = .fallingPetals
}
