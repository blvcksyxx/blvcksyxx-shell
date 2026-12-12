import { defineConfig } from 'astro/config';
import sitemap from '@astrojs/sitemap';
import tailwindcss from '@tailwindcss/vite';

const siteUrl = 'https://shell.blvcksyxx.xyz';
const updated = new Date('2026-11-29T00:00:00Z');

const screenshots = [
  ['desktop-1080.webp', 'blvcksyxx shell desktop', 'The Edge bar, widgets and dock on a 1920 × 1080 desktop'],
  ['settings-home.webp', 'blvcksyxx shell Settings home', 'Material 3 Settings home with the welcome card, account and quick switches'],
  ['files.webp', 'blvcksyxx shell Files', 'Bookmarks, drives, trash, Quick look and a photo grid in the wallpaper colours'],
  ['photos.webp', 'blvcksyxx shell Photos', 'Pictures by day or month, albums, favourites and a zooming viewer'],
  ['music.webp', 'blvcksyxx shell Music', 'A Home page with covers, playlists, a queue and MPRIS'],
  ['settings-presets.webp', 'blvcksyxx shell Presets', 'Whole desktops in one click, each shown on its wallpaper'],
  ['settings-bar-styles.webp', 'blvcksyxx shell bar styles', 'Edge, Frame, Floating, Dynamic, Flat, Island, Islands, Pills and Notch'],
  ['settings-themes.webp', 'blvcksyxx shell styles', 'Catppuccin, Rosé Pine, Tokyo Night, Gruvbox, Nord and the shell’s own'],
  ['settings-launcher.webp', 'blvcksyxx shell launcher', 'Drawer, Spotlight and Side sheet, files, emoji and conversions'],
  ['settings-care.webp', 'blvcksyxx shell Care', 'Live memory use, updates and clean-up sizes in one place'],
  ['settings-screen-time.webp', 'blvcksyxx shell Screen time', 'Today against the average, the hours, the apps and the last seven days'],
  ['settings-keybinds.webp', 'blvcksyxx shell keybinds', 'Shell shortcuts and the window manager keys you free for your own actions'],
  ['settings-update.webp', 'blvcksyxx shell Update Center', 'Signed updates, now on v3.0.0, without losing local changes'],
];

const wallpapers = [
  ['space-nebula-1600.jpg', 'Nebula wallpaper'],
  ['space-galaxy-1600.jpg', 'Galaxy wallpaper'],
  ['space-black-hole-1600.jpg', 'Black hole wallpaper'],
  ['space-eclipse-1600.jpg', 'Eclipse wallpaper'],
];

const images = [
  ...screenshots.map(([file, title, caption]) => ({
    url: `${siteUrl}/screenshots/${file}`,
    title,
    caption,
  })),
  ...wallpapers.map(([file, title]) => ({
    url: `${siteUrl}/wallpapers/${file}`,
    title,
    caption: `${title} included with blvcksyxx shell`,
  })),
];

export default defineConfig({
  site: siteUrl,
  output: 'static',
  trailingSlash: 'never',
  integrations: [
    sitemap({
      filter: (page) => !page.includes('/__og-preview'),
      serialize(item) {
        if (item.url === `${siteUrl}/`) {
          return {
            ...item,
            lastmod: updated.toISOString(),
            changefreq: 'weekly',
            priority: 1,
            img: images,
          };
        }
        return item;
      },
    }),
  ],
  vite: {
    plugins: [tailwindcss()],
  },
  build: {
    inlineStylesheets: 'auto',
  },
});
