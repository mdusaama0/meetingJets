import SwiftUI

struct StickerTheme: AppTheme {
    var id = "sticker"; var displayName = "Sticker"; var icon = "🗒️"; var category: ThemeCategory = .general
    var backgroundPrimary = Color(hex: "#F2ECD8"); var backgroundSecondary = Color(hex: "#EDE4C8")
    var backgroundDock = Color(hex: "#F2ECD8")
    var textPrimary = Color(hex: "#1A1A1A"); var textSecondary = Color(hex: "#333333"); var textMuted = Color(hex: "#888888")
    var accent = Color(hex: "#E8674A"); var accentSecondary = Color(hex: "#FAD836")
    var statusWaiting = Color(hex: "#888888"); var statusActive = Color(hex: "#E8674A"); var statusDone = Color(hex: "#666666")
    var jetColors: [Color] = [Color(hex: "#E8674A"), Color(hex: "#E05880"), Color(hex: "#457B9D"), Color(hex: "#2A9D8F"), Color(hex: "#E9C46A"), Color(hex: "#F4A261")]
    var bannerGradientStart = Color(hex: "#E8674A"); var bannerGradientEnd = Color(hex: "#FAD836")
    var fontHeader = "Marker Felt Wide"; var fontBody = "Marker Felt Wide"; var fontMono = "Marker Felt Wide"; var fontBanner = "Marker Felt Wide"
    var jetShape: JetShapeType = .paperAirplane; var jetSize = CGSize(width: 90, height: 45)
    var runwayStyle: RunwayStyle = .notebook; var runwayLabel = "RUNWAY"; var runwayMarkingColor = Color(hex: "#E8674A")
    var radarStyle: RadarStyle = .sketchCircle; var radarSweepColor = Color(hex: "#E8674A"); var radarBlipColor = Color(hex: "#E8674A"); var radarBackgroundColor = Color(hex: "#EDE4C8")
    var bannerStyle: BannerStyle = .stickyNote; var bannerFont = "Marker Felt Wide"; var bannerTextColor = Color(hex: "#1A1A1A"); var bannerRotation = -2.0
    var launchEffect: LaunchEffect = .perfumePuff; var particleType: ParticleType = .stars
    var idleAnimation: IdleAnimation = .bob; var idleAmplitude: CGFloat = 5; var idleDuration = 2.0; var flyDuration = 12.0; var wobbleAmplitude: CGFloat = 6
    var labelWaiting = "STANDBY"; var labelLaunched = "LAUNCHED"; var labelCompleted = "DONE ✓"; var labelNextLaunch = "NEXT UP:"; var labelParked = "STANDBY"; var labelAirborne = "AIRBORNE"
    var backgroundEffect: BackgroundEffect = .paperTexture
    var popoverStyle: PopoverStyle = .sticker
}
