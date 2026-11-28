export const site = {
  name: 'blvcksyxx shell',
  shortName: 'blvcksyxx',
  url: 'https://shell.blvcksyxx.xyz',
  github: 'https://github.com/blvcksyxx/blvcksyxx-shell',
  githubProfile: 'https://github.com/blvcksyxx',
  githubIssues: 'https://github.com/blvcksyxx/blvcksyxx-shell/issues',
  telegram: 'https://blvcksyxxchannel.t.me',
  personal: 'https://blvcksyxx.xyz',
  license:
    'https://github.com/blvcksyxx/blvcksyxx-shell/blob/main/LICENSE',
  installDocs:
    'https://github.com/blvcksyxx/blvcksyxx-shell/blob/main/docs/INSTALL.md',
  releases:
    'https://github.com/blvcksyxx/blvcksyxx-shell/releases/tag/v3.0.0',
  releaseNotes:
    'https://github.com/blvcksyxx/blvcksyxx-shell/blob/main/docs/releases/v3.0.0.md',
  version: 'v3.0.0',
  description:
    'blvcksyxx shell is a Linux desktop shell for Hyprland and niri: Files, Photos, Music and Videos, a Material 3 launcher and Settings app, Presets, Profiles, 17 styles, 9 bar styles, Vibe, Care, screen time, focus mode, a screenshot editor and signed updates.',
} as const;

export const nav = [
  { label: 'new', href: '#whats-new', icon: 'sparkles' },
  { label: 'previews', href: '#previews', icon: 'images' },
  { label: 'interface', href: '#interface', icon: 'panels-top-left' },
  { label: 'features', href: '#features', icon: 'grid-2x2' },
  { label: 'install', href: '#install', icon: 'terminal' },
  { label: 'faq', href: '#faq', icon: 'circle-help' },
] as const;

export const whatsNew = [
  {
    num: '00',
    title: 'One release, V4.85 to V6.82',
    body: 'v3.0.0 folds the whole upstream V4.85–V6.82 line into blvcksyxx shell: new apps, a new launcher, a rebuilt Settings app, Presets and Profiles, 17 styles, 9 bar styles, Vibe, Care, screen time, focus mode and a new lock screen. The fork keeps its Edge bar, Onyx widget style, clipboard widget and bottom-right control-centre corner.',
    tags: ['26 upstream releases', 'one upgrade', 'fork kept'],
  },
  {
    num: '01',
    title: 'Files, Photos, Music and Videos',
    body: 'The shell has its own apps now, in Material 3 and the wallpaper’s colors. Files has bookmarks, drives, trash, Quick look, drag and drop, archives and a terminal here. Photos groups pictures by day or month. Music and Videos share one player with a queue, MPRIS and resume. SUPER + E opens Files.',
    tags: ['SUPER + E', 'Quick look', 'MPRIS'],
  },
  {
    num: '02',
    title: 'A launcher that thinks with you',
    body: 'The new Material 3 launcher comes in Drawer, Spotlight and Side sheet. It finds files after three letters, emoji after a colon, sums and conversions as you type, and puts favourites and filters first. The fork’s 300 ms toggle guard stays, so releasing Super does not close it again.',
    tags: ['Drawer', 'Spotlight', 'Side sheet', '300 ms'],
  },
  {
    num: '03',
    title: 'Settings, rebuilt around you',
    body: 'A Material 3 Settings app with search, breadcrumbs, Account, Presets, Profiles, Care, Screen time, Focus and the Equalizer. Presets put a whole desktop on in one click, Profiles keep several, Care cleans and updates, and a dot marks every setting you changed with a one-click reset.',
    tags: ['Presets', 'Profiles', 'Care', 'Screen time'],
  },
  {
    num: '04',
    title: '17 styles, 9 bars, and Vibe',
    body: 'Catppuccin, Rosé Pine, Tokyo Night, Gruvbox, Nord, Everforest, Kanagawa, Luxe, OLED, Brutal, Sakura and more. Nine bar styles from Edge and Frame to Floating, Islands and Notch, with nine workspace styles from dots and lines to number pills and Pac-Man. Vibe takes the colors of your cover, glows with the beat and puts lyrics on the desktop.',
    tags: ['17 styles', '9 bars', 'Vibe', 'Pac-Man'],
  },
  {
    num: '05',
    title: 'Screenshots, recordings, Glance',
    body: 'Every shot gets a card: edit it in the shell’s own editor, pin it over your windows, read a QR code or copy the text. Recordings get playback, trimming and GIF. The Glance lock screen brings a very large clock, your shape turning behind it and fingerprint unlock when fprintd is enrolled.',
    tags: ['editor', 'pin', 'trim', 'Glance'],
  },
  {
    num: '06',
    title: 'Lighter, safer, and the Toolbox is gone',
    body: 'As upstream removed the Toolbox in V4.92, SUPER + X, the top-right corner, the games library and the local chat leave; rice-find takes over file search and currency rates. The shell restarts after a crash, rice-doctor explains what is wrong, Gentoo is supported, and updates still come only from github.com and a signed commit.',
    tags: ['rice-find', 'rice-doctor', 'Gentoo', 'signed'],
  },
] as const;

