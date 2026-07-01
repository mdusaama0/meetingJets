import React from 'react';
import { useTheme } from '../hooks/useTheme.jsx';
import { formatCountdown } from '../utils/linkExtraction.js';

export default function StatusBoard({ snapshot }) {
  const { theme } = useTheme();
  const isSticker = theme.id === 'sticker';

  const counters = [
    { label: theme.labelParked,   value: snapshot.parked_count,    color: theme.statusWaiting },
    { label: theme.labelAirborne, value: snapshot.airborne_count,  color: theme.statusActive },
    { label: isSticker ? 'DONE' : 'DEPARTED', value: snapshot.completed_count, color: theme.statusDone },
    { label: theme.conflictLabel, value: snapshot.conflict_count,  color: theme.warningColor },
  ];

  return (
    <div>
      {/* Countdown */}
      {snapshot.next_launch_countdown > 0 && (
        <div style={{
          fontFamily: theme.fontMono,
          fontSize: isSticker ? 11 : 10,
          color: theme.accent,
          letterSpacing: isSticker ? 1 : 2,
          marginBottom: 8,
          textAlign: 'center',
        }}>
          {theme.labelNextLaunch} {formatCountdown(snapshot.next_launch_countdown)}
        </div>
      )}

      {/* Counters */}
      <div style={{ display: 'flex', gap: 8, justifyContent: 'center', flexWrap: 'wrap' }}>
        {counters.map(c => (
          <div
            key={c.label}
            style={{
              background: isSticker ? 'rgba(0,0,0,0.05)' : 'rgba(0,0,0,0.3)',
              border: `1px solid ${c.color}40`,
              borderRadius: isSticker ? 8 : 4,
              padding: '4px 8px',
              minWidth: 60,
              textAlign: 'center',
            }}
          >
            <div style={{
              fontFamily: theme.fontMono,
              fontSize: isSticker ? 18 : 16,
              color: c.color,
              fontWeight: 'bold',
              lineHeight: 1,
            }}>
              {c.value}
            </div>
            <div style={{
              fontFamily: theme.fontMono,
              fontSize: 7,
              color: theme.textMuted,
              letterSpacing: 1,
              marginTop: 2,
            }}>
              {c.label}
            </div>
          </div>
        ))}
      </div>
    </div>
  );
}
