// Mirror of GoogleCalendarService link extraction patterns
const PATTERNS = [
  /https:\/\/meet\.google\.com\/[a-z]{3}-[a-z]{4}-[a-z]{3}/,
  /https:\/\/meet\.google\.com\/[a-zA-Z0-9_\-]+/,
  /https:\/\/[\w.-]*zoom\.us\/j\/\d+[\w?=&\-]*/,
  /https:\/\/teams\.microsoft\.com\/l\/meetup-join\/\S+/,
  /https:\/\/[\w.-]*webex\.com\/\S+/,
  /https:\/\/[\w.-]*whereby\.com\/\S+/,
  /https:\/\/[\w.-]*around\.co\/\S+/,
];

export function extractMeetingLink(event) {
  if (event.hangout_link) return event.hangout_link;
  const ep = event.conference_data?.entry_points?.find(e => e.entry_point_type === 'video');
  if (ep?.uri) return ep.uri;

  const text = [event.location, event.description].filter(Boolean).join('\n');
  for (const pattern of PATTERNS) {
    const match = text.match(pattern);
    if (match) return match[0].replace(/[.,;)>"']+$/, '');
  }
  return null;
}

export function formatTime(isoString) {
  if (!isoString) return '';
  const d = new Date(isoString);
  return d.toLocaleTimeString([], { hour: 'numeric', minute: '2-digit' });
}

export function formatCountdown(seconds) {
  if (seconds <= 0) return 'NOW';
  const m = Math.floor(seconds / 60);
  const s = Math.floor(seconds % 60);
  if (m > 0) return `${m}m ${s}s`;
  return `${s}s`;
}
