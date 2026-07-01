import React from 'react';
import { useTheme } from '../hooks/useTheme.jsx';

export default function SignInView({ onSignIn, onDemoMode, loading, error }) {
  const { theme } = useTheme();
  const isSticker = theme.id === 'sticker';

  return (
    <div style={{
      display: 'flex', flexDirection: 'column',
      alignItems: 'center', justifyContent: 'center',
      height: '100%', padding: 32,
      background: theme.backgroundPrimary,
      gap: 16,
    }}>
      {/* Logo */}
      <div style={{ fontSize: isSticker ? 52 : 48, lineHeight: 1 }}>✈️</div>

      {/* App name */}
      <div style={{
        fontFamily: theme.fontHeader,
        fontSize: isSticker ? 20 : 18,
        color: theme.textPrimary,
        letterSpacing: isSticker ? 1 : 4,
        textAlign: 'center',
      }}>
        {isSticker ? 'MeetingJets' : 'MEETINGJETS'}
      </div>

      <div style={{ width: 40, height: 1, background: theme.accent, opacity: 0.5 }} />

      {/* Heading */}
      <div style={{
        fontFamily: theme.fontBody,
        fontSize: isSticker ? 13 : 11,
        color: theme.textSecondary,
        textAlign: 'center',
        letterSpacing: isSticker ? 0.5 : 2,
        lineHeight: 1.5,
      }}>
        {isSticker ? 'Connect Google Calendar' : 'CONNECT GOOGLE CALENDAR'}
      </div>

      {/* Sign in button */}
      <button
        onClick={onSignIn}
        disabled={loading}
        style={{
          background: loading ? theme.textMuted : theme.accent,
          color: theme.backgroundPrimary,
          border: 'none',
          borderRadius: isSticker ? 20 : 4,
          padding: isSticker ? '10px 24px' : '8px 20px',
          fontFamily: theme.fontBody,
          fontSize: isSticker ? 13 : 10,
          letterSpacing: isSticker ? 0.5 : 2,
          cursor: loading ? 'not-allowed' : 'pointer',
          fontWeight: 'bold',
          transition: 'opacity 0.2s',
        }}
      >
        {loading ? '...' : isSticker ? 'Sign in with Google' : 'SIGN IN WITH GOOGLE'}
      </button>

      {error && (
        <div style={{
          fontFamily: theme.fontMono,
          fontSize: 9,
          color: theme.warningColor,
          textAlign: 'center',
          maxWidth: 240,
        }}>
          {error}
        </div>
      )}

      {/* Privacy note */}
      <div style={{
        fontFamily: theme.fontMono,
        fontSize: 8,
        color: theme.textMuted,
        textAlign: 'center',
        maxWidth: 200,
        lineHeight: 1.6,
        letterSpacing: 0.5,
      }}>
        Read-only access. We never modify your calendar.
      </div>

      {/* Demo link */}
      <button
        onClick={onDemoMode}
        style={{
          background: 'none',
          border: 'none',
          color: theme.textMuted,
          fontFamily: theme.fontMono,
          fontSize: 8,
          cursor: 'pointer',
          letterSpacing: 1,
          textDecoration: 'underline',
        }}
      >
        Or try demo data
      </button>
    </div>
  );
}
