#!/usr/bin/env python3
"""The planets of the Solar system widget (solar.js) against what happened, and will happen, in the sky."""
import json
import os
import shutil
import subprocess
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
node = shutil.which("node")
if not node:
    print("1..0 # skipped: no node")
    raise SystemExit
js = open(ROOT + "/quickshell/rice-desktop/solar.js").read().replace(".pragma library", "")
js += """
const L = (i, d) => at(i, Date.parse(d))[0], D = (i, d) => at(i, Date.parse(d))[1]
const off = (a, b) => Math.abs((a - b + 540) % 360 - 180)
console.log(JSON.stringify([
  ["the winter solstice of 2026: the Earth is where it has to be", off(L(2, "2026-12-21T20:50Z"), 90) < 0.6],
  ["the summer solstice of 2027", off(L(2, "2027-06-21T14:11Z"), 270) < 0.6],
  ["the 3rd of January: nearest to the Sun (147.1 million km)", Math.abs(D(2, "2027-01-03T03:00Z") * 149.5979 - 147.1) < 0.2],
  ["the 19th of February 2027: Mars is opposite the Sun, behind the Earth", off(L(3, "2027-02-19T15:00Z"), L(2, "2027-02-19T15:00Z")) < 1.2],
  ["the 21st of December 2020: Jupiter and Saturn next to each other", off(L(4, "2020-12-21T18:00Z"), L(5, "2020-12-21T18:00Z")) < 3],
  ["the 8th of June 2004: Venus in front of the Sun", off(L(1, "2004-06-08T08:20Z"), L(2, "2004-06-08T08:20Z")) < 0.3],
  ["the 11th of November 2019: Mercury in front of the Sun", off(L(0, "2019-11-11T15:20Z"), L(2, "2019-11-11T15:20Z")) < 0.5],
  ["the full moon of the 24th of December 2026 is on the side away from the Sun", off(moon(Date.parse("2026-12-24T01:28Z")), L(2, "2026-12-24T01:28Z")) < 9],
  ["the eclipse of the 12th of August 2026: the Moon stands before the Sun", off(moon(Date.parse("2026-08-12T17:46Z")), L(2, "2026-08-12T17:46Z") + 180) < 9]
]))"""
r = json.loads(subprocess.run([node, "-e", js], capture_output=True, text=True, check=True).stdout)
bad = 0
for i, (what, good) in enumerate(r, 1):
    print(("ok " if good else "not ok ") + str(i) + " - " + what)
    bad += not good
print("1..%d" % len(r))
sys.exit(1 if bad else 0)
