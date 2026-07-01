import React from 'react';
import { invoke } from '@tauri-apps/api/core';
import { useTheme } from '../hooks/useTheme.jsx';
import { formatTime } from '../utils/linkExtraction.js';

const STATUS_EMOJI = {
  Standby:  '⏳',
  Launching:'🚀',
  Airborne: '✈️',
  Departed: '✅',
  Missed:   '❌',
};

export default function FlightManifest({ manifest = [] }) {
  const { theme } = useTheme();
  const isSticker = theme.id === 'sticker';

  if (!manifest.length) {
    return (
      <div style={{
        fontFamily: theme.fontMono,
        color: theme.textMuted,
        fontSize: 10,
        textAlign: 'center',
        padding: '16px 0',
        letterSpacing: 1,
      }}>
        {isSticker ? 'No flights today ✈' : 'NO FLIGHTS IN MANIFEST'}
      </div>
    );
  }

  return (
    <div style={{ display: 'flex', flexDirection: 'column', gap: 2 }}>
      {manifest.map((item, idx) => {
        if (item.type === 'GroupHeader') {
          return (
            <div key={`header-${idx}`} style={{
              fontFamily: theme.fontMono,
              fontSize: 8,
              color: theme.warningColor,
              letterSpacing: 2,
              padding: '4px 0 2px',
              display: 'flex',
              alignItems: 'center',
              gap: 4,
            }}>
              {item.warning_text}
            </div>
          );
        }

        const m = item.meeting;
        const rank = item.priority_rank;
        const isDone = m.status === 'Departed' || m.status === 'Missed';

        return (
          <div
            key={m.id}
            style={{
              display: 'flex',
              alignItems: 'center',
              gap: 6,
              padding: '5px 8px',
              borderRadius: isSticker ? 6 : 3,
              background: rank === 1
                ? `${theme.accent}18`
                : isDone
                ? 'rgba(0,0,0,0.1)'
                : isSticker ? 'rgba(0,0,0,0.04)' : 'rgba(255,255,255,0.03)',
              borderLeft: rank ? `2px solid ${theme.warningColor}` : `2px solid transparent`,
              opacity: isDone ? 0.5 : 1,
              cursor: m.meeting_link ? 'pointer' : 'default',
            }}
            onClick={() => {
              if (m.meeting_link) invoke('cmd_open_meeting_link', { meetingId: m.id }).catch(() => {});
            }}
          >
            {/* Priority rank badge */}
            {rank && (
              <div style={{
                width: 14, height: 14,
                borderRadius: '50%',
                background: theme.warningColor,
                color: '#fff',
                fontSize: 7,
                fontFamily: theme.fontMono,
                display: 'flex', alignItems: 'center', justifyContent: 'center',
                fontWeight: 'bold',
                flexShrink: 0,
              }}>
                {rank}
              </div>
            )}

            {/* Color dot */}
            <div style={{
              width: 6, height: 6, borderRadius: '50%',
              background: m.jet_color ?? theme.accent,
              flexShrink: 0,
            }} />

            {/* Title */}
            <div style={{
              flex: 1, minWidth: 0,
              fontFamily: isSticker ? theme.fontBody : theme.fontMono,
              fontSize: isSticker ? 11 : 9,
              color: theme.textPrimary,
              overflow: 'hidden',
              textOverflow: 'ellipsis',
              whiteSpace: 'nowrap',
            }}>
              {m.title}
            </div>

            {/* Time */}
            <div style={{
              fontFamily: theme.fontMono,
              fontSize: 8,
              color: theme.textMuted,
              flexShrink: 0,
            }}>
              {formatTime(m.start_time)}
            </div>

            {/* Status */}
            <div style={{ fontSize: 10, flexShrink: 0 }} title={m.status}>
              {STATUS_EMOJI[m.status] ?? ''}
            </div>
          </div>
        );
      })}
    </div>
  );
}
