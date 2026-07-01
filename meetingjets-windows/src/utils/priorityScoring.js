// Mirror of FlightGroup.priorityScore() in Swift
export function priorityScore(meeting) {
  let score = 0;
  if (meeting.meeting_link)   score += 50;
  if (meeting.is_organizer)   score += 30;
  score += Math.min((meeting.attendee_count ?? 0) * 3, 30);
  const durSecs = (new Date(meeting.end_time) - new Date(meeting.start_time)) / 1000;
  if (durSecs >= 3600)       score += 20;
  else if (durSecs >= 1800)  score += 10;
  if (meeting.is_recurring)  score += 5;
  return score;
}

export function buildFlightGroups(meetings) {
  const standby = meetings
    .filter(m => m.status === 'Standby')
    .sort((a, b) => new Date(a.start_time) - new Date(b.start_time));

  const groups = [];
  const assigned = new Set();

  for (const anchor of standby) {
    if (assigned.has(anchor.id)) continue;

    const cluster = standby.filter(m => {
      if (assigned.has(m.id)) return false;
      const diff = Math.abs(new Date(m.start_time) - new Date(anchor.start_time)) / 1000;
      return diff < 120;
    });

    cluster.sort((a, b) => priorityScore(b) - priorityScore(a));
    const earliest = cluster.reduce((min, m) => new Date(m.start_time) < new Date(min.start_time) ? m : min);

    cluster.forEach(m => assigned.add(m.id));
    groups.push({
      id: cluster.map(m => m.id).sort().join('|'),
      meetings: cluster,
      earliest_start: earliest.start_time,
      launched: false,
    });
  }
  return groups;
}

export function buildManifestItems(meetings, flightGroups) {
  const items = [];
  const sorted = [...flightGroups].sort((a, b) => new Date(a.earliest_start) - new Date(b.earliest_start));

  for (const group of sorted) {
    const live = group.meetings.filter(gm => meetings.find(m => m.id === gm.id));
    if (!live.length) continue;

    if (live.length > 1) {
      items.push({ type: 'GroupHeader', warning_text: '⚠️ Same time' });
      live.forEach((m, i) => items.push({ type: 'Meeting', meeting: m, priority_rank: i + 1 }));
    } else {
      items.push({ type: 'Meeting', meeting: live[0], priority_rank: null });
    }
  }

  meetings
    .filter(m => m.status === 'Departed' || m.status === 'Missed')
    .forEach(m => items.push({ type: 'Meeting', meeting: m, priority_rank: null }));

  return items;
}
