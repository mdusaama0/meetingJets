import SwiftUI

struct PokemonTheme: AppTheme {
    var id = "pokemon"; var displayName = "Pokémon"; var icon = "⚡"; var category: ThemeCategory = .wildcard
    var backgroundPrimary = Color(hex: "#87CEEB"); var backgroundSecondary = Color(hex: "#B0E0E6")
    var backgroundDock = Color(hex: "#E57373").opacity(0.97)
    var textPrimary = Color(hex: "#2F4F4F"); var textSecondary = Color(hex: "#708090"); var textMuted = Color(hex: "#A0B0B0")
    var accent = Color(hex: "#FF0000"); var accentSecondary = Color(hex: "#FFDE00")
    var statusWaiting = Color(hex: "#FFDE00"); var statusActive = Color(hex: "#FF0000"); var statusDone = Color(hex: "#4CAF50")
    var jetColors: [Color] = [Color(hex: "#FF0000"),Color(hex: "#0066CC"),Color(hex: "#333333"),Color(hex: "#EEEEEE"),Color(hex: "#1B5E20"),Color(hex: "#00ACC1"),Color(hex: "#222222"),Color(hex: "#00897B")]
    var bannerGradientStart = Color.white; var bannerGradientEnd = Color(hex: "#F5F5F5")
    var fontHeader = "AvenirNext-Bold"; var fontBody = "AvenirNext-Regular"; var fontMono = "Courier New"; var fontBanner = "AvenirNext-Bold"
    var jetShape: JetShapeType = .pokeball; var jetSize = CGSize(width: 52, height: 52)
    var runwayStyle: RunwayStyle = .pokemonCenter; var runwayLabel = "POKÉMON CENTER"; var runwayMarkingColor = Color.white
    var radarStyle: RadarStyle = .sketchCircle; var radarSweepColor = Color(hex: "#4CAF50"); var radarBlipColor = Color(hex: "#FF0000"); var radarBackgroundColor = Color(hex: "#1A2F1A")
    var bannerStyle: BannerStyle = .battleTextBox; var bannerFont = "AvenirNext-Bold"; var bannerTextColor = Color(hex: "#1A1A1A"); var bannerRotation = 0.0
    var launchEffect: LaunchEffect = .pokeballOpen; var particleType: ParticleType = .evolutionDiamonds
    var idleAnimation: IdleAnimation = .wobble; var idleAmplitude: CGFloat = 10; var idleDuration = 3.0; var flyDuration = 5.5; var wobbleAmplitude: CGFloat = 3
    var labelWaiting = "in Pokéball ⚪"; var labelLaunched = "I choose you! ⚡"; var labelCompleted = "fainted 💫"; var labelNextLaunch = "Next encounter:"; var labelParked = "in ball ⚪"; var labelAirborne = "in battle ⚡"
    var backgroundEffect: BackgroundEffect = .grassScene
}
