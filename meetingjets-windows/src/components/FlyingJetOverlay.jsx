import React, { useEffect, useRef, useState } from 'react';
import { listen } from '@tauri-apps/api/event';
import { invoke } from '@tauri-apps/api/core';
import { useTheme } from '../hooks/useTheme.js';
import JetShape from './JetShape.jsx';
import Particles from './Particles.jsx';

const FORMATION_OFFSETS = [0, -50, 50, -100, 100];

export default function FlyingJetOverlay() {
  const { theme } = useTheme();
  const [flights, setFlights] = useState([]);    // { id, color, yOffset, particlesActive }
  const [visible, setVisible] = useState(false);
  const animRef = useRef(null);
  const startTimeRef = useRef(null);
  const posRef = useRef(-200);

  useEffect(() => {
    const unlistenFly = listen('jet-fly', (event) => {
      const { meeting_ids, count } = event.payload;
      const newFlights = (meeting_ids ?? []).map((id, i) => ({
        id,
        yOffset: FORMATION_OFFSETS[i] ?? 0,
        particlesActive: i === 0, // only lead jet gets particles
      }));
      startFlight(newFlights);
    });

    return () => { unlistenFly.then(fn => fn()); };
  }, [theme]);

  const startFlight = (newFlights) => {
    setFlights(newFlights);
    setVisible(true);
    posRef.current = -200;
    startTimeRef.current = performance.now();

    const flyDuration = theme.flyDuration; // ms
    const screenW = window.screen.width + 300;

    const animate = (now) => {
      const elapsed = now - startTimeRef.current;
      const progress = Math.min(elapsed / flyDuration, 1);
      const x = -200 + (screenW + 400) * progress;
      const wobble = Math.sin(elapsed * 0.003) * theme.wobbleAmplitude;

      posRef.current = x;
      const el = document.getElementById('mj-jet-row');
      if (el) {
        el.style.transform = `translateX(${x}px) translateY(${wobble}px)`;
      }

      if (progress < 1) {
        animRef.current = requestAnimationFrame(animate);
      } else {
        // Flight complete
        setVisible(false);
        setFlights([]);
        invoke('cmd_mark_departed', { meetingId: newFlights[0]?.id }).catch(() => {});
      }
    };

    animRef.current = requestAnimationFrame(animate);
  };

  useEffect(() => () => cancelAnimationFrame(animRef.current), []);

  if (!visible || flights.length === 0) return null;

  const screenH = window.screen.height;
  const centerY = screenH / 2;

  return (
    <div style={{
      position: 'fixed', inset: 0,
      pointerEvents: 'none',
      zIndex: 9999,
      overflow: 'hidden',
    }}>
      {/* Formation row */}
      <div
        id="mj-jet-row"
        style={{
          position: 'absolute',
          left: 0,
          top: 0,
          transform: 'translateX(-200px)',
          display: 'flex',
          flexDirection: 'column',
          alignItems: 'center',
          gap: 0,
        }}
      >
        {flights.map((f, i) => (
          <div
            key={f.id}
            style={{
              position: 'absolute',
              top: centerY + f.yOffset,
              left: 0,
            }}
          >
            <JetShape
              shape={theme.jetShape}
              color={f.particlesActive ? f.color ?? theme.jetColors[0] : (f.color ?? theme.jetColors[i % theme.jetColors.length])}
              width={theme.jetWidth * 1.3}
              height={theme.jetHeight * 1.3}
            />
            {/* Banner for lead jet */}
            {i === 0 && (
              <div style={{
                position: 'absolute',
                top: '50%',
                left: -160,
                transform: 'translateY(-50%)',
                background: `linear-gradient(135deg, ${theme.bannerGradientStart}, ${theme.bannerGradientEnd})`,
                color: theme.bannerTextColor,
                fontFamily: theme.fontBanner,
                fontSize: 13,
                fontWeight: 'bold',
                padding: '4px 10px',
                borderRadius: 4,
                maxWidth: 150,
                whiteSpace: 'nowrap',
                overflow: 'hidden',
                textOverflow: 'ellipsis',
                transform: `translateY(-50%) rotate(${theme.bannerRotation}deg)`,
                boxShadow: '0 2px 8px rgba(0,0,0,0.3)',
              }}>
                ✈ {flights[0]?.title ?? ''}
              </div>
            )}
          </div>
        ))}
      </div>

      {/* Particles for lead jet */}
      {flights.length > 0 && (
        <Particles
          type={theme.particleType}
          x={posRef.current}
          y={centerY}
          active={visible}
        />
      )}

      {/* Launch effect burst (explosion or perfume puff) */}
      <LaunchEffect type={theme.launchEffect} theme={theme} centerY={centerY} />
    </div>
  );
}

function LaunchEffect({ type, theme, centerY }) {
  const [show, setShow] = useState(true);
  useEffect(() => {
    const t = setTimeout(() => setShow(false), 1200);
    return () => clearTimeout(t);
  }, []);

  if (!show) return null;

  if (type === 'explosion') {
    return (
      <div style={{
        position: 'absolute', left: 0, top: centerY - 60,
        fontSize: 80,
        animation: 'explode 0.8s ease-out forwards',
        pointerEvents: 'none',
      }}>
        <style>{`@keyframes explode { 0%{opacity:1;transform:scale(0.2)} 60%{opacity:1;transform:scale(1.4)} 100%{opacity:0;transform:scale(1.8)} }`}</style>
        💥
      </div>
    );
  }
  if (type === 'perfumePuff') {
    return (
      <div style={{
        position: 'absolute', left: 0, top: centerY - 60,
        fontSize: 60,
        animation: 'puff 1.0s ease-out forwards',
        pointerEvents: 'none',
      }}>
        <style>{`@keyframes puff { 0%{opacity:1;transform:scale(0.3)} 100%{opacity:0;transform:scale(2.5)} }`}</style>
        🌸
      </div>
    );
  }
  return null;
}
