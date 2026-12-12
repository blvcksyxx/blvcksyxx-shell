#!/usr/bin/env python3
"""Add a theme someone sent in (an issue with a -for-github.zip) to Explore.

    python3 community/add-theme.py FILE.zip ID "Name" "Author" "A line about it" tag,tag LICENSE [source-url]

It checks the file is a theme (theme.json, a picture as wallpaper, not too big), copies it to themes/ID.dstheme,
makes previews/ID.jpg (960x540) from its wallpaper and writes its entry with sha256 and size into index.json.
Then look at the preview, commit and push: Settings > Appearance > Explore shows it within six hours.
Needs ImageMagick (magick or convert) for the preview.
"""
import hashlib
import io
import json
import os
import re
import shutil
import subprocess
import sys
import tempfile
from urllib.parse import urlparse
import zipfile

HERE = os.path.dirname(os.path.abspath(__file__))
MAX_FILE = 60 * 1024 * 1024


def die(m):
    sys.exit("add-theme: " + m)


def main(a):
    if len(a) < 7:
        print(__doc__)
        sys.exit(2)
    src, tid, name, author, desc = a[:5]
    tags = [t.strip() for t in (a[5] if len(a) > 5 else "").split(",") if t.strip()][:4]
    license_id = a[6]
    source = a[7] if len(a) > 7 else ""
    licenses = {"MIT", "CC0-1.0", "CC-BY-4.0", "CC-BY-SA-4.0"}
    if license_id not in licenses:
        die("license must be MIT, CC0-1.0, CC-BY-4.0 or CC-BY-SA-4.0")
    if license_id.startswith("CC-BY"):
        parsed = urlparse(source)
        if parsed.scheme != "https" or not parsed.netloc:
            die("CC-BY artwork needs its HTTPS source URL")
    if not re.match(r"^[a-z0-9][a-z0-9-]{1,30}$", tid):
        die("ID: small letters, numbers and - (like lake-maggiore)")
    if not os.path.isfile(src) or os.path.getsize(src) > MAX_FILE:
        die("not a file, or bigger than 60 MB: " + src)
    try:
        z = zipfile.ZipFile(src)
    except zipfile.BadZipFile:
        die("not a .dstheme / zip file")
    with z:
        names = z.namelist()
        if "theme.json" not in names or sum(i.file_size for i in z.infolist()) > MAX_FILE:
            die("theme.json is missing, or the file unpacks too big")
        doc = json.loads(z.read("theme.json").decode("utf-8"))
        if not isinstance(doc, dict) or not isinstance(doc.get("theme"), dict):
            die("theme.json has no theme in it")
        wn = doc.get("wallpaper")
        if not (isinstance(wn, str) and wn in names and re.match(r"^wallpaper\.(jpg|jpeg|png|webp)$", wn)):
            die("no picture wallpaper in it (a live/video wallpaper is not taken by Explore: ask for a still one)")
        wall = z.read(wn)
    doc["license"] = license_id
    doc["theme"]["author"] = author[:40]
    if source:
        doc["source"] = source
    index_f = os.path.join(HERE, "index.json")
    idx = json.load(open(index_f))
    if any(t.get("id") == tid for t in idx.get("themes", [])):
        die("an entry with this ID is already in index.json")
    os.makedirs(os.path.join(HERE, "themes"), exist_ok=True)
    os.makedirs(os.path.join(HERE, "previews"), exist_ok=True)
    out = os.path.join(HERE, "themes", tid + ".dstheme")
    temporary = out + ".tmp"
    with zipfile.ZipFile(src, "r") as source_archive, zipfile.ZipFile(temporary, "w") as output_archive:
        for info in source_archive.infolist():
            content = source_archive.read(info.filename)
            if info.filename == "theme.json":
                content = (json.dumps(doc, indent=1, ensure_ascii=False) + "\n").encode("utf-8")
            output_archive.writestr(info, content)
    os.replace(temporary, out)
    data = open(out, "rb").read()
    prev = os.path.join(HERE, "previews", tid + ".jpg")
    im = shutil.which("magick") or shutil.which("convert")
    if not im:
        die("ImageMagick is needed for the preview (magick or convert)")
    with tempfile.NamedTemporaryFile(suffix=os.path.splitext(wn)[1]) as tf:
        tf.write(wall)
        tf.flush()
        subprocess.run([im, tf.name + "[0]", "-resize", "960x540^", "-gravity", "center", "-extent", "960x540",
                        "-quality", "82", prev], check=True)
    t = doc["theme"]
    pv = t.get("preview") if isinstance(t.get("preview"), list) else []
    colors = [c for c in pv if isinstance(c, str) and re.match(r"^#[0-9a-fA-F]{6}$", c)][:3] or ["#101114", "#a0c0ff", "#ffffff"]
    idx.setdefault("themes", []).append({
        "id": tid, "name": name[:40], "author": author[:40], "desc": desc[:120], "tags": tags, "colors": colors,
        "preview": "community/previews/%s.jpg" % tid, "file": "community/themes/%s.dstheme" % tid,
        "sha256": hashlib.sha256(data).hexdigest(), "size": len(data), "license": license_id,
        **({"source": source} if source else {})})
    from datetime import date
    idx["updated"] = date.today().isoformat()
    with open(index_f + ".tmp", "w") as f:
        json.dump(idx, f, indent=1)
        f.write("\n")
    os.replace(index_f + ".tmp", index_f)
    print("added %s: %s, %s (look at it, then commit and push)" % (tid, out, prev))


if __name__ == "__main__":
    main(sys.argv[1:])
