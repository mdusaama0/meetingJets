import React from 'react';

// Fighter jet SVG — translated from JetShape.swift fighterJet path
function FighterJet({ color, width, height }) {
  const w = width, h = height;
  const cx = w / 2, cy = h / 2;
  return (
    <svg width={w} height={h} viewBox={`0 0 ${w} ${h}`} fill="none" xmlns="http://www.w3.org/2000/svg">
      {/* Fuselage */}
      <path d={`M ${w*0.05} ${cy} L ${w*0.72} ${cy-h*0.08} L ${w*0.95} ${cy} L ${w*0.72} ${cy+h*0.08} Z`}
            fill={color} />
      {/* Nose cone */}
      <path d={`M ${w*0.72} ${cy-h*0.06} L ${w*0.98} ${cy} L ${w*0.72} ${cy+h*0.06} Z`}
            fill={color} opacity="0.9" />
      {/* Main wing */}
      <path d={`M ${w*0.35} ${cy} L ${w*0.58} ${cy-h*0.44} L ${w*0.65} ${cy-h*0.1} L ${w*0.65} ${cy+h*0.1} L ${w*0.58} ${cy+h*0.44} Z`}
            fill={color} opacity="0.85" />
      {/* Tail fin */}
      <path d={`M ${w*0.1} ${cy} L ${w*0.22} ${cy-h*0.32} L ${w*0.30} ${cy-h*0.08} L ${w*0.30} ${cy+h*0.08} L ${w*0.22} ${cy+h*0.32} Z`}
            fill={color} opacity="0.75" />
      {/* Cockpit */}
      <ellipse cx={w*0.68} cy={cy} rx={w*0.06} ry={h*0.09} fill="rgba(150,240,255,0.6)" />
      {/* Engine glow */}
      <ellipse cx={w*0.07} cy={cy} rx={w*0.04} ry={h*0.06} fill="#FF6030" opacity="0.7" />
    </svg>
  );
}

// Paper airplane SVG — translated from JetShape.swift paperAirplane path
function PaperAirplane({ color, width, height }) {
  const w = width, h = height;
  const cy = h / 2;
  return (
    <svg width={w} height={h} viewBox={`0 0 ${w} ${h}`} fill="none" xmlns="http://www.w3.org/2000/svg">
      {/* Main body — top face */}
      <path d={`M ${w*0.05} ${cy+h*0.15} L ${w*0.9} ${cy} L ${w*0.5} ${cy-h*0.3} Z`}
            fill={color} />
      {/* Bottom face */}
      <path d={`M ${w*0.05} ${cy+h*0.15} L ${w*0.9} ${cy} L ${w*0.5} ${cy+h*0.18} Z`}
            fill={color} opacity="0.6" />
      {/* Fold crease */}
      <line x1={w*0.05} y1={cy+h*0.15} x2={w*0.9} y2={cy}
            stroke="rgba(255,255,255,0.4)" strokeWidth="0.8" />
    </svg>
  );
}

const SHAPES = {
  fighterJet:    FighterJet,
  paperAirplane: PaperAirplane,
};

export default function JetShape({ shape = 'fighterJet', color = '#FF6B35', width = 90, height = 45, flipped = false, style = {} }) {
  const Component = SHAPES[shape] ?? FighterJet;
  return (
    <div style={{
      display: 'inline-flex',
      transform: flipped ? 'scaleX(-1)' : undefined,
      ...style,
    }}>
      <Component color={color} width={width} height={height} />
    </div>
  );
}