export const previews = [
  {
    src: '/screenshots/settings-home.webp',
    alt: 'blvcksyxx shell Material 3 Settings home with the welcome card, account, profiles and quick links',
    title: 'Settings · Home',
    caption: 'The whole desktop at a glance: theme, uptime, distro and the switches you reach for.',
    wide: true,
  },
  {
    src: '/screenshots/files.webp',
    alt: 'blvcksyxx shell Files app with bookmarks, drives, a photo grid and Quick look',
    title: 'Files',
    caption: 'Bookmarks, drives, trash, Quick look, drag and drop, archives and a terminal here.',
    wide: true,
  },
  {
    src: '/screenshots/photos.webp',
    alt: 'blvcksyxx shell Photos app with pictures grouped by day, albums and favourites',
    title: 'Photos',
    caption: 'Your pictures by day or month, albums from folders, favourites and a zooming viewer.',
    wide: false,
  },
  {
    src: '/screenshots/music.webp',
    alt: 'blvcksyxx shell Music app with a Home page, covers, playlists and a queue',
    title: 'Music',
    caption: 'Tags, albums, artists, a queue, shuffle and MPRIS; the bar and island follow along.',
    wide: false,
  },
  {
    src: '/screenshots/settings-presets.webp',
    alt: 'blvcksyxx shell Presets page with whole desktops shown as pictures of their wallpaper and bar',
    title: 'Presets',
    caption: 'A whole desktop in one click, and My setup to put yours back.',
    wide: false,
  },
  {
    src: '/screenshots/settings-bar-styles.webp',
    alt: 'blvcksyxx shell Bar styles page with every bar look drawn on the current wallpaper',
    title: 'Bar styles',
    caption: 'Edge, Frame, Floating, Dynamic, Flat, Island, Islands, Pills and Notch.',
    wide: false,
  },
  {
    src: '/screenshots/settings-themes.webp',
    alt: 'blvcksyxx shell Themes page with Catppuccin, Rosé Pine, Tokyo Night, Gruvbox, Nord and more',
    title: '17 styles',
    caption: 'Catppuccin, Rosé Pine, Tokyo Night, Gruvbox, Nord, Everforest, Kanagawa and the shell’s own.',
    wide: false,
  },
  {
    src: '/screenshots/settings-launcher.webp',
    alt: 'blvcksyxx shell Launcher page with Drawer, Spotlight and Side sheet layouts',
    title: 'Launcher',
    caption: 'Three Material 3 layouts, files, emoji, conversions and favourites.',
    wide: false,
  },
  {
    src: '/screenshots/settings-care.webp',
    alt: 'blvcksyxx shell Care page with live memory use, updates and clean-up sizes',
    title: 'Care',
    caption: 'What the shell uses, what can be freed, updates and clean-up in one place.',
    wide: false,
  },
  {
    src: '/screenshots/settings-screen-time.webp',
    alt: 'blvcksyxx shell Screen time page with today against the average, hours and apps',
    title: 'Screen time',
    caption: 'Today against your average, the hours, the apps and the last seven days.',
    wide: false,
  },
  {
    src: '/screenshots/settings-keybinds.webp',
    alt: 'blvcksyxx shell Keybinds page with searchable shortcut groups and key caps',
    title: 'Keybinds',
    caption: 'Every shell key, and the window manager keys you free for your own actions.',
    wide: false,
  },
  {
    src: '/screenshots/settings-update.webp',
    alt: 'blvcksyxx shell Update Center showing V3.0.0 is up to date',
    title: 'Update Center · v3.0.0',
    caption: 'You are up to date. Signed updates, local changes kept aside.',
    wide: true,
  },
] as const;

