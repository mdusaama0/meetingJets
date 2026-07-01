import SwiftUI

struct SynthwaveTheme: AppTheme {
    var id = "synthwave"; var displayName = "Synthwave"; var icon = "🚀"; var category: ThemeCategory = .general
    var backgroundPrimary = Color(hex: "#0D0221"); var backgroundSecondary = Color(hex: "#1A0533")
    var backgroundDock = Color(hex: "#0D0221").opacity(0.97)
    var textPrimary = Color(hex: "#FF2975"); var textSecondary = Color(hex: "#00F0FF"); var textMuted = Color(hex: "#E8D5FF").opacity(0.45)
    var accent = Color(hex: "#FF2975"); var accentSecondary = Color(hex: "#00F0FF")
    var statusWaiting = Color(hex: "#E8D5FF"); var statusActive = Color(hex: "#FF2975"); var statusDone = Color(hex: "#00F0FF")
    var jetColors: [Color] = [Color(hex: "#FF2975"),Color(hex: "#00F0FF"),Color(hex: "#BD10E0"),Color(hex: "#FF6EC7"),Color(hex: "#8A2BE2"),Color(hex: "#00FFCC"),Color(hex: "#FF4DA6"),Color(hex: "#7B2FFF")]
    var bannerGradientStart = Color(hex: "#FF2975"); var bannerGradientEnd = Color(hex: "#00F0FF")
    var fontHeader = "Audiowide-Regular"; var fontBody = "ShareTechMono-Regular"; var fontMono = "ShareTechMono-Regular"; var fontBanner = "Impact"
    var jetShape: JetShapeType = .fighterJet; var jetSize = CGSize(width: 95, height: 48)
    var runwayStyle: RunwayStyle = .neon; var runwayLabel = "NEON STRIP • SECTOR 7"; var runwayMarkingColor = Color(hex: "#FF2975")
    var radarStyle: RadarStyle = .neonRing; var radarSweepColor = Color(hex: "#00F0FF"); var radarBlipColor = Color(hex: "#FF2975"); var radarBackgroundColor = Color(hex: "#0D0221")
    var bannerStyle: BannerStyle = .neonSign; var bannerFont = "Impact"; var bannerTextColor = Color(hex: "#FF2975"); var bannerRotation = 0.0
    var launchEffect: LaunchEffect = .neonFlash; var particleType: ParticleType = .stars
    var idleAnimation: IdleAnimation = .hover; var idleAmplitude: CGFloat = 4; var idleDuration = 2.5; var flyDuration = 5.0; var wobbleAmplitude: CGFloat = 6
    var labelWaiting = "STANDBY"; var labelLaunched = "LAUNCHED 🚀"; var labelCompleted = "COMPLETED"; var labelNextLaunch = "NEXT LAUNCH:"; var labelParked = "STANDBY"; var labelAirborne = "LAUNCHED"
    var backgroundEffect: BackgroundEffect = .neonGrid
}
