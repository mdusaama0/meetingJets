import { useState, useEffect, createContext, useContext } from 'react';
import { getTheme, DEFAULT_THEME_ID } from '../themes/index.js';

const ThemeContext = createContext(null);

export function ThemeProvider({ children }) {
  const [themeId, setThemeId] = useState(() => {
    return localStorage.getItem('mj-theme') ?? DEFAULT_THEME_ID;
  });

  const theme = getTheme(themeId);

  const switchTheme = (id) => {
    setThemeId(id);
    localStorage.setItem('mj-theme', id);
  };

  return (
    <ThemeContext.Provider value={{ theme, themeId, switchTheme }}>
      {children}
    </ThemeContext.Provider>
  );
}

export function useTheme() {
  const ctx = useContext(ThemeContext);
  if (!ctx) throw new Error('useTheme must be used inside ThemeProvider');
  return ctx;
}
