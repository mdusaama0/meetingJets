import SwiftUI

enum PopoverStyle: Equatable { case standard, sticker }
enum ThemeCategory: String, CaseIterable { case general, girly, wildcard }
enum JetShapeType: String { case fighterJet, paperAirplane, crane, bow, cat, pokeball, cupcake, broomstick, pixelPlane, pencilDoodle }
enum RunwayStyle: String { case military, frosted, neon, pixel, notebook, velvet, bridge, blackCarpet, bookshelf, rainbow, cozyShelf, pokemonCenter }
enum RadarStyle: String { case military, vanityMirror, crystalBall, cookie, pokedex, yarnBall, ensoCircle, minimal, neonRing, sketchCircle }
enum BannerStyle: String { case militaryFlag, envelope, speechBubble, scroll, stickyNote, neonSign, fish, battleTextBox, ribbon, frostedPill }
enum LaunchEffect: String { case explosion, perfumePuff, cottonCandy, magicBurst, catScramble, glitterBurst, pixelBurst, neonFlash, petalScatter, pokeballOpen }
enum ParticleType: String { case smoke, hearts, sparkles, petals, fur, stars, pixels, goldDust, evolutionDiamonds }
enum IdleAnimation: String { case bob, sway, wiggle, wobble, hover, breathe }
enum BackgroundEffect: String { case scanlines, stars, fallingPetals, floatingHearts, pixelGrid, paperTexture, neonGrid, constellations, cozyRoom, grassScene, none }

protocol AppTheme {
    var id: String { get }
    var displayName: String { get }
    var icon: String { get }
    var category: ThemeCategory { get }
    var backgroundPrimary: Color { get }
    var backgroundSecondary: Color { get }
    var backgroundDock: Color { get }
    var textPrimary: Color { get }
    var textSecondary: Color { get }
    var textMuted: Color { get }
    var accent: Color { get }
    var accentSecondary: Color { get }
    var statusWaiting: Color { get }
    var statusActive: Color { get }
    var statusDone: Color { get }
    var jetColors: [Color] { get }
    var bannerGradientStart: Color { get }
    var bannerGradientEnd: Color { get }
    var fontHeader: String { get }
    var fontBody: String { get }
    var fontMono: String { get }
    var fontBanner: String { get }
    var jetShape: JetShapeType { get }
    var jetSize: CGSize { get }
    var runwayStyle: RunwayStyle { get }
    var runwayLabel: String { get }
    var runwayMarkingColor: Color { get }
    var radarStyle: RadarStyle { get }
    var radarSweepColor: Color { get }
    var radarBlipColor: Color { get }
    var radarBackgroundColor: Color { get }
    var bannerStyle: BannerStyle { get }
    var bannerFont: String { get }
    var bannerTextColor: Color { get }
    var bannerRotation: Double { get }
    var launchEffect: LaunchEffect { get }
    var particleType: ParticleType { get }
    var idleAnimation: IdleAnimation { get }
    var idleAmplitude: CGFloat { get }
    var idleDuration: Double { get }
    var flyDuration: Double { get }
    var wobbleAmplitude: CGFloat { get }
    var labelWaiting: String { get }
    var labelLaunched: String { get }
    var labelCompleted: String { get }
    var labelNextLaunch: String { get }
    var labelParked: String { get }
    var labelAirborne: String { get }
    var backgroundEffect: BackgroundEffect { get }
    var popoverStyle: PopoverStyle { get }
    var warningColor: Color { get }
    var conflictLabel: String { get }
}

extension AppTheme {
    var popoverStyle:       PopoverStyle { .standard }
    var popoverCornerRadius: CGFloat     { popoverStyle == .sticker ? 22 : 14 }
    var warningColor:       Color        { Color(hex: "#FF6B35") }
    var conflictLabel:      String       { "CONFLICTS" }
}
