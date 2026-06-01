import SwiftUI

struct CatTheme: AppTheme {
    var id = "cat"; var displayName = "Cat"; var icon = "🐱"; var category: ThemeCategory = .wildcard
    var backgroundPrimary = Color(hex: "#FFF5E6"); var backgroundSecondary = Color(hex: "#FFEFD6")
    var backgroundDock = Color(hex: "#FFF0E0").opacity(0.97)
    var textPrimary = Color(hex: "#5C4033"); var textSecondary = Color(hex: "#A0826D"); var textMuted = Color(hex: "#C8A898")
    var accent = Color(hex: "#FF9966"); var accentSecondary = Color(hex: "#8B7355")
    var statusWaiting = Color(hex: "#FFB347"); var statusActive = Color(hex: "#FF9966"); var statusDone = Color(hex: "#8B7355")
    var jetColors: [Color] = [Color(hex: "#FF9966"),Color(hex: "#555555"),Color(hex: "#D0D0D0"),Color(hex: "#F5DEB3"),Color(hex: "#8B4513"),Color(hex: "#F8F8F8"),Color(hex: "#FFB347"),Color(hex: "#D2691E")]
    var bannerGradientStart = Color(hex: "#FF9966"); var bannerGradientEnd = Color(hex: "#FFB347")
    var fontHeader = "Helvetica Neue"; var fontBody = "Helvetica Neue Light"; var fontMono = "Helvetica Neue"; var fontBanner = "Helvetica Neue Rounded"
    var jetShape: JetShapeType = .cat; var jetSize = CGSize(width: 60, height: 55)
    var runwayStyle: RunwayStyle = .cozyShelf; var runwayLabel = "THE SHELF • CAUTION: CATS"; var runwayMarkingColor = Color(hex: "#8B7355")
    var radarStyle: RadarStyle = .yarnBall; var radarSweepColor = Color(hex: "#FF9966"); var radarBlipColor = Color(hex: "#5C4033"); var radarBackgroundColor = Color(hex: "#FFF5E6")
    var bannerStyle: BannerStyle = .fish; var bannerFont = "Helvetica Neue Rounded"; var bannerTextColor = Color(hex: "#5C4033"); var bannerRotation = -3.0
    var launchEffect: LaunchEffect = .catScramble; var particleType: ParticleType = .fur
    var idleAnimation: IdleAnimation = .sway; var idleAmplitude: CGFloat = 3; var idleDuration = 4.0; var flyDuration = 5.0; var wobbleAmplitude: CGFloat = 5
    var labelWaiting = "napping 😴"; var labelLaunched = "ZOOMIES! 🐱"; var labelCompleted = "knocked off 🫗"; var labelNextLaunch = "Next disturbance:"; var labelParked = "loafing 🍞"; var labelAirborne = "ZOOMIES! 🐱"
    var backgroundEffect: BackgroundEffect = .cozyRoom
}
