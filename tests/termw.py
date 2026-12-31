#!/usr/bin/env python3
import importlib.machinery
import importlib.util
import json
import os
from pathlib import Path
import subprocess
import sys
import tempfile

root = Path(__file__).resolve().parents[1]
sys.dont_write_bytecode = True
loader = importlib.machinery.SourceFileLoader("termw", str(root / "bin/rice-termw"))
module = importlib.util.module_from_spec(importlib.util.spec_from_loader("termw", loader))
loader.exec_module(module)


def screen(text, cols=20, rows=5):
    terminal = module.Term(cols, rows)
    terminal.feed(text)
    return terminal


def lines(terminal):
    return ["".join(row[0]).rstrip() for row in terminal.buf]


assert lines(screen("hello\r\nworld"))[:2] == ["hello", "world"]
assert lines(screen("0123456789" * 3))[:2] == ["01234567890123456789", "0123456789"]
assert "&lt;b&gt;&amp;" in screen("<b>&").row(0)["t"]
assert "#010203" in screen("\x1b[38;2;1;2;3mA").row(0)["t"]

terminal = screen("main\x1b[?1049h\x1b[2J\x1b[Hsecond")
assert lines(terminal)[0] == "second"
terminal.feed("\x1b[?1049l")
assert lines(terminal)[0] == "main"

home = tempfile.mkdtemp(prefix="shell-termw-")
env = dict(os.environ, HOME=home)
command = [sys.executable, str(root / "bin/desktop-set")]
state = json.loads(subprocess.run(command + ["state"], env=env, capture_output=True, text=True, check=True).stdout)
assert state["widgets"]["terminal"] == {"enabled": False}
subprocess.run(command + ["widget", "terminal", "on"], env=env, capture_output=True, text=True, check=True)
state = json.loads(subprocess.run(command + ["state"], env=env, capture_output=True, text=True, check=True).stdout)
assert state["widgets"]["terminal"]["enabled"] is True

print("terminal renderer: ok")
