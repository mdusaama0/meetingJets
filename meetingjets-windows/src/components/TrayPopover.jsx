import React, { useState, useEffect } from 'react';
import { useTheme } from '../hooks/useTheme.jsx';
import { useAuth } from '../hooks/useAuth.js';
import { useCalendar } from '../hooks/useCalendar.js';
import { useScheduler } from '../hooks/useScheduler.js';
import Radar from './Radar.jsx';
import StatusBoard from './StatusBoard.jsx';
import FlightManifest from './FlightManifest.jsx';
import SignInView from './SignInView.jsx';
import Settings from './Settings.jsx';

export default function TrayPopover() {
  const { theme } = useTheme();
  const { authState, isSignedIn, email, loading, error, signIn, signOut } = useAuth();
  const {
    meetings, calendars, lastSync,
    refresh, toggleCalendar,
    loadDemoMeetings, clearDemoMeetings,
  } = useCalendar(isSignedIn);
  const { snapshot } = useScheduler();

  const [view, setView] = useState('main');  // 'main' | 'settings'
  const [isDemoMode, setIsDemoMode] = useState(false);
  const [showAbout, setShowAbout] = useState(false);

  const isSticker = theme.id === 'sticker';

  const handleDemoOn = async () => {
    await loadDemoMeetings();
    setIsDemoMode(true);
  };
  const handleDemoExit = async () => {
    await clearDemoMeetings();
    setIsDemoMode(false);
  };
  const handleSignOut = async () => {
    await signOut();
    if (isDemoMode) await clearDemoMeetings();
    setIsDemoMode(false);
  };

  // Show sign-in if not authed and not demo
  const showSignIn = !isSignedIn && !isDemoMode;

  return (
    <div style={{
      width: '100vw', height: '100vh',
      background: theme.backgroundPrimary,
      display: 'flex', flexDirection: 'column',
      fontFamily: theme.fontBody,
      overflow: 'hidden',
      borderRadius: 10,
      boxShadow: '0 8px 32px rgba(0,0,0,0.4)',
    }}>

      {/* Header */}
      <div style={{
        display: 'flex', alignItems: 'center', justifyContent: 'space-between',
        padding: '10px 14px 8px',
        borderBottom: `1px solid ${theme.accent}30`,
        flexShrink: 0,
      }}>
        <div style={{ display: 'flex', alignItems: 'center', gap: 8 }}>
          <span style={{ fontSize: 16 }}>✈️</span>
          <span style={{
            fontFamily: theme.fontHeader,
            fontSize: isSticker ? 13 : 11,
            color: theme.textPrimary,
            letterSpacing: isSticker ? 1 : 3,
          }}>
            {isSticker ? 'MeetingJets' : 'MEETINGJETS'}
          </span>
        </div>
        <div style={{ display: 'flex', gap: 6 }}>
          <button
            onClick={() => setView(view === 'settings' ? 'main' : 'settings')}
            style={{
              background: 'none', border: 'none',
              color: view === 'settings' ? theme.accent : theme.textMuted,
              fontSize: 14, cursor: 'pointer', lineHeight: 1,
            }}
            title="Settings"
          >
            ⚙️
          </button>
        </div>
      </div>

      {/* Body */}
      {showSignIn ? (
        <SignInView
          onSignIn={signIn}
          onDemoMode={handleDemoOn}
          loading={loading}
          error={error}
        />
      ) : view === 'settings' ? (
        <Settings
          email={email}
          calendars={calendars}
          lastSync={lastSync}
          onSignOut={handleSignOut}
          onToggleCalendar={toggleCalendar}
          onRefresh={refresh}
          onShowAbout={() => setShowAbout(true)}
          onDemoOn={handleDemoOn}
          onDemoExit={handleDemoExit}
          isDemoMode={isDemoMode}
        />
      ) : (
        <div style={{ flex: 1, display: 'flex', flexDirection: 'column', overflow: 'hidden' }}>
          {/* Radar + status */}
          <div style={{
            display: 'flex', gap: 12, alignItems: 'flex-start',
            padding: '12px 14px 8px',
            flexShrink: 0,
          }}>
            <Radar meetings={snapshot.meetings ?? meetings} size={100} />
            <div style={{ flex: 1 }}>
              <StatusBoard snapshot={snapshot} />
            </div>
          </div>

          <div style={{ height: 1, background: `${theme.accent}20`, margin: '0 14px' }} />

          {/* Manifest label */}
          <div style={{
            fontFamily: theme.fontMono,
            fontSize: 8,
            color: theme.accent,
            letterSpacing: 3,
            padding: '8px 14px 4px',
            flexShrink: 0,
          }}>
            {isSticker ? 'flights' : 'FLIGHT MANIFEST'}
          </div>

          {/* Manifest */}
          <div style={{ flex: 1, overflowY: 'auto', padding: '0 14px 12px' }}>
            <FlightManifest manifest={snapshot.manifest ?? []} />
          </div>

          {/* Launch all button (arcade only, like macOS) */}
          {!isSticker && snapshot.parked_count > 0 && (
            <div style={{ padding: '8px 14px', flexShrink: 0 }}>
              <button style={{
                width: '100%',
                background: `${theme.accent}20`,
                border: `1px solid ${theme.accent}60`,
                borderRadius: 4,
                color: theme.accent,
                fontFamily: theme.fontMono,
                fontSize: 9,
                padding: '6px 0',
                cursor: 'pointer',
                letterSpacing: 2,
              }}>
                ▶ LAUNCH ALL
              </button>
            </div>
          )}
        </div>
      )}

      {/* About modal */}
      {showAbout && (
        <div style={{
          position: 'absolute', inset: 0,
          background: theme.backgroundPrimary,
          display: 'flex', flexDirection: 'column',
          alignItems: 'center', justifyContent: 'center',
          gap: 12, padding: 24, zIndex: 100,
        }}>
          <div style={{ fontSize: 48 }}>✈️</div>
          <div style={{ fontFamily: theme.fontHeader, fontSize: 16, color: theme.textPrimary }}>
            MeetingJets
          </div>
          <div style={{ fontFamily: theme.fontMono, fontSize: 10, color: theme.textMuted }}>
            Version 1.0.0 for Windows
          </div>
          <div style={{ fontFamily: theme.fontMono, fontSize: 9, color: theme.textMuted, textAlign: 'center', maxWidth: 200 }}>
            Your meetings, on the runway. ✈️
          </div>
          <button onClick={() => setShowAbout(false)} style={{
            marginTop: 16,
            background: theme.accent, color: theme.backgroundPrimary,
            border: 'none', borderRadius: isSticker ? 20 : 4,
            fontFamily: theme.fontMono, fontSize: 10,
            padding: '6px 18px', cursor: 'pointer', letterSpacing: 1,
          }}>
            CLOSE
          </button>
        </div>
      )}
    </div>
  );
}
