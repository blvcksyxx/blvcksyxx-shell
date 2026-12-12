# Testing

Test the installer and the shell without touching your live setup. Run every command from
the repository root.

## 1. Static checks

```bash
# shell syntax
bash -n install.sh install/lib/*.sh
for f in bin/*; do head -n1 "$f" 2>/dev/null | grep -q bash && bash -n "$f"; done
bash tests/version.sh
bash tests/update-migration.sh
bash tests/install-dry-run.sh
bash tests/install-files.sh
python3 tests/community.py
python3 tests/community-add-theme.py
python3 tests/trust-key.py
python3 tests/quickshell-architecture.py
python3 tests/niri.py
python3 tests/i18n.py
node tests/bar-layout.js

# platform gate: on Linux it proceeds, on anything else it exits before changing files
./install.sh --dry-run --yes

# python syntax
python3 -m py_compile install/lib/fixup.py install/lib/migrate_qml.py install/tools/*.py

# QML syntax and duplicate bindings (requires a working Qt 6 qmllint)
bash tests/qml-syntax.sh
```

License check: `LICENSE` must contain the MIT permission notice and the copyright lines.

```bash
test -s LICENSE
grep -q 'MIT License' LICENSE
grep -q 'Permission is hereby granted' LICENSE
```

Build the website and check its generated internal links after installing the locked site dependencies:

```bash
cd site && npm ci && npm run check && npm run build
cd .. && python3 tests/site-links.py
```

Privacy check: no home paths, user names, private keys, tokens or personal e-mail addresses.

```bash
grep -rIn '/home/blvcksyxx' . --exclude-dir=.git --exclude=TESTING.md
grep -rInE 'BEGIN (RSA|OPENSSH|EC|DSA) PRIVATE KEY|ghp_[A-Za-z0-9]{20,}|github_pat_|AKIA[0-9A-Z]{16}' . \
  --exclude-dir=.git --exclude=TESTING.md
grep -rInE '[[:alnum:]._%+-]+@[[:alnum:].-]+\.[A-Za-z]{2,}' . \
  --exclude-dir=.git --exclude=TESTING.md \
  | grep -vE 'users\.noreply\.github\.com|@HOME@|@USER@|example\.(com|org)' || true
```

File inventory: wallpapers, sounds, scripts and settings must be present and executable.

```bash
find wallpapers -type f | sort
find sounds -type f | wc -l
find bin -type f ! -perm -u+x
jq empty settings/rice/*.json
```

## 2. Dry run in a temporary HOME

The dry run changes nothing and is safe even inside a running Hyprland session.

```bash
tmp="$(mktemp -d)"
HOME="$tmp" ./install.sh --yes --dry-run --no-packages
find "$tmp" -mindepth 1 -print
```

Expected: the installer prints the planned steps, finishes without errors, and `find` prints
nothing. Review the step list: package step skipped, window manager question skipped,
backup folder would be `$HOME/.config/blvcksyxx-shell-backup-<time>`.

Also test the help and the argument guard:

```bash
./install.sh --help
./install.sh --definitely-not-an-option; echo "exit=$?"   # non-zero, usage shown
```

## 3. Full install in a VM or a separate user

A real install writes configs and may restart the running shell, so do it in a VM or as a
user who is not running the shell.

### Virtual machine (recommended)

1. Start an Arch, CachyOS or Fedora VM and take a snapshot.
2. Clone the repository inside the VM and run the interactive installer:

   ```bash
   git clone https://github.com/blvcksyxx/blvcksyxx-shell && cd blvcksyxx-shell
   ./install.sh
   ```

3. Reboot, pick **Hyprland** (or **niri**) on the login screen.
4. Run the smoke test below.
5. Restore the snapshot for the next test.

### Separate user on the current machine

Packages are skipped if the host already has them; add `--no-packages` to be safe.

```bash
sudo useradd -m -s /bin/bash rice-test
sudo passwd rice-test
sudo -u rice-test git clone https://github.com/blvcksyxx/blvcksyxx-shell /home/rice-test/blvcksyxx-shell
sudo -u rice-test /home/rice-test/blvcksyxx-shell/install.sh --yes --no-packages
```

Log out, log in as `rice-test`, choose Hyprland, and run the smoke test. Remove the user
afterwards with `sudo userdel -r rice-test`.

## 4. Install on your own machine

Do this only after the repository is committed, so the old state can be recovered.

1. Back up the current setup separately if it matters:

   ```bash
   rsync -a ~/.config/ ~/.config-before-blvcksyxx-install/
   ```

2. Dry run first:

   ```bash
   ./install.sh --dry-run
   ```

3. Real install:

   ```bash
   ./install.sh
   ```

4. The installer saves every replaced file in `~/.config/blvcksyxx-shell-backup-<time>/`.
   Undo with:

   ```bash
   ./install.sh --restore
   ```

## 5. Smoke test after install

- Log out and back in, choose the window manager, and confirm the desktop starts.
- `SUPER + U` opens Settings; **About** shows the expected version and **Home** shows the
  distribution logo.
