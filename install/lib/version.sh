# shellcheck shell=bash

ver_newer() {
  python3 "$ROOT/bin/rice_version.py" newer "$1" "$2"
}
