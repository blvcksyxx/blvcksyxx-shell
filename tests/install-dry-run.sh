#!/usr/bin/env bash
set -euo pipefail
root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
output="$(env -u USER HOME="$tmp/home" BLVCKSYXX_ALLOW_ROOT=1 "$root/install.sh" --yes --dry-run --no-packages 2>&1)"
if [[ "$output" == *"No such file or directory"* ]]; then
  printf '%s\n' "$output" >&2
  echo 'not ok - missing optional skip file produced an error' >&2
  exit 1
fi
[[ "$output" == *"Dry run finished. Nothing was changed."* ]]
echo 'ok - dry run handles a missing optional skip file'
