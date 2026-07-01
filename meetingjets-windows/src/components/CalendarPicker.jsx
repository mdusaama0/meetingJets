import React from 'react';
import { useTheme } from '../hooks/useTheme.jsx';

export default function CalendarPicker({ calendars = [], onToggle }) {
  const { theme } = useTheme();
  const isSticker = theme.id === 'sticker';

  if (!calendars.length) {
    return (
      <div style={{ fontFamily: theme.fontMono, color: theme.textMuted, fontSize: 9, letterSpacing: 1 }}>
        {isSticker ? 'No calendars found' : 'NO CALENDARS FOUND'}
      </div>
    );
  }

  return (
    <div style={{ display: 'flex', flexDirection: 'column', gap: 4 }}>
      {calendars.map(cal => (
        <div
          key={cal.id}
          style={{
            display: 'flex', alignItems: 'center', gap: 8,
            padding: '4px 0',
            cursor: 'pointer',
          }}
          onClick={() => onToggle(cal.id, !cal.is_enabled)}
        >
          {/* Toggle */}
          <div style={{
            width: 28, height: 14,
            borderRadius: 7,
            background: cal.is_enabled ? theme.accent : theme.textMuted,
            position: 'relative',
            transition: 'background 0.2s',
            flexShrink: 0,
          }}>
            <div style={{
              position: 'absolute',
              width: 10, height: 10,
              borderRadius: '50%',
              background: '#fff',
              top: 2,
              left: cal.is_enabled ? 16 : 2,
              transition: 'left 0.2s',
            }} />
          </div>

          {/* Color dot */}
          <div style={{
            width: 8, height: 8, borderRadius: '50%',
            background: cal.background_color,
            flexShrink: 0,
          }} />

          {/* Name */}
          <div style={{
            fontFamily: isSticker ? theme.fontBody : theme.fontMono,
            fontSize: isSticker ? 11 : 9,
            color: cal.is_enabled ? theme.textPrimary : theme.textMuted,
            flex: 1,
            overflow: 'hidden',
            textOverflow: 'ellipsis',
            whiteSpace: 'nowrap',
          }}>
            {cal.summary}
            {cal.is_primary && (
              <span style={{ color: theme.textMuted, marginLeft: 4, fontSize: 7 }}>
                {isSticker ? '(main)' : '• PRIMARY'}
              </span>
            )}
          </div>
        </div>
      ))}
    </div>
  );
}
