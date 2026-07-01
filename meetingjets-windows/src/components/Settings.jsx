import React, { useState, useEffect } from 'react';
import { invoke } from '@tauri-apps/api/core';
import { useTheme } from '../hooks/useTheme.jsx';
import { ALL_THEMES } from '../themes/index.js';
import CalendarPicker from './CalendarPicker.jsx';

const LEAD_TIMES = [
  { label: 'At start', value: 0 },
  { label: '30s', value: 30 },
  { label: '1m', value: 60 },
  { label: '2m', value: 120 },
  { label: '5m', value: 300 },
];
const FLY_SPEEDS = [
  { label: 'Slow', value: 18000 },
  { label: 'Normal', value: 12000 },
  { label: 'Fast', value: 7000 },
  { label: 'Sonic', value: 3000 },
];
const AUTO_JOIN = [
  { label: 'On time', value: 'OnTime' },
  { label: '30s late', value: 'ThirtySecondsLate' },
  { label: 'Manual', value: 'ManualOnly' },
];

export default function Settings({
  email, calendars, lastSync,
  onSignOut, onToggleCalendar,
  onRefresh, onShowAbout,
  onDemoOn, onDemoExit, isDemoMode,
}) {
  const { theme, themeId, switchTheme } = useTheme();
  const isSticker = theme.id === 'sticker';

  const [settings, setSettings] = useState({
    lead_time_secs: 60,
    fly_enabled: true,
    auto_join: true,
    auto_join_timing: 'OnTime',
    fly_speed_override: 0,
  });
  const [launchAtLogin, setLaunchAtLogin] = useState(false);

  useEffect(() => {
    invoke('cmd_get_settings').then(setSettings).catch(() => {});
    invoke('cmd_get_launch_at_login').then(setLaunchAtLogin).catch(() => {});
  }, []);

  const updateSetting = (key, value) => {
    const updated = { ...settings, [key]: value };
    setSettings(updated);
    invoke('cmd_update_settings', { settings: updated }).catch(() => {});
  };

  const setLaunchLogin = async (v) => {
    setLaunchAtLogin(v);
    await invoke('cmd_set_launch_at_login', { enabled: v }).catch(() => {});
  };

  const SectionHeader = ({ children }) => (
    <div style={{
      fontFamily: theme.fontMono,
      fontSize: isSticker ? 10 : 8,
      color: theme.accent,
      letterSpacing: isSticker ? 1 : 3,
      padding: '10px 0 4px',
      borderBottom: `1px solid ${theme.accent}30`,
      marginBottom: 6,
    }}>
      {isSticker ? children.toLowerCase() : children}
    </div>
  );

  const Toggle = ({ value, onChange }) => (
    <div onClick={() => onChange(!value)} style={{ cursor: 'pointer' }}>
      <div style={{
        width: 32, height: 16, borderRadius: 8,
        background: value ? theme.accent : theme.textMuted,
        position: 'relative', transition: 'background 0.2s',
      }}>
        <div style={{
          position: 'absolute', width: 12, height: 12,
          borderRadius: '50%', background: '#fff',
          top: 2, left: value ? 18 : 2, transition: 'left 0.2s',
        }} />
      </div>
    </div>
  );

  const SegmentedControl = ({ options, value, onChange, small }) => (
    <div style={{ display: 'flex', gap: 2, flexWrap: 'wrap' }}>
      {options.map(opt => (
        <button key={opt.value} onClick={() => onChange(opt.value)} style={{
          background: value === opt.value ? theme.accent : 'rgba(0,0,0,0.2)',
          color: value === opt.value ? theme.backgroundPrimary : theme.textMuted,
          border: `1px solid ${value === opt.value ? theme.accent : theme.textMuted + '40'}`,
          borderRadius: isSticker ? 12 : 3,
          padding: small ? '2px 6px' : '3px 8px',
          fontFamily: theme.fontMono,
          fontSize: small ? 8 : 9,
          cursor: 'pointer',
          fontWeight: value === opt.value ? 'bold' : 'normal',
        }}>
          {opt.label}
        </button>
      ))}
    </div>
  );

  const Row = ({ label, children }) => (
    <div style={{ display: 'flex', alignItems: 'center', justifyContent: 'space-between', gap: 8, marginBottom: 6 }}>
      <div style={{ fontFamily: isSticker ? theme.fontBody : theme.fontMono, fontSize: isSticker ? 11 : 9, color: theme.textSecondary }}>
        {label}
      </div>
      {children}
    </div>
  );

  return (
    <div style={{
      padding: '0 12px 20px',
      overflowY: 'auto',
      height: '100%',
      color: theme.textPrimary,
    }}>

      {/* Account */}
      <SectionHeader>ACCOUNT</SectionHeader>
      {email ? (
        <Row label={email}>
          <button onClick={onSignOut} style={{
            background: 'none', border: 'none', color: 'red',
            fontFamily: theme.fontMono, fontSize: 8, cursor: 'pointer', letterSpacing: 1,
          }}>
            {isSticker ? 'Sign Out' : 'SIGN OUT'}
          </button>
        </Row>
      ) : isDemoMode ? (
        <Row label={isSticker ? 'Demo mode' : 'DEMO MODE'}>
          <button onClick={onDemoExit} style={{
            background: 'none', border: 'none', color: 'red',
            fontFamily: theme.fontMono, fontSize: 8, cursor: 'pointer',
          }}>
            {isSticker ? 'Exit Demo' : 'EXIT DEMO'}
          </button>
        </Row>
      ) : (
        <div style={{ fontFamily: theme.fontMono, fontSize: 9, color: theme.textMuted, marginBottom: 6 }}>
          {isSticker ? 'Not signed in' : 'NOT SIGNED IN'}
        </div>
      )}

      {/* Theme */}
      <SectionHeader>THEME</SectionHeader>
      <div style={{ display: 'flex', gap: 8, marginBottom: 4 }}>
        {ALL_THEMES.map(t => (
          <div
            key={t.id}
            onClick={() => switchTheme(t.id)}
            style={{
              flex: 1, padding: '8px 6px', borderRadius: isSticker ? 8 : 4,
              border: `2px solid ${themeId === t.id ? theme.accent : theme.textMuted + '40'}`,
              background: t.backgroundPrimary,
              cursor: 'pointer', textAlign: 'center',
              transition: 'border-color 0.2s',
            }}
          >
            <div style={{ fontSize: 18 }}>{t.icon}</div>
            <div style={{ fontFamily: "'Courier New', monospace", fontSize: 8, color: t.textMuted, marginTop: 2 }}>
              {t.displayName}
            </div>
          </div>
        ))}
      </div>

      {/* Calendars */}
      <SectionHeader>CALENDARS</SectionHeader>
      <CalendarPicker calendars={calendars} onToggle={onToggleCalendar} />

      {/* Launch timing */}
      <SectionHeader>NOTIFY BEFORE</SectionHeader>
      <SegmentedControl
        options={LEAD_TIMES}
        value={settings.lead_time_secs}
        onChange={v => updateSetting('lead_time_secs', v)}
      />

      {/* Auto-join */}
      <SectionHeader>AUTO-JOIN</SectionHeader>
      <Row label={isSticker ? 'Auto-open meeting link' : 'AUTO-OPEN LINK'}>
        <Toggle value={settings.auto_join} onChange={v => updateSetting('auto_join', v)} />
      </Row>
      {settings.auto_join && (
        <SegmentedControl
          options={AUTO_JOIN}
          value={settings.auto_join_timing}
          onChange={v => updateSetting('auto_join_timing', v)}
          small
        />
      )}

      {/* Fly speed */}
      <SectionHeader>FLY SPEED</SectionHeader>
      <SegmentedControl
        options={FLY_SPEEDS}
        value={settings.fly_speed_override || 12000}
        onChange={v => updateSetting('fly_speed_override', v === 12000 ? 0 : v)}
      />

      {/* Fly animation */}
      <SectionHeader>ANIMATIONS</SectionHeader>
      <Row label={isSticker ? 'Fly animation' : 'FLY ANIMATION'}>
        <Toggle value={settings.fly_enabled} onChange={v => updateSetting('fly_enabled', v)} />
      </Row>

      {/* System */}
      <SectionHeader>SYSTEM</SectionHeader>
      <Row label={isSticker ? 'Launch at login' : 'LAUNCH AT LOGIN'}>
        <Toggle value={launchAtLogin} onChange={setLaunchLogin} />
      </Row>
      <Row label={isSticker ? 'Last synced' : 'LAST SYNC'}>
        <div style={{ fontFamily: theme.fontMono, fontSize: 8, color: theme.textMuted }}>{lastSync}</div>
      </Row>
      <div style={{ display: 'flex', gap: 8, marginTop: 8 }}>
        <button onClick={onRefresh} style={{
          flex: 1, background: `${theme.accent}20`, border: `1px solid ${theme.accent}40`,
          borderRadius: isSticker ? 12 : 3, color: theme.accent, fontFamily: theme.fontMono,
          fontSize: 9, padding: '5px 0', cursor: 'pointer', letterSpacing: 1,
        }}>
          {isSticker ? 'Refresh' : 'REFRESH'}
        </button>
        <button onClick={onShowAbout} style={{
          flex: 1, background: 'rgba(0,0,0,0.1)', border: `1px solid ${theme.textMuted}30`,
          borderRadius: isSticker ? 12 : 3, color: theme.textMuted, fontFamily: theme.fontMono,
          fontSize: 9, padding: '5px 0', cursor: 'pointer', letterSpacing: 1,
        }}>
          {isSticker ? 'About' : 'ABOUT'}
        </button>
      </div>

      {/* Demo mode toggle */}
      {!email && !isDemoMode && (
        <button onClick={onDemoOn} style={{
          width: '100%', marginTop: 8,
          background: 'none', border: `1px dashed ${theme.textMuted}40`,
          borderRadius: isSticker ? 12 : 3, color: theme.textMuted,
          fontFamily: theme.fontMono, fontSize: 9, padding: '5px 0',
          cursor: 'pointer', letterSpacing: 1,
        }}>
          {isSticker ? 'Use demo data' : 'USE DEMO DATA'}
        </button>
      )}
    </div>
  );
}
