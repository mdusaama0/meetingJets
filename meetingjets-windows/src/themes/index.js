import { arcadeTheme } from './arcade.js';
import { stickerTheme } from './sticker.js';

export const ALL_THEMES = [arcadeTheme, stickerTheme];
export const DEFAULT_THEME_ID = 'arcade';

export function getTheme(id) {
  return ALL_THEMES.find(t => t.id === id) ?? arcadeTheme;
}

export { arcadeTheme, stickerTheme };
