import SwiftUI

struct WitchyTheme: AppTheme {
    var id = "witchy"; var displayName = "Witchy"; var icon = "🔮"; var category: ThemeCategory = .wildcard
    var backgroundPrimary = Color(hex: "#0D0B21"); var backgroundSecondary = Color(hex: "#1A1040")
    var backgroundDock = Color(hex: "#0D0B21").opacity(0.97)
    var textPrimary = Color(hex: "#E8D5FF"); var textSecondary = Color(hex: "#9B85B5"); var textMuted = Color(hex: "#5A4A6A")
    var accent = Color(hex: "#9B59B6"); var accentSecondary = Color(hex: "#FFD700")
    var statusWaiting = Color(hex: "#E8D5FF"); var statusActive = Color(hex: "#9B59B6"); var statusDone = Color(hex: "#FFD700")
    var jetColors: [Color] = [Color(hex: "#7B2D8E"),Color(hex: "#9B59B6"),Color(hex: "#6C3483"),Color(hex: "#8E44AD"),Color(hex: "#5B2C6F"),Color(hex: "#D4A0FF"),Color(hex: "#7D3C98"),Color(hex: "#A569BD")]
    var bannerGradientStart = Color(hex: "#9B59B6"); var bannerGradientEnd = Color(hex: "#FFD700")
    var fontHeader = "Palatino-Bold"; var fontBody = "Palatino"; var fontMono = "Palatino-Italic"; var fontBanner = "Palatino-Bold"
    var jetShape: JetShapeType = .broomstick; var jetSize = CGSize(width: 95, height: 50)
    var runwayStyle: RunwayStyle = .bookshelf; var runwayLabel = "THE SHELF • DANGER ZONE"; var runwayMarkingColor = Color(hex: "#FFD700")
    var radarStyle: RadarStyle = .crystalBall; var radarSweepColor = Color(hex: "#9B59B6"); var radarBlipColor = Color(hex: "#FFD700"); var radarBackgroundColor = Color(hex: "#0D0B21")
    var bannerStyle: BannerStyle = .scroll; var bannerFont = "Palatino-Bold"; var bannerTextColor = Color(hex: "#3D1C54"); var bannerRotation = -1.0
    var launchEffect: LaunchEffect = .magicBurst; var particleType: ParticleType = .sparkles
    var idleAnimation: IdleAnimation = .sway; var idleAmplitude: CGFloat = 5; var idleDuration = 3.0; var flyDuration = 5.5; var wobbleAmplitude: CGFloat = 6
    var labelWaiting = "brewing 🧪"; var labelLaunched = "flying 🔮"; var labelCompleted = "vanished ✨"; var labelNextLaunch = "Next spell:"; var labelParked = "brewing 🧪"; var labelAirborne = "soaring 🔮"
    var backgroundEffect: BackgroundEffect = .constellations
}
