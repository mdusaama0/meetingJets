import React, { useEffect, useRef } from 'react';

const PARTICLE_CONFIGS = {
  smoke: { chars: ['●','○','◌'], colors: ['rgba(180,180,180,0.6)','rgba(200,200,200,0.4)'], size: [6,12] },
  stars: { chars: ['★','✦','✧','⋆'], colors: ['#FFD700','#FFA500','#FFEC8B'], size: [8,14] },
  sparkles: { chars: ['✦','✧','⋆','✶'], colors: ['#00FFFF','#00FF41','#FFFFFF'], size: [6,10] },
  hearts: { chars: ['♥','❤','💕'], colors: ['#FF69B4','#FF1493','#FFB6C1'], size: [8,14] },
  petals: { chars: ['🌸','🌺','✿'], colors: ['#FFB7C5','#FF69B4','#FFC0CB'], size: [10,16] },
  pixels: { chars: ['■','▪','▫','□'], colors: ['#00FF41','#00FFFF','#FF6B35'], size: [4,8] },
  goldDust: { chars: ['✦','·','•','⋅'], colors: ['#FFD700','#FFA500','#DAA520'], size: [4,10] },
};

export default function Particles({ type = 'smoke', x = 0, y = 0, active = false }) {
  const containerRef = useRef(null);
  const animRef = useRef(null);
  const particlesRef = useRef([]);

  const cfg = PARTICLE_CONFIGS[type] ?? PARTICLE_CONFIGS.smoke;

  useEffect(() => {
    if (!active) return;
    const container = containerRef.current;
    if (!container) return;

    const spawnInterval = setInterval(() => {
      const p = document.createElement('div');
      const char = cfg.chars[Math.floor(Math.random() * cfg.chars.length)];
      const color = cfg.colors[Math.floor(Math.random() * cfg.colors.length)];
      const size = cfg.size[0] + Math.random() * (cfg.size[1] - cfg.size[0]);
      const vx = (Math.random() - 0.5) * 1.5 - 2;
      const vy = (Math.random() - 1.2) * 2;

      p.textContent = char;
      p.style.cssText = `
        position: absolute;
        left: ${x}px;
        top: ${y}px;
        font-size: ${size}px;
        color: ${color};
        pointer-events: none;
        user-select: none;
        transition: none;
      `;

      let life = 1.0;
      let px = x, py = y;
      container.appendChild(p);

      const tick = () => {
        life -= 0.04;
        px += vx;
        py += vy;
        p.style.left = px + 'px';
        p.style.top = py + 'px';
        p.style.opacity = life;
        p.style.transform = `scale(${life})`;
        if (life > 0) {
          requestAnimationFrame(tick);
        } else {
          p.remove();
        }
      };
      requestAnimationFrame(tick);
    }, 80);

    return () => clearInterval(spawnInterval);
  }, [active, x, y, type]);

  return (
    <div
      ref={containerRef}
      style={{ position: 'absolute', inset: 0, pointerEvents: 'none', overflow: 'hidden', zIndex: 10 }}
    />
  );
}
