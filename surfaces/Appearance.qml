pragma ComponentBehavior: Bound

import QtQuick
import "../Singletons"
import "../components"

SettingsSurface {
    id: root

    backSurface: ""

    rows: [
        { item: barTile, kind: "nav", surface: "display" },
        { item: dockTile, kind: "nav", surface: "dock" },
        { item: appearTile, kind: "nav", surface: "appcat" },
        { item: ifaceTile, kind: "nav", surface: "interface" },
        { item: lockTile, kind: "nav", surface: "locksettings" },
        { item: systemTile, kind: "nav", surface: "systemtools" },
        { item: profileTile, kind: "nav", surface: "profile" },
        { item: updateTile, kind: "nav", surface: "update" }
    ]

    glyph: "相"
    title: "SETTINGS"
    showBack: false

    SettingsSection {
        s: root.s
        text: "Shell"
        topPad: 4
    }

    SettingsRow {
        id: barTile
        surface: root
        glyph: "帯"
        name: "Bar & Pill"
        sub: "Top bar face, clock, indicators, modules and gaps"

        chevron: true
    }

    SettingsRow {
        id: dockTile
        surface: root
        glyph: "泊"
        name: "Dock"
        sub: "Layout, appearance, pinned apps and motion"
        last: true

        chevron: true
    }

    SettingsSection {
        s: root.s
        text: "Customize"
    }

    SettingsRow {
        id: appearTile
        surface: root
        glyph: "相"
        name: "Appearance"
        sub: "Theme, accent, glass, typography, wallpaper and surface styles"
        last: true

        chevron: true
    }

    SettingsSection {
        s: root.s
        text: "System UI"
    }

    SettingsRow {
        id: ifaceTile
        surface: root
        glyph: "面"
        name: "Interface"
        sub: "Scale, motion, dock toggle, OSD feedback and controls"

        chevron: true
    }

    SettingsRow {
        id: lockTile
        surface: root
        glyph: "錠"
        name: "Lock screen"
        sub: "Method, backdrop, avatar, style and indicators"
        last: true

        chevron: true
    }

    SettingsSection {
        s: root.s
        text: "System"
    }

    SettingsRow {
        id: systemTile
        surface: root
        glyph: "設"
        name: "System tools"
        sub: "Default applications and pointer cursor theme"

        chevron: true
    }

    SettingsRow {
        id: profileTile
        surface: root
        glyph: "我"
        name: "System info"
        sub: "Distribution, hardware and session overview"

        chevron: true
    }

    SettingsRow {
        id: updateTile
        surface: root
        glyph: "更"
        name: "Updates & dependencies"
        sub: "Check for updates and verify installed tools"
        last: true

        chevron: true
    }

}
