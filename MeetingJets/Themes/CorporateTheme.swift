import SwiftUI

struct CorporateTheme: AppTheme {
    var id = "corporate"; var displayName = "Corporate"; var icon = "🏢"; var category: ThemeCategory = .general
    var backgroundPrimary = Color(hex: "#F8F9FA"); var backgroundSecondary = Color.white
    var backgroundDock = Color.white.opacity(0.9)
    var textPrimary = Color(hex: "#1D1D1F"); var textSecondary = Color(hex: "#86868B"); var textMuted = Color(hex: "#C7C7CC")
    var accent = Color(hex: "#0071E3"); var accentSecondary = Color(hex: "#34C759")
    var statusWaiting = Color(hex: "#FF9F0A"); var statusActive = Color(hex: "#0071E3"); var statusDone = Color(hex: "#34C759")
    var jetColors: [Color] = [Color(hex: "#5B7B9A"),Color(hex: "#7A8B6E"),Color(hex: "#9B8577"),Color(hex: "#6B7B8E"),Color(hex: "#8B7B9A"),Color(hex: "#7B9B8E"),Color(hex: "#9B8B7B"),Color(hex: "#7B8B9B")]
    var bannerGradientStart = Color(hex: "#F8F9FA"); var bannerGradientEnd = Color.white
    var fontHeader = ""; var fontBody = ""; var fontMono = ""; var fontBanner = ""
    var jetShape: JetShapeType = .paperAirplane; var jetSize = CGSize(width: 85, height: 42)
    var runwayStyle: RunwayStyle = .frosted; var runwayLabel = ""; var runwayMarkingColor = Color.clear
    var radarStyle: RadarStyle = .minimal; var radarSweepColor = Color(hex: "#0071E3").opacity(0.5); var radarBlipColor = Color(hex: "#0071E3"); var radarBackgroundColor = Color(hex: "#F8F9FA")
    var bannerStyle: BannerStyle = .frostedPill; var bannerFont = ""; var bannerTextColor = Color(hex: "#1D1D1F"); var bannerRotation = 0.0
    var launchEffect: LaunchEffect = .neonFlash; var particleType: ParticleType = .sparkles
    var idleAnimation: IdleAnimation = .breathe; var idleAmplitude: CGFloat = 3; var idleDuration = 3.0; var flyDuration = 6.0; var wobbleAmplitude: CGFloat = 4
    var labelWaiting = "upcoming"; var labelLaunched = "in progress"; var labelCompleted = "done"; var labelNextLaunch = "Next meeting:"; var labelParked = "upcoming"; var labelAirborne = "in progress"
    var backgroundEffect: BackgroundEffect = .none
}