export const wallpaperPreviews = [
  {
    name: 'Nebula',
    src: '/wallpapers/space-nebula-1600.webp',
    jpg: '/wallpapers/space-nebula-1600.jpg',
  },
  {
    name: 'Galaxy',
    src: '/wallpapers/space-galaxy-1600.webp',
    jpg: '/wallpapers/space-galaxy-1600.jpg',
  },
  {
    name: 'Black hole',
    src: '/wallpapers/space-black-hole-1600.webp',
    jpg: '/wallpapers/space-black-hole-1600.jpg',
  },
  {
    name: 'Eclipse',
    src: '/wallpapers/space-eclipse-1600.webp',
    jpg: '/wallpapers/space-eclipse-1600.jpg',
  },
] as const;

export const platforms = [
  {
    id: 'arch',
    label: 'Arch',
    detail: 'Arch · CachyOS · EndeavourOS · Garuda',
    command: `sudo pacman -S --needed git base-devel
git clone https://github.com/blvcksyxx/blvcksyxx-shell && cd blvcksyxx-shell
./install.sh`,
  },
  {
    id: 'fedora',
    label: 'Fedora',
    detail: 'Fedora · Nobara · Bazzite commands',
    command: `sudo dnf install -y git
git clone https://github.com/blvcksyxx/blvcksyxx-shell && cd blvcksyxx-shell
./install.sh`,
  },
  {
    id: 'nixos',
    label: 'NixOS',
    detail: 'NixOS module · flakes or classic',
    command: `git clone https://github.com/blvcksyxx/blvcksyxx-shell && cd blvcksyxx-shell
# add to /etc/nixos/configuration.nix:
# imports = [ /path/to/blvcksyxx-shell/nix/module.nix ];
sudo nixos-rebuild switch && ./install.sh`,
  },
] as const;

export const requirements = [
  'Hyprland 0.55+ or niri 25.05+',
  'Quickshell, Wayland and the usual desktop tools',
  'Arch, CachyOS, EndeavourOS, Garuda, Fedora, Nobara or NixOS',
] as const;

export const faqs = [
  {
    q: 'What do I need to run blvcksyxx shell?',
    a: 'A Linux desktop with Hyprland 0.55+ or niri 25.05+, Quickshell and the usual Wayland tools. On the supported distributions the installer takes care of the packages, configs and first-run setup.',
  },
  {
    q: 'Which distributions are supported?',
    a: 'Arch Linux, CachyOS, EndeavourOS, Garuda and Artix follow the Arch route. Fedora and Nobara are supported through the project’s COPR packages. NixOS uses the included module, and Gentoo (with Calculate, Redcore and Funtoo) has its own installer. Bazzite and Silverblue get the rpm-ostree steps printed by the installer. Manjaro may not work because its Hyprland can be older than 0.55.',
  },
  {
    q: 'Will it overwrite my existing configuration?',
    a: 'Every file the installer replaces is copied to ~/.config/blvcksyxx-shell-backup-<time>/ first. Updates keep the files you changed, and ./install.sh --restore puts the last backup back.',
  },
  {
    q: 'Do I need an AUR helper?',
    a: 'No. On Arch, paru or yay are used when they are already installed; otherwise the installer sets up yay only if something the shell needs is missing from the official repositories.',
  },
  {
    q: 'How do updates work?',
    a: 'Run rice-update, or use Update now in the update notification or in Settings → Update Center. The updater fetches the newest version and keeps your configuration. If git pull cannot run, local changes are kept on a branch and in a stash.',
  },
  {
    q: 'Does it work on macOS?',
    a: 'No. blvcksyxx shell is built on Quickshell, Hyprland and niri, which are Linux / Wayland projects. The installer stops on macOS with a clear message instead of making a broken partial install. A macOS version would have to be a separate native application.',
  },
  {
    q: 'Can I carry my settings to another computer?',
    a: 'Yes. Settings > System > Care > Backup writes your whole setup to one file in ~/blvcksyxx-backups: settings, themes, keybinds, window rules, your avatar and the wallpaper. Restore keeps your current setup first, and a fresh install offers the backup in Make it yours.',
  },
  {
    q: 'Is it free?',
    a: 'Yes. blvcksyxx shell is open source under the MIT license. You can use, modify and share it, provided the copyright and permission notice in LICENSE stay with copies or substantial portions of the software.',
  },
] as const;
