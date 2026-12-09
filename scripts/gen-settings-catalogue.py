#!/usr/bin/env python3
"""Regenerate the entries in Singletons/SettingsCatalogue.qml.

The settings pages are Loaders: their rows do not exist until a page is shown,
so the window's search cannot discover them by walking loaded items. This
script reads each page's literal `label: "..."` row labels and rewrites the
catalogue's entries array. Rows whose label is computed at runtime are skipped;
the page keyword search still finds their page.

Run from the repository root:  python3 scripts/gen-settings-catalogue.py
"""
import pathlib
import re

PAGES = {
    "BarIslandPage.qml": ("barIsland", "Bar & Island"),
    "AppearancePage.qml": ("appearance", "Appearance"),
    "MotionPage.qml": ("motion", "Motion"),
    "InterfacePage.qml": ("interface", "Interface"),
    "LockPage.qml": ("lock", "Lock Screen"),
    "DockPage.qml": ("dock", "Dock"),
    "SystemPage.qml": ("systemSettings", "System"),
    "ProfilePage.qml": ("profileDetails", "Profile"),
}

ROOT = pathlib.Path(__file__).resolve().parent.parent
CATALOGUE = ROOT / "Singletons" / "SettingsCatalogue.qml"


def escape(value):
    return value.replace("\\", "\\\\").replace('"', '\\"')


def main():
    entries = []
    for name, (page, category) in PAGES.items():
        for line in (ROOT / "components" / "settings" / name).read_text().splitlines():
            match = re.match(r'^\s*label:\s*"([^"]*)"', line)
            if match and match.group(1):
                entries.append((match.group(1), page, category))

    text = CATALOGUE.read_text()
    start = text.index("    readonly property var entries: [")
    end = text.index("\n    ]", start) + len("\n    ]")
    lines = ["    readonly property var entries: ["]
    for index, (label, page, category) in enumerate(entries):
        comma = "," if index < len(entries) - 1 else ""
        lines.append(
            f'        {{ label: "{escape(label)}", page: "{page}", category: "{escape(category)}" }}{comma}')
    lines.append("    ]")
    CATALOGUE.write_text(text[:start] + "\n".join(lines) + text[end:])
    print(f"wrote {len(entries)} entries to {CATALOGUE.relative_to(ROOT)}")


if __name__ == "__main__":
    main()
