import React, { useEffect, useRef, useState } from 'react';
import { invoke } from '@tauri-apps/api/core';
import { listen } from '@tauri-apps/api/event';
import { useTheme } from '../hooks/useTheme.js';
import JetShape from './JetShape.jsx';
import { formatTime } from '../utils/linkExtraction.js';

const BOB_KEYFRAMES = `
@keyframes bob { 0%,100% { transform: translateY(0px); } 50% { transform: translateY(-6px); } }
@keyframes bobSticker { 0%,100% { transform: translateY(0px); } 50% { transform: translateY(-5px); } }
@keyframes launchPulse { 0% { opacity:1; transform:scale(1); } 50% { opacity:0.6; transform:scale(0.9); } 100% { opacity:1; transform:scale(1); } }
@keyframes conflictGlow { 0%,100% { box-shadow: 0 0 0px transparent; } 50% { box-shadow: 0 0 12px 3px var(--warning); } }
`;

export default function RunwayDock() {
  const { theme } = useTheme();
  const [meetings, setMeetings] = useState([]);
  const [hoveredId, setHoveredId] = useState(null);
  const [tooltip, setTooltip] = useState(null);
  const [flightGroups, setFlightGroups] = useState([]);

  useEffect(() => {
    const unlistenTick = listen('scheduler-tick', (e) => {
      setMeetings(e.payload.meetings ?? []);
      setFlightGroups(e.payload.flight_groups ?? []);
    });

    // Position dock above taskbar on mount
    invoke('cmd_get_taskbar_info').then(info => {
      const dockH = 130;
      const screenH = window.screen.height;
      const tbH = info.height ?? 48;
      invoke('move_dock_window', { y: screenH - dockH - tbH }).catch(() => {});
    }).catch(() => {});

    return () => { unlistenTick.then(fn => fn()); };
  }, []);

  const visibleMeetings = meetings.filter(m =>
    m.status === 'Standby' || m.status === 'Launching' || m.status === 'Airborne'
  );

  const getConflictRank = (meetingId) => {
    for (const group of flightGroups) {
      if (!group.meetings || group.meetings.length < 2) continue;
      const idx = group.meetings.findIndex(m => m.id === meetingId);
      if (idx >= 0) return idx + 1;
    }
    return null;
  };

  const isConflict = (meetingId) => {
    return flightGroups.some(g => g.meetings?.length > 1 && g.meetings.some(m => m.id === meetingId));
  };

  const isSticker = theme.id === 'sticker';
  const bobAnim = isSticker ? 'bobSticker 2s ease-in-out infinite' : 'bob 2s ease-in-out infinite';

  return (
    <div style={{
      width: '100vw', height: '100vh',
      background: theme.backgroundDock,
      display: 'flex', alignItems: 'center',
      padding: '0 16px',
      gap: 8,
      borderTop: `2px solid ${theme.runwayMarkingColor}`,
      position: 'relative',
      '--warning': theme.warningColor,
    }}>
      <style>{BOB_KEYFRAMES}</style>

      {/* Runway label */}
      <div style={{
        fontFamily: theme.fontMono,
        fontSize: 9,
        color: theme.runwayMarkingColor,
        letterSpacing: 2,
        writingMode: 'vertical-rl',
        textOrientation: 'mixed',
        transform: 'rotate(180deg)',
        paddingRight: 6,
        opacity: 0.8,
        flexShrink: 0,
      }}>
        {theme.runwayLabel}
      </div>

      {/* Runway dashes */}
      <div style={{
        position: 'absolute', bottom: 20, left: 50, right: 16,
        height: 2,
        background: `repeating-linear-gradient(90deg, ${theme.runwayMarkingColor} 0px, ${theme.runwayMarkingColor} 20px, transparent 20px, transparent 40px)`,
        opacity: 0.3,
        pointerEvents: 'none',
      }} />

      {/* Jets */}
      <div style={{ display: 'flex', gap: 12, alignItems: 'center', flex: 1, overflowX: 'auto', paddingBottom: 4 }}>
        {visibleMeetings.length === 0 ? (
          <div style={{ fontFamily: theme.fontMono, color: theme.textMuted, fontSize: 10, letterSpacing: 2, margin: 'auto' }}>
            {isSticker ? 'No meetings today ✈' : 'NO FLIGHTS SCHEDULED'}
          </div>
        ) : visibleMeetings.map((m, idx) => {
          const conflict = isConflict(m.id);
          const rank = getConflictRank(m.id);
          const isLaunching = m.status === 'Launching';
          const delay = idx * 0.15;

          return (
            <div
              key={m.id}
              style={{ position: 'relative', flexShrink: 0, cursor: 'pointer' }}
              onMouseEnter={() => { setHoveredId(m.id); setTooltip(m); }}
              onMouseLeave={() => { setHoveredId(null); setTooltip(null); }}
              onDoubleClick={() => invoke('cmd_open_meeting_link', { meetingId: m.id }).catch(() => {})}
              onContextMenu={(e) => {
                e.preventDefault();
                invoke('cmd_manual_launch', { meetingId: m.id }).catch(() => {});
              }}
            >
              {/* Conflict glow border */}
              {conflict && (
                <div style={{
                  position: 'absolute', inset: -4,
                  borderRadius: 8,
                  animation: 'conflictGlow 1.5s ease-in-out infinite',
                  pointerEvents: 'none',
                  zIndex: 0,
                }} />
              )}

              {/* Jet with idle bob */}
              <div style={{
                animation: isLaunching
                  ? 'launchPulse 0.4s ease-in-out infinite'
                  : `${bobAnim.replace('2s', `${2 + delay}s`)}`,
                animationDelay: `${delay}s`,
                position: 'relative', zIndex: 1,
              }}>
                <JetShape
                  shape={theme.jetShape}
                  color={m.jet_color}
                  width={theme.jetWidth}
                  height={theme.jetHeight}
                />
              </div>

              {/* Priority rank badge for conflicts */}
              {rank && (
                <div style={{
                  position: 'absolute', top: -6, right: -6,
                  width: 16, height: 16,
                  borderRadius: '50%',
                  background: theme.warningColor,
                  color: '#fff',
                  fontSize: 9,
                  fontFamily: theme.fontMono,
                  display: 'flex', alignItems: 'center', justifyContent: 'center',
                  fontWeight: 'bold',
                  zIndex: 2,
                }}>
                  {rank}
                </div>
              )}

              {/* Time label */}
              <div style={{
                fontFamily: theme.fontMono,
                fontSize: 8,
                color: theme.textMuted,
                textAlign: 'center',
                marginTop: 2,
                letterSpacing: 1,
              }}>
                {formatTime(m.start_time)}
              </div>
            </div>
          );
        })}
      </div>

      {/* Hover tooltip */}
      {tooltip && hoveredId && (
        <div style={{
          position: 'absolute',
          bottom: '110%',
          left: '50%',
          transform: 'translateX(-50%)',
          background: theme.backgroundSecondary,
          border: `1px solid ${theme.accent}`,
          borderRadius: 6,
          padding: '6px 10px',
          minWidth: 160,
          zIndex: 100,
          pointerEvents: 'none',
        }}>
          <div style={{ fontFamily: theme.fontHeader, fontSize: 10, color: theme.textPrimary, marginBottom: 2 }}>
            {tooltip.title}
          </div>
          <div style={{ fontFamily: theme.fontMono, fontSize: 9, color: theme.textMuted }}>
            {formatTime(tooltip.start_time)} · {tooltip.attendee_count} attendees
          </div>
          {tooltip.meeting_link && (
            <div style={{ fontFamily: theme.fontMono, fontSize: 8, color: theme.accent, marginTop: 2 }}>
              🔗 Video link available
            </div>
          )}
        </div>
      )}
    </div>
  );
}
