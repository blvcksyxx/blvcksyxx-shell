# shellcheck shell=bash

preserve_and_reset_update() {
  local root="$1" target="$2" stamp="$3" log="$4"
  GIT_TERMINAL_PROMPT=0 GCM_INTERACTIVE=never git -c credential.helper= -C "$root" \
    branch "rice-before-update-$stamp" HEAD >>"$log" 2>&1 || true
  GIT_TERMINAL_PROMPT=0 GCM_INTERACTIVE=never git -c credential.helper= -C "$root" \
    stash push -u -m "rice: your changes before the update of $stamp" >>"$log" 2>&1 || return 1
  GIT_TERMINAL_PROMPT=0 GCM_INTERACTIVE=never git -c credential.helper= -C "$root" \
    reset --hard "$target" >>"$log" 2>&1
}
