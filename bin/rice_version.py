#!/usr/bin/env python3
"""Compare the shell's numeric and semantic release versions."""

import re
import sys


VERSION = re.compile(
    r"^[vV]?(0|[1-9][0-9]*)(?:\.(0|[1-9][0-9]*))?(?:\.(0|[1-9][0-9]*))?"
    r"(?:-([0-9A-Za-z-]+(?:\.[0-9A-Za-z-]+)*))?"
    r"(?:\+[0-9A-Za-z-]+(?:\.[0-9A-Za-z-]+)*)?$"
)


def key(version):
    match = VERSION.fullmatch((version or "").strip())
    if not match:
        raise ValueError("invalid version: %r" % version)
    major, minor, patch, prerelease = match.groups()
    core = tuple(int(part or 0) for part in (major, minor, patch))
    if prerelease is None:
        return core, 1, ()
    identifiers = []
    for part in prerelease.split("."):
        if part.isdigit():
            if len(part) > 1 and part.startswith("0"):
                raise ValueError("invalid numeric prerelease identifier: %r" % part)
            identifiers.append((0, int(part)))
        else:
            identifiers.append((1, part))
    return core, 0, tuple(identifiers)


def compare(left, right):
    a, b = key(left), key(right)
    return (a > b) - (a < b)


def main(argv):
    if len(argv) != 4 or argv[1] != "newer":
        print("usage: rice_version.py newer VERSION VERSION", file=sys.stderr)
        return 2
    try:
        return 0 if compare(argv[2], argv[3]) > 0 else 1
    except ValueError as error:
        print(error, file=sys.stderr)
        return 2


if __name__ == "__main__":
    raise SystemExit(main(sys.argv))
