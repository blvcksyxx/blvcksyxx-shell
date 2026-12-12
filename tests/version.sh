#!/usr/bin/env bash
set -euo pipefail
root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
ROOT="$root"
. "$root/install/lib/version.sh"

check_newer() {
  if ver_newer "$1" "$2"; then
    printf 'ok - %s is newer than %s\n' "$1" "$2"
  else
    printf 'not ok - %s should be newer than %s\n' "$1" "$2" >&2
    return 1
  fi
}

check_not_newer() {
  if ver_newer "$1" "$2"; then
    printf 'not ok - %s should not be newer than %s\n' "$1" "$2" >&2
    return 1
  else
    printf 'ok - %s is not newer than %s\n' "$1" "$2"
  fi
}

check_newer 3.1.1 3.1.0
check_newer 3.1.10 3.1.9
check_newer 3.10.0 3.9.99
check_newer 1.1 1.0.9
check_newer 3.1.0 3.1.0-rc.1
check_not_newer 3.1.0-rc.1 3.1.0
check_not_newer 3.1.0 3.1.0+build.4
check_not_newer 3.1.0 3.1.1

if ver_newer 3.1.0-invalid.01 3.1.0; then
  echo 'not ok - invalid version was accepted' >&2
  exit 1
fi
echo 'ok - invalid version is rejected'

python3 - "$root" <<'PY'
import importlib.machinery
import importlib.util
import sys

root = sys.argv[1]
sys.path.insert(0, root + "/bin")
loader = importlib.machinery.SourceFileLoader("rice_update", root + "/bin/rice-update")
spec = importlib.util.spec_from_loader("rice_update", loader)
module = importlib.util.module_from_spec(spec)
loader.exec_module(module)
text = "## V3.1.10\n- future\n\n## V3.1.1\n- exact\n"
assert module.news(text, "3.1.1") == ["exact"]
print("ok - release notes match the full version")
PY
