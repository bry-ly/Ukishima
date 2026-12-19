pragma ComponentBehavior: Bound

import QtQuick
import "../Singletons"
import "../components"

SettingsSurface {
    id: root

    backSurface: "appearance"

    rows: [
        { item: themeTile, kind: "nav", surface: "theme" },
        { item: accentTile, kind: "nav", surface: "accent" },
        { item: glassTile, kind: "nav", surface: "glass" },
        { item: fontTile, kind: "nav", surface: "typography" },
        { item: wallpaperTile, kind: "nav", surface: "wallpapersettings" },
        { item: stylesTile, kind: "nav", surface: "surfacestyles" }
    ]

    glyph: "相"
    title: "APPEARANCE"
    showBack: true

    SettingsSection {
        s: root.s
        text: "Color & material"
        topPad: 4
    }

    SettingsRow {
        id: themeTile
        surface: root
        glyph: "色"
        name: "Theme"
        sub: "Light, dark, dynamic or manual palette · OLED"

        chevron: true
    }

    SettingsRow {
        id: accentTile
        surface: root
        glyph: "彩"
        name: "Accent"
        sub: "Override the warm accent colour"

        chevron: true
    }

    SettingsRow {
        id: glassTile
        surface: root
        glyph: "玻"
        name: "Glass"
        sub: "Pill and Waybar material, opacity and contrast"
        last: true

        chevron: true
    }

    SettingsSection {
        s: root.s
        text: "Typography"
    }

    SettingsRow {
        id: fontTile
        surface: root
        glyph: "字"
        name: "Typography"
        sub: "UI font family, text colour and Japanese glyphs"
        last: true

        chevron: true
    }

    SettingsSection {
        s: root.s
        text: "Background"
    }

    SettingsRow {
        id: wallpaperTile
        surface: root
        glyph: "壁"
        name: "Wallpaper"
        sub: "Library folder, fit, transition and live playback FPS"
        last: true

        chevron: true
    }

    SettingsSection {
        s: root.s
        text: "Surfaces"
    }

    SettingsRow {
        id: stylesTile
        surface: root
        glyph: "枠"
        name: "Surface styles"
        sub: "Launcher layout, media action and panel variants"
        last: true

        chevron: true
    }

}
