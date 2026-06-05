import { useState, useEffect } from 'react';
import { invoke } from '@tauri-apps/api/core';
import { listen } from '@tauri-apps/api/event';

export function useScheduler() {
  const [snapshot, setSnapshot] = useState({
    meetings: [],
    flight_groups: [],
    next_launch_countdown: 0,
    parked_count: 0,
    airborne_count: 0,
    completed_count: 0,
    conflict_count: 0,
    manifest: [],
  });

  const [launchEvent, setLaunchEvent] = useState(null);
  const [flyEvent, setFlyEvent] = useState(null);

  useEffect(() => {
    const unlistenTick = listen('scheduler-tick', (event) => {
      setSnapshot(event.payload);
    });
    const unlistenLaunch = listen('jet-launch', (event) => {
      setLaunchEvent(event.payload);
    });
    const unlistenFly = listen('jet-fly', (event) => {
      setFlyEvent(event.payload);
    });
    const unlistenDeparted = listen('jet-departed', (event) => {
      const ids = event.payload.meeting_ids;
      ids.forEach(id => invoke('cmd_mark_departed', { meetingId: id }).catch(() => {}));
    });

    // Load initial state
    invoke('cmd_get_scheduler_state').then(setSnapshot).catch(() => {});

    return () => {
      unlistenTick.then(fn => fn());
      unlistenLaunch.then(fn => fn());
      unlistenFly.then(fn => fn());
      unlistenDeparted.then(fn => fn());
    };
  }, []);

  const manualLaunch = (meetingId) => invoke('cmd_manual_launch', { meetingId });
  const openLink = (meetingId) => invoke('cmd_open_meeting_link', { meetingId });

  return { snapshot, launchEvent, flyEvent, manualLaunch, openLink };
}
