#!/usr/bin/env python3
import importlib.util
import json
import os
from pathlib import Path
import tempfile
import zipfile


root = Path(__file__).resolve().parents[1]
spec = importlib.util.spec_from_file_location("add_theme", root / "community/add-theme.py")
add_theme = importlib.util.module_from_spec(spec)
spec.loader.exec_module(add_theme)

with tempfile.TemporaryDirectory(prefix="community-add-theme-") as temporary:
    temp = Path(temporary)
    add_theme.HERE = str(temp)
    (temp / "themes").mkdir()
    (temp / "previews").mkdir()
    (temp / "index.json").write_text('{"themes": []}\n')

    fake_image_tool = temp / "magick"
    fake_image_tool.write_text("#!/usr/bin/env python3\nimport pathlib,sys\npathlib.Path(sys.argv[-1]).write_bytes(b'preview')\n")
    fake_image_tool.chmod(0o755)
    os.environ["PATH"] = str(temp) + os.pathsep + os.environ["PATH"]

    source = temp / "incoming.zip"
    with zipfile.ZipFile(source, "w") as archive:
        archive.writestr("wallpaper.jpg", b"wallpaper")
        archive.writestr("theme.json", json.dumps({"app": "blvcksyxx shell", "wallpaper": "wallpaper.jpg", "theme": {"preview": ["#101114"]}}))

    try:
        add_theme.main([str(source), "sample", "Sample", "Creator", "A test theme", "test", "CC-BY-4.0"])
    except SystemExit as error:
        assert "HTTPS source URL" in str(error)
    else:
        raise AssertionError("CC-BY theme without a source URL was accepted")

    add_theme.main([str(source), "sample", "Sample", "Creator", "A test theme", "test", "CC-BY-4.0", "https://example.org/art"])
    entry = json.loads((temp / "index.json").read_text())["themes"][0]
    with zipfile.ZipFile(temp / entry["file"].removeprefix("community/")) as archive:
        theme = json.loads(archive.read("theme.json"))
    assert entry["license"] == theme["license"] == "CC-BY-4.0"
    assert entry["source"] == theme["source"] == "https://example.org/art"
    assert theme["theme"]["author"] == "Creator"
    print("ok - community theme intake records license and attribution")
