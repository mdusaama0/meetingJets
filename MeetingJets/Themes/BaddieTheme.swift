import SwiftUI

struct BaddieTheme: AppTheme {
    var id = "baddie"; var displayName = "Baddie"; var icon = "💅"; var category: ThemeCategory = .girly
    var backgroundPrimary = Color(hex: "#0A0A0A"); var backgroundSecondary = Color(hex: "#1A1A1A")
    var backgroundDock = Color(hex: "#0A0A0A").opacity(0.97)
    var textPrimary = Color(hex: "#FF1493"); var textSecondary = Color(hex: "#FFD700"); var textMuted = Color(hex: "#808080")
    var accent = Color(hex: "#FF1493"); var accentSecondary = Color(hex: "#FFD700")
    var statusWaiting = Color(hex: "#FFD700"); var statusActive = Color(hex: "#FF1493"); var statusDone = Color(hex: "#808080")
    var jetColors: [Color] = [Color(hex: "#FF1493"),Color(hex: "#FF69B4"),Color(hex: "#C71585"),Color(hex: "#FFD700"),Color(hex: "#FF4500"),Color(hex: "#8B008B"),Color(hex: "#FF1744"),Color(hex: "#F50057")]
    var bannerGradientStart = Color(hex: "#FF1493"); var bannerGradientEnd = Color(hex: "#FFD700")
    var fontHeader = "Impact"; var fontBody = "Helvetica Neue"; var fontMono = "Helvetica Neue Medium"; var fontBanner = "Impact"
    var jetShape: JetShapeType = .fighterJet; var jetSize = CGSize(width: 95, height: 46)
    var runwayStyle: RunwayStyle = .blackCarpet; var runwayLabel = "VIP STRIP • NO REGULARS"; var runwayMarkingColor = Color(hex: "#FFD700")
    var radarStyle: RadarStyle = .neonRing; var radarSweepColor = Color(hex: "#FF1493"); var radarBlipColor = Color(hex: "#FFD700"); var radarBackgroundColor = Color(hex: "#0A0A0A")
    var bannerStyle: BannerStyle = .neonSign; var bannerFont = "Impact"; var bannerTextColor = Color(hex: "#FF1493"); var bannerRotation = 0.0
    var launchEffect: LaunchEffect = .glitterBurst; var particleType: ParticleType = .goldDust
    var idleAnimation: IdleAnimation = .hover; var idleAmplitude: CGFloat = 2; var idleDuration = 3.0; var flyDuration = 5.0; var wobbleAmplitude: CGFloat = 4
    var labelWaiting = "in the lobby 💋"; var labelLaunched = "SHE'S OUT 💅"; var labelCompleted = "SLAY ✓"; var labelNextLaunch = "Next queen:"; var labelParked = "waiting 💋"; var labelAirborne = "SHE'S OUT 💅"
    var backgroundEffect: BackgroundEffect = .stars
}
