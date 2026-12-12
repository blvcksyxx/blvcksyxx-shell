#!/usr/bin/env bash

# Package-manager steps; shared state and helper functions come from install.sh.

step_packages() {
  case "$FAMILY" in
    arch)
      sudo_keepalive || return 0
      if [ "$DRY_RUN" = 1 ]; then
        info "would install ${#ARCH_PKGS[@]} packages: ${ARCH_PKGS[*]}"; return 0
      fi
      # a stuck pacman is almost always another pacman, or its lock file left behind
      if pgrep -x pacman >/dev/null 2>&1; then
        warn "Another pacman is running right now (a software center, another terminal?). Wait for it, or this waits too."
      elif [ -e /var/lib/pacman/db.lck ]; then
        warn "pacman's lock file is left behind from an update that was stopped: sudo rm /var/lib/pacman/db.lck"
      fi
      artix_repos
      if [ "${NO_UPGRADE:-0}" = 1 ]; then
        note "Skipping the system update (--no-upgrade): if a package then fails to download, run: sudo pacman -Syu"
      else
        note "A full system update can take long on a slow connection or an old system. Skip it with ./install.sh --no-upgrade"
        # Artix with Arch's [extra]: Artix's own build of a package replaces Arch's, and the old one's split-off part
        # has to go ("geocode-glib-2 -> world/geocode-glib: remove geocode-glib-common?"). --noconfirm says no to
        # that and the update fails; --ask=4 says yes to removing the conflicting package (Artix's wiki does the same)
        ask=(); [ "$DISTRO_ID" = artix ] && ask=(--ask=4)
        live "Updating your system first (Arch needs this before new packages)" sudo pacman -Syu --noconfirm "${ask[@]}" ||
          { [ "$DISTRO_ID" = artix ] && warn "On Artix a package from Arch can clash with Artix's own one: run  sudo pacman -Syu  and answer Y to replacing it and y to removing the old part, then run the installer again."; }
      fi
      task "Checking where each package comes from" pkg_check
      pkg_load
      note "${#REPO_PKGS[@]} from the official repositories, ${#AUR_PKGS[@]} from the AUR"
      if ! live "Installing ${#REPO_PKGS[@]} packages: desktop, shell, tools and fonts" \
           sudo pacman -S --needed --noconfirm "${REPO_PKGS[@]}"; then
        # one package (a conflict, a typo) must not stop all the others
        warn "Installing them together failed, trying one by one"
        local p failed=()
        for p in "${REPO_PKGS[@]}"; do
          pacman -Qi "$p" >/dev/null 2>&1 && continue
          task "  $p" sudo pacman -S --needed --noconfirm "$p" || failed+=("$p")
        done
        [ "${#failed[@]}" -gt 0 ] && warn "Could not install: ${failed[*]} (see $LOG)"
      fi
      if [ "${#AUR_PKGS[@]}" -gt 0 ]; then
        local helper; helper="$(aur_helper)"
        # yay is optional and nothing asks about it: paru or yay are used when you have one; otherwise yay is
        # built only when the shell itself needs an AUR package (the cursor and the fonts have other ways in),
        # or when you ask for it (--aur). --no-aur: never.
        if [ -z "$helper" ]; then
          local p need=()
          for p in "${AUR_PKGS[@]}"; do
            case " ${AUR_NEEDED[*]} " in *" $p "*) need+=("$p") ;; esac
          done
          if [ "$AUR_ARG" = yes ] || [ -n "$HELPER_ARG" ] || { [ "$AUR_ARG" != no ] && [ "${#need[@]}" -gt 0 ]; }; then
            local want="${HELPER_ARG:-yay}"
            [ "${#need[@]}" -gt 0 ] && note "The shell needs these from the AUR: ${need[*]}, so $want is set up for them"
            info "Building $want (AUR helper). Its output is shown below."
            if "install_$want"; then ok "$want is installed"; helper=$want; else fail "$want could not be built"; fi
          else
            note "No AUR helper: skipping ${AUR_PKGS[*]} (not needed; ./install.sh --aur gets them)"
            AUR_PKGS=()
          fi
        fi
        if [ -n "$helper" ]; then
          local extra=(--needed --noconfirm --sudoloop)
          [ "$helper" = paru ] && extra+=(--skipreview)
          info "Installing ${#AUR_PKGS[@]} AUR packages with $helper: ${AUR_PKGS[*]}"
          note "AUR packages are built on your computer; their output is shown so nothing waits invisibly."
          if "$helper" -S "${extra[@]}" "${AUR_PKGS[@]}"; then ok "AUR packages installed"
          else warn "Some AUR packages failed. Try later: $helper -S ${AUR_PKGS[*]}"; fi
        elif [ "${#AUR_PKGS[@]}" -gt 0 ]; then
          warn "Skipped AUR packages. Install them later: ${AUR_PKGS[*]}"
        fi
      fi
      # power modes in the notification center (not when TLP or auto-cpufreq already manage power)
      # without systemd: service scripts, D-Bus, elogind, NetworkManager, the login sessions (first: the two below need them)
      nosystemd_setup
      if pacman -Qi power-profiles-daemon >/dev/null 2>&1 && ! pacman -Qi tlp >/dev/null 2>&1 && ! pacman -Qi auto-cpufreq >/dev/null 2>&1; then
        svc_on "Turning on power modes (power-profiles-daemon)" power-profiles-daemon power-profiles-daemon
      fi
      if pacman -Qi bluez >/dev/null 2>&1; then
        svc_on "Turning on the Bluetooth service" bluetooth "bluetoothd|bluetooth"
      fi
      ;;
    fedora)
      if [ "$FEDORA_ATOMIC" = 1 ]; then
        warn "$DISTRO_NAME is an atomic (image based) Fedora: packages are layered with rpm-ostree."
        note "Run these, reboot, then ./install.sh again:"
        local c; for c in "${FEDORA_COPRS[@]}"; do note "  sudo wget -P /etc/yum.repos.d/ https://copr.fedorainfracloud.org/coprs/$c/repo/fedora-\$(rpm -E %fedora)/${c%%/*}-${c##*/}-fedora-\$(rpm -E %fedora).repo"; done
        local first=() p; for p in "${FEDORA_PKGS[@]}"; do first+=("${p%%|*}"); done
        note "  rpm-ostree install ${first[*]}"
        return 0
      fi
      sudo_keepalive || return 0
      if [ "$DRY_RUN" = 1 ]; then
        info "would enable COPR ${FEDORA_COPRS[*]} and install ${#FEDORA_PKGS[@]} packages: ${FEDORA_PKGS[*]//|/ or }"; return 0
      fi
      task "COPR support for dnf" sudo dnf install -y 'dnf-command(copr)'
      local c
      for c in "${FEDORA_COPRS[@]}"; do task "Enabling COPR $c" fedora_copr "$c"; done
      task "Checking which packages your Fedora has" fedora_check
      local have=() absent=() p n
      for p in "${FEDORA_PKGS[@]}"; do
        n="$(fedora_pick "$p")"
        if [ -n "$n" ]; then have+=("$n"); else absent+=("${p//|/ or }"); fi
      done
      # repoquery did not work at all: just try everything (first names)
      if [ "${#have[@]}" = 0 ]; then have=(); for p in "${FEDORA_PKGS[@]}"; do have+=("${p%%|*}"); done; absent=(); fi
      note "${#have[@]} packages to install${absent[0]:+, not in your repositories: ${absent[*]}}"
      if ! live "Installing ${#have[@]} packages: desktop, shell, tools and fonts" sudo dnf install -y --skip-unavailable "${have[@]}"; then
        warn "Installing them together failed, trying one by one"
        local failed=()
        for p in "${have[@]}"; do
          rpm -q "$p" >/dev/null 2>&1 && continue
          task "  $p" sudo dnf install -y "$p" || failed+=("$p")
        done
        [ "${#failed[@]}" -gt 0 ] && warn "Could not install: ${failed[*]} (see $LOG)"
      fi
      if ! command -v matugen >/dev/null 2>&1; then
        if task "matugen (theme colors) from its GitHub releases" matugen_download; then ok "matugen is in ~/.local/bin"
        else warn "matugen could not be installed: colors from the wallpaper will not change (cargo install matugen works too)"; fi
      fi
      # power modes, unless TLP or auto-cpufreq already manage power
      if rpm -q power-profiles-daemon >/dev/null 2>&1 && ! rpm -q tlp >/dev/null 2>&1 && ! rpm -q auto-cpufreq >/dev/null 2>&1; then
        task "Turning on power modes (power-profiles-daemon)" sudo systemctl enable --now power-profiles-daemon.service
      fi
      rpm -q bluez >/dev/null 2>&1 && task "Turning on the Bluetooth service" sudo systemctl enable --now bluetooth.service
      ;;
    gentoo)
      # Portage, in its own file (it also runs alone: bash install/gentoo.sh)
      # shellcheck source=install/gentoo.sh
      GENTOO_SOURCED=1 . "$ROOT/install/gentoo.sh"
      gentoo_packages
      ;;
    nixos)
      info "NixOS installs packages from your system configuration, not from this script."
      note "Add this line to /etc/nixos/configuration.nix:"
      printf '\n        %simports = [ %s/nix/module.nix ];%s\n\n' "$CW" "$ROOT" "$C0"
      note "or with flakes:  inputs.blvcksyxx-shell.url = \"github:blvcksyxx/blvcksyxx-shell\";"
      note "then run:  sudo nixos-rebuild switch"
      note "Infinite Desktop (SUPER + ALT + mouse) also needs, next to the module import:  programs.blvcksyxx-shell.user = \"$USER\";"
      ;;
    *)
      warn "$DISTRO_NAME is not supported for automatic packages."
      note "Install these with your package manager, then run ./install.sh again:"
      note "${NEED_CMDS[*]}"
      ;;
  esac
}
