export const arcadeTheme = {
  id: 'arcade',
  displayName: 'Arcade',
  icon: '🕹️',

  // Colors — exact values from ArcadeTheme.swift
  backgroundPrimary:   '#0a0e27',
  backgroundSecondary: '#1a1a3e',
  backgroundDock:      'rgba(0,0,0,0.9)',
  textPrimary:         '#00FF41',
  textSecondary:       '#00CC33',
  textMuted:           'rgba(0,255,65,0.4)',
  accent:              '#00FFFF',
  accentSecondary:     '#00FF41',
  statusWaiting:       '#E9C46A',
  statusActive:        '#FF6B35',
  statusDone:          '#2A9D8F',
  warningColor:        '#FF6B35',

  jetColors: ['#FF6B35','#E63946','#457B9D','#2A9D8F','#E9C46A','#F4A261','#264653','#6A0572'],

  bannerGradientStart: '#00FF41',
  bannerGradientEnd:   '#00FFFF',

  // Fonts
  fontHeader: "'Orbitron', monospace",
  fontBody:   "'Courier New', monospace",
  fontMono:   "'Courier New', monospace",
  fontBanner: "Impact, 'Arial Narrow', sans-serif",

  // Jet
  jetShape: 'fighterJet',
  jetWidth: 90,
  jetHeight: 45,

  // Runway
  runwayStyle: 'military',
  runwayLabel: 'RWY 01 • GATE A',
  runwayMarkingColor: '#FFDD00',

  // Radar
  radarStyle: 'military',
  radarSweepColor:      '#00FF41',
  radarBlipColor:       '#00FF41',
  radarBackgroundColor: '#001a00',

  // Banner
  bannerStyle:     'militaryFlag',
  bannerFont:      "Impact, sans-serif",
  bannerTextColor: '#FFFFFF',
  bannerRotation:  -2,

  // Effects
  launchEffect:   'explosion',
  particleType:   'smoke',
  idleAnimation:  'bob',
  idleAmplitude:  6,
  idleDuration:   2000,   // ms
  flyDuration:    12000,  // ms
  wobbleAmplitude: 8,
  backgroundEffect: 'scanlines',

  // Labels — exact strings from ArcadeTheme.swift
  labelWaiting:    'STANDBY',
  labelLaunched:   'AIRBORNE',
  labelCompleted:  'DEPARTED ✓',
  labelNextLaunch: 'NEXT LAUNCH:',
  labelParked:     'PARKED',
  labelAirborne:   'AIRBORNE',
  conflictLabel:   'CONFLICTS',

  popoverStyle: 'standard',
};
