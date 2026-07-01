import SwiftUI

struct ArcadeTheme: AppTheme {
    var id = "arcade"; var displayName = "Arcade"; var icon = "🕹️"; var category: ThemeCategory = .general
    var backgroundPrimary = Color(hex: "#0a0e27"); var backgroundSecondary = Color(hex: "#1a1a3e")
    var backgroundDock = Color.black.opacity(0.9)
    var textPrimary = Color(hex: "#00FF41"); var textSecondary = Color(hex: "#00CC33"); var textMuted = Color(hex: "#00FF41").opacity(0.4)
    var accent = Color(hex: "#00FFFF"); var accentSecondary = Color(hex: "#00FF41")
    var statusWaiting = Color(hex: "#E9C46A"); var statusActive = Color(hex: "#FF6B35"); var statusDone = Color(hex: "#2A9D8F")
    var jetColors: [Color] = [Color(hex: "#FF6B35"),Color(hex: "#E63946"),Color(hex: "#457B9D"),Color(hex: "#2A9D8F"),Color(hex: "#E9C46A"),Color(hex: "#F4A261"),Color(hex: "#264653"),Color(hex: "#6A0572")]
    var bannerGradientStart = Color(hex: "#00FF41"); var bannerGradientEnd = Color(hex: "#00FFFF")
    var fontHeader = "Orbitron-Bold"; var fontBody = "CourierNewPSMT"; var fontMono = "CourierNewPSMT"; var fontBanner = "Impact"
    var jetShape: JetShapeType = .fighterJet; var jetSize = CGSize(width: 90, height: 45)
    var runwayStyle: RunwayStyle = .military; var runwayLabel = "RWY 01 • GATE A"; var runwayMarkingColor = Color(hex: "#FFDD00")
    var radarStyle: RadarStyle = .military; var radarSweepColor = Color(hex: "#00FF41"); var radarBlipColor = Color(hex: "#00FF41"); var radarBackgroundColor = Color(hex: "#001a00")
    var bannerStyle: BannerStyle = .militaryFlag; var bannerFont = "Impact"; var bannerTextColor = Color.white; var bannerRotation = -2.0
    var launchEffect: LaunchEffect = .explosion; var particleType: ParticleType = .smoke
    var idleAnimation: IdleAnimation = .bob; var idleAmplitude: CGFloat = 6; var idleDuration = 2.0; var flyDuration = 12.0; var wobbleAmplitude: CGFloat = 8
    var labelWaiting = "STANDBY"; var labelLaunched = "AIRBORNE"; var labelCompleted = "DEPARTED ✓"; var labelNextLaunch = "NEXT LAUNCH:"; var labelParked = "PARKED"; var labelAirborne = "AIRBORNE"
    var backgroundEffect: BackgroundEffect = .scanlines
}
