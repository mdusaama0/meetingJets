import SwiftUI

struct WhiteboardTheme: AppTheme {
    var id = "whiteboard"; var displayName = "Sketch"; var icon = "📝"; var category: ThemeCategory = .general
    var backgroundPrimary = Color(hex: "#FFF8F0"); var backgroundSecondary = Color.white
    var backgroundDock = Color(hex: "#FFFEF8").opacity(0.95)
    var textPrimary = Color(hex: "#2C2C2C"); var textSecondary = Color(hex: "#888888"); var textMuted = Color(hex: "#BBBBBB")
    var accent = Color(hex: "#2C6EAB"); var accentSecondary = Color(hex: "#E07B54")
    var statusWaiting = Color(hex: "#F0A500"); var statusActive = Color(hex: "#E07B54"); var statusDone = Color(hex: "#5B8A5E")
    var jetColors: [Color] = [Color(hex: "#E07B54"),Color(hex: "#2C6EAB"),Color(hex: "#5B8A5E"),Color(hex: "#9B5EA2"),Color(hex: "#D4A017"),Color(hex: "#C54444"),Color(hex: "#3D7A7A"),Color(hex: "#8B6A2E")]
    var bannerGradientStart = Color(hex: "#FFF9C4"); var bannerGradientEnd = Color(hex: "#FFF176")
    var fontHeader = "Caveat-Bold"; var fontBody = "Chalkboard SE"; var fontMono = "Chalkboard SE"; var fontBanner = "Chalkboard SE"
    var jetShape: JetShapeType = .pencilDoodle; var jetSize = CGSize(width: 88, height: 44)
    var runwayStyle: RunwayStyle = .notebook; var runwayLabel = "RUNWAY ✈"; var runwayMarkingColor = Color(hex: "#2C2C2C").opacity(0.5)
    var radarStyle: RadarStyle = .sketchCircle; var radarSweepColor = Color(hex: "#2C6EAB").opacity(0.5); var radarBlipColor = Color(hex: "#E07B54"); var radarBackgroundColor = Color(hex: "#FFF8F0")
    var bannerStyle: BannerStyle = .stickyNote; var bannerFont = "Chalkboard SE"; var bannerTextColor = Color(hex: "#2C2C2C"); var bannerRotation = 3.0
    var launchEffect: LaunchEffect = .pixelBurst; var particleType: ParticleType = .sparkles
    var idleAnimation: IdleAnimation = .sway; var idleAmplitude: CGFloat = 3; var idleDuration = 2.0; var flyDuration = 5.5; var wobbleAmplitude: CGFloat = 5
    var labelWaiting = "waiting..."; var labelLaunched = "wheee!"; var labelCompleted = "done ✓"; var labelNextLaunch = "Next up:"; var labelParked = "on deck"; var labelAirborne = "in the air!"
    var backgroundEffect: BackgroundEffect = .paperTexture
}
