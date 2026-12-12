#!/usr/bin/env bash
set -euo pipefail
root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
export HOME="$tmp/home" USER=test
ROOT="$root"
BK="$tmp/backup"
SUMS="$HOME/.config/rice/installed.sums"
KEPTF="$HOME/.cache/rice/kept-edits"
PREV_REV=""
PRE_LIST="$tmp/preexisting"
DRY_RUN=0
mkdir -p "$HOME/.config/quickshell" "$HOME/.config/rice" "$HOME/.cache/rice"
touch "$PRE_LIST"
warn() { printf '%s\n' "$*" >&2; }
. "$root/install/lib/files.sh"

printf 'old install\n' >"$HOME/.config/theme.conf"
printf '%s\n' "$HOME/.config/theme.conf" >>"$PRE_LIST"
printf 'new install\n' >"$tmp/theme.conf"
put "$tmp/theme.conf" "$HOME/.config/theme.conf"
[[ "$(cat "$BK/.config/theme.conf")" == 'old install' ]]
[[ "$(cat "$HOME/.config/theme.conf")" == 'new install' ]]

src="$tmp/source"
dst="$HOME/.config/quickshell"
mkdir -p "$src"
printf 'shipped version\n' >"$dst/Panel.qml"
rec_sum "$dst/Panel.qml"
printf 'user edit\n' >"$dst/Panel.qml"
printf 'updated version\n' >"$src/Panel.qml"
copy_tree "$src" "$dst"
[[ "$(cat "$dst/Panel.qml")" == 'user edit' ]]
[[ "$(cat "$dst/Panel.qml.rice-update")" == 'updated version' ]]
[[ "$(cat "$KEPTF")" == '.config/quickshell/Panel.qml' ]]
echo 'ok - replaced files are backed up and edited QML remains in place'
