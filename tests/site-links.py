#!/usr/bin/env python3
from html.parser import HTMLParser
from pathlib import Path
from urllib.parse import urldefrag, urlsplit
import re
import sys


class PageLinks(HTMLParser):
    def __init__(self):
        super().__init__()
        self.ids = set()
        self.refs = []

    def handle_starttag(self, tag, attrs):
        values = dict(attrs)
        if "id" in values:
            self.ids.add(values["id"])
        for attr in ("href", "src"):
            if attr in values:
                self.refs.append((attr, values[attr]))


def main():
    dist = Path("site/dist")
    pages = {}
    for path in dist.rglob("*.html"):
        page = PageLinks()
        page.feed(path.read_text(errors="replace"))
        pages[path] = page

    errors = []
    for source, page in pages.items():
        for attr, ref in page.refs:
            if ref.startswith(("https://", "http://", "mailto:", "tel:", "data:", "javascript:")):
                continue
            target, fragment = urldefrag(ref)
            url = urlsplit(target)
            if url.path.startswith("/"):
                dest = dist / url.path.lstrip("/")
            elif url.path:
                dest = source.parent / url.path
            else:
                dest = source
            if attr == "src" or url.path:
                if dest.is_dir():
                    dest /= "index.html"
                if not dest.exists():
                    errors.append((source, ref, "missing file"))
                    continue
            if fragment:
                anchor_page = dest if dest.suffix == ".html" else source
                if anchor_page in pages and fragment not in pages[anchor_page].ids:
                    errors.append((source, ref, "missing anchor"))

    markdown = [Path("README.md"), *Path("docs").rglob("*.md")]
    for source in markdown:
        for ref in re.findall(r"\]\(([^)]+)\)", source.read_text()):
            if ref.startswith(("https://", "http://", "#", "mailto:")):
                continue
            target = ref.split("#", 1)[0]
            if target and not (source.parent / target).exists():
                errors.append((source, ref, "missing Markdown target"))

    if errors:
        for source, ref, reason in errors:
            print(f"{source}: {ref}: {reason}", file=sys.stderr)
        return 1
    print(f"ok - internal links and anchors in {len(pages)} built pages")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
