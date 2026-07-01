import React from 'react';
import { ThemeProvider } from './hooks/useTheme.jsx';
import RunwayDock from './components/RunwayDock.jsx';
import FlyingJetOverlay from './components/FlyingJetOverlay.jsx';
import TrayPopover from './components/TrayPopover.jsx';

// Each Tauri window loads this app, but renders only the component
// matching its URL path.
function Router() {
  const path = window.location.pathname;

  if (path === '/overlay') return <FlyingJetOverlay />;
  if (path === '/popover') return <TrayPopover />;
  return <RunwayDock />;  // default: dock (path === '/')
}

export default function App() {
  return (
    <ThemeProvider>
      <Router />
    </ThemeProvider>
  );
}
