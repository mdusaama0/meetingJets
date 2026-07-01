export const stickerTheme = {
  id: 'sticker',
  displayName: 'Sticker',
  icon: '🗒️',

  // Colors — exact values from StickerTheme.swift
  backgroundPrimary:   '#F2ECD8',
  backgroundSecondary: '#EDE4C8',
  backgroundDock:      '#F2ECD8',
  textPrimary:         '#1A1A1A',
  textSecondary:       '#333333',
  textMuted:           '#888888',
  accent:              '#E8674A',
  accentSecondary:     '#FAD836',
  statusWaiting:       '#888888',
  statusActive:        '#E8674A',
  statusDone:          '#666666',
  warningColor:        '#E8674A',

  jetColors: ['#E8674A','#E05880','#457B9D','#2A9D8F','#E9C46A','#F4A261'],

  bannerGradientStart: '#E8674A',
  bannerGradientEnd:   '#FAD836',

  // Fonts — Patrick Hand is the closest Google Font to Marker Felt
  fontHeader: "'Patrick Hand SC', cursive",
  fontBody:   "'Patrick Hand', cursive",
  fontMono:   "'Patrick Hand', cursive",
  fontBanner: "'Patrick Hand SC', cursive",

  // Jet
  jetShape: 'paperAirplane',
  jetWidth: 90,
  jetHeight: 45,

  // Runway
  runwayStyle: 'notebook',
  runwayLabel: 'RUNWAY',
  runwayMarkingColor: '#E8674A',

  // Radar
  radarStyle: 'sketchCircle',
  radarSweepColor:      '#E8674A',
  radarBlipColor:       '#E8674A',
  radarBackgroundColor: '#EDE4C8',

  // Banner
  bannerStyle:     'stickyNote',
  bannerFont:      "'Patrick Hand SC', cursive",
  bannerTextColor: '#1A1A1A',
  bannerRotation:  -2,

  // Effects
  launchEffect:    'perfumePuff',
  particleType:    'stars',
  idleAnimation:   'bob',
  idleAmplitude:   5,
  idleDuration:    2000,
  flyDuration:     12000,
  wobbleAmplitude: 6,
  backgroundEffect: 'paperTexture',

  // Labels — exact strings from StickerTheme.swift
  labelWaiting:    'STANDBY',
  labelLaunched:   'LAUNCHED',
  labelCompleted:  'DONE ✓',
  labelNextLaunch: 'NEXT UP:',
  labelParked:     'STANDBY',
  labelAirborne:   'AIRBORNE',
  conflictLabel:   'CONFLICTS',

  popoverStyle: 'sticker',
};
