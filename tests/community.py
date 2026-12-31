#!/usr/bin/env python3
import hashlib
import json
from pathlib import Path
from zipfile import ZipFile


index = json.loads(Path("community/index.json").read_text())
for entry in index["themes"]:
    path = Path(entry["file"])
    payload = path.read_bytes()
    assert len(payload) == entry["size"], f"{path}: stale size"
    assert hashlib.sha256(payload).hexdigest() == entry["sha256"], f"{path}: stale checksum"
    with ZipFile(path) as archive:
        assert archive.testzip() is None, f"{path}: invalid ZIP member"
        theme = json.loads(archive.read("theme.json"))
        assert theme.get("app") == "blvcksyxx shell", f"{path}: unexpected app identity"
        assert isinstance(theme.get("theme"), dict), f"{path}: missing theme data"
        assert theme.get("license") == entry.get("license"), f"{path}: missing license metadata"
        author = theme["theme"].get("author")
        assert author is None or author == entry.get("author"), f"{path}: author mismatch"
        if theme["license"].startswith("CC-BY"):
            assert theme.get("source", "").startswith("https://"), f"{path}: missing source URL"
print(f"ok - {len(index['themes'])} community themes match their checksums and project identity")
