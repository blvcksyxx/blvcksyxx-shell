#!/usr/bin/env python3
from pathlib import Path

root = Path(__file__).resolve().parents[1]
read = lambda name: (root / name).read_text()
styles = ("atom", "orbit", "horizon", "poster", "stage", "recap")
lock = read("bin/rice-lock")
view = read("quickshell/rice-lockscreen/LockView.qml")
settings = read("quickshell/rice-settings/IdlePage.qml")
for style in styles:
    assert f'"{style}"' in lock, style
    assert f'"{style}"' in view, style
    assert f'value: "{style}"' in settings, style
    assert (root / f"quickshell/rice-lockscreen/Scene{style.title()}.qml").is_file(), style
assert (root / "quickshell/rice-lockscreen/LockDepth.qml").is_file()
assert "PageSlot { nav: win; idx: 47" in read("quickshell/rice-settings/shell.qml")
assert (root / "bin/rice-boot").is_file()
assert (root / "quickshell/rice-desktop/SolarWidget.qml").is_file()
assert (root / "quickshell/rice-desktop/CradleWidget.qml").is_file()
assert '"solar", "cradle"' in read("bin/desktop-set")
assert (root / "sddm/blvcksyxx-shell/horizon.frag.qsb").is_file()
assert "-name '*.qsb'" in read("bin/rice-sddm")
print("scene and widget integration: ok")
