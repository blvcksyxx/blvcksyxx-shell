#!/usr/bin/env python3
import re
from pathlib import Path


root = Path(__file__).resolve().parents[1] / "quickshell/rice-desktop"
bar = (root / "Bar.qml").read_text()
island = (root / "DynIsland.qml").read_text()
services = (root / "BarSvc.qml").read_text()
trigger = (root / "Trigger.qml").read_text()
editor = (root / "EditPanel.qml").read_text()
info_card = (root / "IslandInfoCard.qml").read_text()

assert "readonly property var osIds: BarSvc.osIds" in bar
assert "os-release" not in bar and "os-release" not in island
assert services.count("/etc/os-release") == 1
assert "readonly property string osName: BarSvc.osName" in island
assert "readonly property var wx: BarSvc.wx" in island
assert "id: wProc" not in island
assert "function refreshWx()" in services and 'rice-weather", "json"' in services
assert "watchChanges: true" in trigger
assert "property int every: 30000" in trigger
assert not re.search(r"\bevery: (?:[1-9]\d{0,3}|[12]\d{4})\b", "\n".join(p.read_text() for p in root.glob("*.qml")))
assert 'import "BarLayout.js" as BarLayout' in bar and 'import "BarLayout.js" as BarLayout' in editor
assert "BarClock { host: bar; palette: gp }" in bar
assert "BarMedia { host: bar }" in bar
assert "BarLauncher { host: bar; palette: gp }" in bar
assert "BarTitle { host: bar }" in bar
assert "property var host: null" in (root / "BarLauncher.qml").read_text()
assert "property var palette: null" in (root / "BarLauncher.qml").read_text()
assert "property var host: null" in (root / "BarTitle.qml").read_text()
assert "AppPicker { id: appPicker" in editor
assert "apps.sort(function(a, b)" in editor
assert "matches.sort(" not in editor
assert "IslandInfoCard { host: isl; active: fInfo.act }" in island
assert "card.host.infoTab" in info_card and "card.host.pinMusic()" in info_card
assert "isl." not in info_card and "fInfo." not in info_card
assert "component Ring:" not in island and "component Tab:" not in island and "component Btn:" not in island
assert all((root / file).is_file() for file in ("IslandButton.qml", "IslandTab.qml", "IslandRing.qml", "BarLauncher.qml", "BarTitle.qml"))
print("ok - shared services, lazy searches, island modules, layout logic and file-watch recovery")
