import SwiftUI

struct PixelTheme: AppTheme {
    var id = "pixel"; var displayName = "8-Bit"; var icon = "👾"; var category: ThemeCategory = .general
    var backgroundPrimary = Color(hex: "#1A1C2C"); var backgroundSecondary = Color(hex: "#29366F")
    var backgroundDock = Color(hex: "#1A1C2C").opacity(0.98)
    var textPrimary = Color(hex: "#F4F4F4"); var textSecondary = Color(hex: "#94B0C2"); var textMuted = Color(hex: "#566C86")
    var accent = Color(hex: "#38B764"); var accentSecondary = Color(hex: "#73EFF7")
    var statusWaiting = Color(hex: "#FFCD75"); var statusActive = Color(hex: "#FC9003"); var statusDone = Color(hex: "#38B764")
    var jetColors: [Color] = [Color(hex: "#FC9003"),Color(hex: "#FF4466"),Color(hex: "#38B764"),Color(hex: "#73EFF7"),Color(hex: "#FFCD75"),Color(hex: "#B13E53"),Color(hex: "#29366F"),Color(hex: "#566C86")]
    var bannerGradientStart = Color(hex: "#38B764"); var bannerGradientEnd = Color(hex: "#73EFF7")
    var fontHeader = "PressStart2P-Regular"; var fontBody = "PressStart2P-Regular"; var fontMono = "PressStart2P-Regular"; var fontBanner = "PressStart2P-Regular"
    var jetShape: JetShapeType = .pixelPlane; var jetSize = CGSize(width: 88, height: 44)
    var runwayStyle: RunwayStyle = .pixel; var runwayLabel = "READY PLAYER 1"; var runwayMarkingColor = Color.white
    var radarStyle: RadarStyle = .sketchCircle; var radarSweepColor = Color(hex: "#38B764"); var radarBlipColor = Color(hex: "#FFCD75"); var radarBackgroundColor = Color(hex: "#1A1C2C")
    var bannerStyle: BannerStyle = .battleTextBox; var bannerFont = "PressStart2P-Regular"; var bannerTextColor = Color(hex: "#1A1C2C"); var bannerRotation = 0.0
    var launchEffect: LaunchEffect = .pixelBurst; var particleType: ParticleType = .pixels
    var idleAnimation: IdleAnimation = .bob; var idleAmplitude: CGFloat = 4; var idleDuration = 0.5; var flyDuration = 5.0; var wobbleAmplitude: CGFloat = 4
    var labelWaiting = "READY"; var labelLaunched = "GO GO GO!"; var labelCompleted = "K.O.!"; var labelNextLaunch = "NEXT STAGE:"; var labelParked = "READY"; var labelAirborne = "GO!"
    var backgroundEffect: BackgroundEffect = .pixelGrid
}
