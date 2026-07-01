import React, { useEffect, useRef } from 'react';
import { useTheme } from '../hooks/useTheme.jsx';

export default function Radar({ meetings = [], size = 120 }) {
  const { theme } = useTheme();
  const canvasRef = useRef(null);
  const angleRef = useRef(0);
  const rafRef = useRef(null);

  useEffect(() => {
    const canvas = canvasRef.current;
    if (!canvas) return;
    const ctx = canvas.getContext('2d');
    const cx = size / 2, cy = size / 2, r = size / 2 - 4;

    const standby = meetings.filter(m => m.status === 'Standby');

    const draw = () => {
      ctx.clearRect(0, 0, size, size);

      if (theme.radarStyle === 'military') {
        drawMilitaryRadar(ctx, cx, cy, r, angleRef.current, standby, theme);
      } else if (theme.radarStyle === 'sketchCircle') {
        drawSketchRadar(ctx, cx, cy, r, angleRef.current, standby, theme);
      } else {
        drawMilitaryRadar(ctx, cx, cy, r, angleRef.current, standby, theme);
      }

      angleRef.current = (angleRef.current + 1.5) % 360;
      rafRef.current = requestAnimationFrame(draw);
    };

    rafRef.current = requestAnimationFrame(draw);
    return () => cancelAnimationFrame(rafRef.current);
  }, [meetings, theme, size]);

  return (
    <canvas
      ref={canvasRef}
      width={size}
      height={size}
      style={{ borderRadius: '50%' }}
    />
  );
}

function drawMilitaryRadar(ctx, cx, cy, r, angleDeg, meetings, theme) {
  // Background
  ctx.fillStyle = theme.radarBackgroundColor;
  ctx.beginPath();
  ctx.arc(cx, cy, r, 0, Math.PI * 2);
  ctx.fill();

  // Grid rings
  ctx.strokeStyle = theme.radarSweepColor;
  ctx.lineWidth = 0.5;
  ctx.globalAlpha = 0.3;
  for (let i = 1; i <= 3; i++) {
    ctx.beginPath();
    ctx.arc(cx, cy, (r / 3) * i, 0, Math.PI * 2);
    ctx.stroke();
  }

  // Crosshairs
  ctx.beginPath();
  ctx.moveTo(cx - r, cy); ctx.lineTo(cx + r, cy);
  ctx.moveTo(cx, cy - r); ctx.lineTo(cx, cy + r);
  ctx.stroke();
  ctx.globalAlpha = 1;

  // Sweep
  const sweepRad = (angleDeg * Math.PI) / 180;
  const grad = ctx.createConicalGradient ? null : null;
  ctx.beginPath();
  ctx.moveTo(cx, cy);
  ctx.arc(cx, cy, r, sweepRad - 0.8, sweepRad, false);
  ctx.closePath();
  ctx.fillStyle = theme.radarSweepColor;
  ctx.globalAlpha = 0.4;
  ctx.fill();
  ctx.globalAlpha = 1;

  // Sweep line
  ctx.beginPath();
  ctx.moveTo(cx, cy);
  ctx.lineTo(cx + Math.cos(sweepRad) * r, cy + Math.sin(sweepRad) * r);
  ctx.strokeStyle = theme.radarSweepColor;
  ctx.lineWidth = 1.5;
  ctx.globalAlpha = 0.9;
  ctx.stroke();
  ctx.globalAlpha = 1;

  // Blips for meetings
  meetings.forEach((m, i) => {
    const blipAngle = (i / Math.max(meetings.length, 1)) * Math.PI * 2;
    const blipR = r * (0.3 + (i % 3) * 0.22);
    const bx = cx + Math.cos(blipAngle) * blipR;
    const by = cy + Math.sin(blipAngle) * blipR;
    ctx.beginPath();
    ctx.arc(bx, by, 3, 0, Math.PI * 2);
    ctx.fillStyle = theme.radarBlipColor;
    ctx.fill();
  });

  // Border
  ctx.beginPath();
  ctx.arc(cx, cy, r, 0, Math.PI * 2);
  ctx.strokeStyle = theme.radarSweepColor;
  ctx.lineWidth = 1;
  ctx.globalAlpha = 0.6;
  ctx.stroke();
  ctx.globalAlpha = 1;
}

function drawSketchRadar(ctx, cx, cy, r, angleDeg, meetings, theme) {
  // Cream background
  ctx.fillStyle = theme.radarBackgroundColor;
  ctx.beginPath();
  ctx.arc(cx, cy, r, 0, Math.PI * 2);
  ctx.fill();

  // Sketchy rings (slightly wobbly)
  ctx.strokeStyle = theme.radarSweepColor;
  ctx.lineWidth = 1.5;
  ctx.globalAlpha = 0.4;
  for (let i = 1; i <= 3; i++) {
    ctx.beginPath();
    for (let a = 0; a <= Math.PI * 2; a += 0.1) {
      const wobble = 1 + Math.sin(a * 7) * 0.015;
      const rx = cx + Math.cos(a) * (r / 3) * i * wobble;
      const ry = cy + Math.sin(a) * (r / 3) * i * wobble;
      i === 1 && a === 0 ? ctx.moveTo(rx, ry) : ctx.lineTo(rx, ry);
    }
    ctx.stroke();
  }
  ctx.globalAlpha = 1;

  // Sweep
  const sweepRad = (angleDeg * Math.PI) / 180;
  ctx.beginPath();
  ctx.moveTo(cx, cy);
  ctx.arc(cx, cy, r, sweepRad - 0.6, sweepRad);
  ctx.closePath();
  ctx.fillStyle = theme.radarSweepColor;
  ctx.globalAlpha = 0.2;
  ctx.fill();
  ctx.globalAlpha = 1;

  // Sweep arm
  ctx.beginPath();
  ctx.moveTo(cx, cy);
  ctx.lineTo(cx + Math.cos(sweepRad) * r, cy + Math.sin(sweepRad) * r);
  ctx.strokeStyle = theme.radarSweepColor;
  ctx.lineWidth = 2;
  ctx.stroke();

  // Blips
  meetings.forEach((m, i) => {
    const ba = (i / Math.max(meetings.length, 1)) * Math.PI * 2;
    const br = r * (0.3 + (i % 3) * 0.22);
    ctx.beginPath();
    ctx.arc(cx + Math.cos(ba) * br, cy + Math.sin(ba) * br, 4, 0, Math.PI * 2);
    ctx.fillStyle = theme.radarBlipColor;
    ctx.fill();
  });

  // Outer border
  ctx.beginPath();
  ctx.arc(cx, cy, r, 0, Math.PI * 2);
  ctx.strokeStyle = theme.radarSweepColor;
  ctx.lineWidth = 2;
  ctx.globalAlpha = 0.7;
  ctx.stroke();
  ctx.globalAlpha = 1;
}
