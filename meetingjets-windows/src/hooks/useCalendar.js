import { useState, useEffect, useCallback } from 'react';
import { invoke } from '@tauri-apps/api/core';
import { listen } from '@tauri-apps/api/event';

export function useCalendar(isSignedIn) {
  const [meetings, setMeetings] = useState([]);
  const [calendars, setCalendars] = useState([]);
  const [lastSync, setLastSync] = useState('Never');
  const [loading, setLoading] = useState(false);

  const refresh = useCallback(async () => {
    if (!isSignedIn) return;
    setLoading(true);
    try {
      const [cals, mtgs] = await Promise.all([
        invoke('cmd_fetch_calendars'),
        invoke('cmd_fetch_meetings'),
      ]);
      setCalendars(cals);
      setMeetings(mtgs);
      const desc = await invoke('cmd_get_last_sync');
      setLastSync(desc);
    } catch (e) {
      console.error('Calendar fetch error:', e);
    } finally {
      setLoading(false);
    }
  }, [isSignedIn]);

  useEffect(() => {
    if (isSignedIn) refresh();

    const unlistenMeetings = listen('meetings-updated', (event) => {
      setMeetings(event.payload);
      invoke('cmd_get_last_sync').then(setLastSync).catch(() => {});
    });
    const unlistenCalendars = listen('calendars-updated', (event) => {
      setCalendars(event.payload);
    });
    const unlistenRefresh = listen('cmd-refresh', () => refresh());

    return () => {
      unlistenMeetings.then(fn => fn());
      unlistenCalendars.then(fn => fn());
      unlistenRefresh.then(fn => fn());
    };
  }, [isSignedIn, refresh]);

  const toggleCalendar = async (id, enabled) => {
    await invoke('cmd_toggle_calendar', { id, enabled });
    setCalendars(prev => prev.map(c => c.id === id ? { ...c, is_enabled: enabled } : c));
    await refresh();
  };

  const loadDemoMeetings = async () => {
    const demos = await invoke('cmd_load_demo_meetings');
    setMeetings(demos);
  };

  const clearDemoMeetings = async () => {
    await invoke('cmd_clear_demo_meetings');
    setMeetings([]);
  };

  return { meetings, setMeetings, calendars, lastSync, loading, refresh, toggleCalendar, loadDemoMeetings, clearDemoMeetings };
}
