#!/usr/bin/env python3
import json
import re
from pathlib import Path

root = Path(__file__).resolve().parents[1]
data_dir = root / "quickshell/rice-settings/i18n"
qml = (root / "quickshell/rice-settings/I18n.qml").read_text()
data_qml = (root / "quickshell/rice-settings/I18nData.qml").read_text()
codes = re.findall(r'\["([a-z]{2}(?:-[A-Z]{2})?)",', qml)
expected = set(codes) - {"en"}
files = {path.stem for path in data_dir.glob("*.json")}
assert files == expected, f"locale files differ from Settings languages: {files ^ expected}"

total = 0
for path in sorted(data_dir.glob("*.json")):
    table = json.loads(path.read_text())
    assert isinstance(table, dict) and table, f"empty locale: {path.name}"
    assert all(isinstance(key, str) and isinstance(value, str) for key, value in table.items()), path.name
    total += len(table)

assert "Quickshell.shellPath(\"i18n/\" + data.activeLanguage + \".json\")" in data_qml
assert "loadedLanguage === activeLanguage" in data_qml
assert "readonly property var table: I18nData.d[lang] || ({})" in qml

def literals(call):
    pattern = re.compile(re.escape(call) + r'\(\s*"((?:\\.|[^"\\])*)"')
    values = set()
    for path in (root / "quickshell").rglob("*.qml"):
        for raw in pattern.findall(path.read_text(errors="ignore")):
            values.add(json.loads('"' + raw + '"'))
    return values

settings_ru = json.loads((data_dir / "ru.json").read_text())
desktop_ru = json.loads((root / "quickshell/rice-desktop/lang/ru.json").read_text())
assert literals("I18n.t") <= settings_ru.keys(), "Russian Settings strings are incomplete"
assert literals("Tr.t") <= desktop_ru.keys(), "Russian desktop strings are incomplete"
print(f"ok - {len(files)} locale files, {total} translations, active locale loaded on demand")
