#!/usr/bin/env python3
import importlib.machinery
import importlib.util
import json
import os
import tempfile
from pathlib import Path

root = Path(__file__).resolve().parents[1]
home = Path(tempfile.mkdtemp(prefix="walls-home-"))
os.environ["HOME"] = str(home)
spec = importlib.util.spec_from_loader("walls", importlib.machinery.SourceFileLoader("walls", str(root / "bin/rice-walls")))
mod = importlib.util.module_from_spec(spec)
spec.loader.exec_module(mod)

assert mod.load()["login_random"] is False
mod.CONF = str(home / ".config/rice/wallpapers.json")
Path(mod.CONF).parent.mkdir(parents=True, exist_ok=True)
Path(mod.CONF).write_text(json.dumps({"login_random": True, "folders": ["/tmp/walls"]}))
state = mod.load()
assert state["login_random"] is False
assert state["folders"] == ["/tmp/walls"]
assert json.loads(Path(mod.CONF).read_text())["wallpaper_login_random_v2"] is True
state["login_random"] = True
mod.save(state)
assert mod.load()["login_random"] is True
print("wallpaper migration: ok")