- The bar appears, the launcher (`SUPER + R`), wallpaper picker (`SUPER + W`), control
  center (`SUPER + N`) and game bar (`SUPER + G`) open.
- `SUPER + ALT + W` opens widget edit mode; **Onyx**, **Google** and **Outline** styles
  can be selected.
- The bottom-right hot corner opens the control center.
- The lock screen preview works in Settings > Idle; locking and unlocking works.
- The saved choices arrived: Russian locale (`settings/rice/region.json`), Navy color
  mode, custom control center layout, custom bar and widget setup.
- No sound-hardware helper is installed and no PulseAudio configuration is copied.
- A fresh install gets the **Edge** bar (Settings > Bar) and the **Wallpaper** launcher
  look; a machine that already chose another style or theme keeps it.
- `SUPER + R` opens the Material 3 launcher; Drawer, Spotlight and Side sheet switch in
  Settings > Desktop > Launcher, `:` finds emoji, a file name after three letters shows
  files, and `10 km in mi` converts. The launcher closes and reopens at once (the 300 ms
  guard), and the old Toolbox and its top-right corner are gone.
- Files, Photos, Music and Videos open from the menu and from `SUPER + E`; the toolbar,
  quick look, drag and drop, bookmarks and trash work, and each app takes the wallpaper's
  colors.
- Settings > Appearance > Explore loads the four community themes, **Get** keeps one and
  **Use** applies it; Presets apply a whole desktop in one click and Profiles keep more
  than one setup.
- Vibe, Care, Screen time, Focus and the Equalizer open and report their state; the
  Equalizer writes its presets only when `easyeffects` is installed.
- Screenshot tool: `T` reads text with `tesseract` (Russian text too; Polish needs `tesseract-data-pol`), `L`
  translates it (with `translate-shell` installed; Google only after pressing Translate),
  `G` searches with the picture, and the Color mode copies a pixel's colour.
- `SUPER + SHIFT + R` opens the record menu; region, window and screen record, computer
  sound and microphone are on by default and can be toggled, and recording still starts
  without sound when the audio device is unavailable. With `wf-recorder` the computer's
  sound is recorded; `gpu-screen-recorder` can take both.
- `SUPER + /` opens the key sheet; changed keys from Settings > Keybinds appear there.
- Settings > Appearance > Themes: Save adds a theme, Export writes JSON, Import reads it
  back in a second home, and deleting the active theme falls back to blvcksyxx.
- The launcher shows files from the home after three letters, leaves out `.cache` and
  `node_modules`, and `/` in front shows only files.
- On a machine with a live wallpaper, the SDDM login screen plays the video when
  QtMultimedia is available and shows a still frame otherwise.
- Settings in Russian: the new launcher, Files, Themes, Edge bar and key-sheet lines are
  Russian where translated; an untranslated line falls back to English instead of an
  empty label.

Commands:

```bash
hyprctl configerrors          # Hyprland: empty output
niri validate                 # niri: no errors
pgrep -af 'quickshell|qs'     # shell processes are running
rice-update                   # after the GitHub repository exists
```

## 6. Update and restore

```bash
./install.sh --update --dry-run
./install.sh --update
./install.sh --restore          # interactive, picks the newest backup
```

Check that `--update` keeps local changes to config files and that `--restore` puts the
backup back without deleting files that did not exist before the install.

## 7. Clean clone check

```bash
tmp="$(mktemp -d)"
git clone /path/to/blvcksyxx-shell "$tmp/blvcksyxx-clean"
cd "$tmp/blvcksyxx-clean"
bash -n install.sh install/lib/*.sh
for f in bin/*; do head -n1 "$f" 2>/dev/null | grep -q bash && bash -n "$f"; done
git status --short
git log --format='%an <%ae>%n%s'
```

Expected: no submodules, no broken symlinks, no untracked files, and the release commit authored
by the account's verified identity.

## 8. Publish

Update `VERSION` and the notes in `docs/releases/`, commit, then tag that commit:

```bash
git tag -a v2.0.0 -m 'blvcksyxx shell 2.0.0'
git push origin main v2.0.0
```

Create the GitHub release from the notes file (`gh release create v2.0.0 --title 'v2.0.0'
--notes-file docs/releases/v2.0.0.md`) or with **Releases → Draft a new release**. The
release workflow uploads the signed assets and `SHA256SUMS`; check that every asset is
present before announcing. Upload
`assets/social-preview.png` as the repository social preview in **Settings → General →
Social preview**. Then test the updater:

```bash
rice-update
```

## Expected warnings

- `qmllint` reports warnings for Quickshell-specific properties; only syntax errors matter.
- `quickshell/rice-lockscreen/` keeps only the lock screen's own QML: the shared components
  (`Fonts`, `T`, `Look`, `Blob`, ...) are copied from `rice-desktop` by `rice-lock` (`sync_shared`)
  when the screen locks, so linting that folder alone may call them unknown.
- `settings/rice/region.json` intentionally keeps `"lang": "ru"`.
