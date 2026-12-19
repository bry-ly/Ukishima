pragma ComponentBehavior: Bound

import QtQuick
import "../Singletons"
import "../components"
import "../lib/waybar.js" as Waybar

SettingsSurface {
    id: root

    backSurface: "appcat"

    rows: root.visibleRows

    readonly property var allRows: [
        { item: pillRow, kind: "seg", vals: ["minimal", "classic", "system", "status", "strip", "waybar"], get: function () { return Flags.mainDisplay; }, set: function (v) { Flags.mainDisplay = v; } },
        { item: waybarStyleRow, kind: "seg", vals: ["flat", "rail", "islands", "capsule", "minimal"], get: function () { return Waybar.style(Flags.styleWaybar); }, set: function (v) { Flags.styleWaybar = v; } },
        { item: waybarHeightRow, kind: "seg", vals: ["compact", "standard", "tall"], get: function () { return Flags.waybarHeight; }, set: function (v) { Flags.waybarHeight = v; } },
        { item: waybarDensityRow, kind: "seg", vals: ["tight", "regular", "roomy"], get: function () { return Flags.waybarDensity; }, set: function (v) { Flags.waybarDensity = v; } },
        { item: waybarWorkspaceRow, kind: "seg", vals: ["auto", "numbers", "kanji"], get: function () { return Flags.waybarWorkspaceStyle; }, set: function (v) { Flags.waybarWorkspaceStyle = v; } },
        { item: waybarScrimRow, kind: "toggle", get: function () { return Flags.waybarScrim; }, set: function (v) { Flags.waybarScrim = v; } },
        { item: launcherStyleRow, kind: "seg", vals: ["default", "tiles", "rail", "spotlight", "console"], get: function () { return Flags.styleLauncher; }, set: function (v) { Flags.styleLauncher = v; } },
        { item: launcherPositionRow, kind: "seg", vals: ["auto", "topLeft", "topRight", "center", "bottomLeft", "bottomCenter", "bottomRight"], get: function () { return Flags.launcherPosition; }, set: function (v) { Flags.launcherPosition = v; } },
        { item: mediaStyleRow, kind: "seg", vals: ["default", "rail", "sleeve", "ledger", "matrix", "title"], get: function () { return Flags.styleMedia; }, set: function (v) { Flags.styleMedia = v; } },
        { item: mixerStyleRow, kind: "seg", vals: ["default", "comb", "slats", "stipple", "weave"], get: function () { return Flags.styleMixer; }, set: function (v) { Flags.styleMixer = v; } },
        { item: sysmonStyleRow, kind: "seg", vals: ["default", "rail", "ledger", "matrix", "title"], get: function () { return Flags.styleSysmon; }, set: function (v) { Flags.styleSysmon = v; } },
        { item: scratchStyleRow, kind: "seg", vals: ["default", "cassette", "index", "console", "ash"], get: function () { return Flags.styleScratch; }, set: function (v) { Flags.styleScratch = v; } },
        { item: lockStyleRow, kind: "seg", vals: ["default", "relay", "folio", "editorial", "phase", "spine", "reactive"], get: function () { return Flags.styleLock; }, set: function (v) { Flags.styleLock = v; } }
    ]

    readonly property var visibleRows: {
        void Flags.mainDisplay;
        void Flags.styleWaybar;
        const out = [];
        for (const r of root.allRows) {
            if (r.item && r.item.visible !== false)
                out.push(r);
        }
        return out;
    }

    glyph: "枠"
    title: "SURFACE STYLES"
    showBack: true

    SettingsRow {
        id: pillRow
        surface: root
        glyph: "時"
        name: "Pill display"

        Dropdown {
            id: pillDrop
            s: root.s
            options: [
                { label: "Minimal", value: "minimal" },
                { label: "Classic", value: "classic" },
                { label: "System", value: "system" },
                { label: "Status", value: "status" },
                { label: "Strip", value: "strip" },
                { label: "Waybar", value: "waybar" }
            ]
            value: Flags.mainDisplay
            onChipClicked: pillDrop.open = !pillDrop.open
            onPicked: (v) => {
                Flags.mainDisplay = v
            }
        }
    }

    SettingsRow {
        id: waybarStyleRow
        surface: root
        glyph: "帯"
        name: "Waybar style"
        sub: "Chrome variant for the waybar display"
        visible: Flags.mainDisplay === "waybar"

        Dropdown {
            id: waybarStyleDrop
            s: root.s
            options: [
                { label: "Flat", value: "flat" },
                { label: "Rail", value: "rail" },
                { label: "Islands", value: "islands" },
                { label: "Capsule", value: "capsule" },
                { label: "Minimal", value: "minimal" }
            ]
            value: Waybar.style(Flags.styleWaybar)
            onChipClicked: waybarStyleDrop.open = !waybarStyleDrop.open
            onPicked: (v) => {
                Flags.styleWaybar = v
            }
        }
    }

    SettingsRow {
        id: waybarHeightRow
        surface: root
        glyph: "高"
        name: "Waybar height"
        sub: "Height of the bar band; pill faces keep their size"
        visible: Flags.mainDisplay === "waybar"

        Dropdown {
            id: waybarHeightDrop
            s: root.s
            options: [
                { label: "Compact · 34", value: "compact" },
                { label: "Standard · 38", value: "standard" },
                { label: "Tall · 44", value: "tall" }
            ]
            value: Flags.waybarHeight
            onChipClicked: waybarHeightDrop.open = !waybarHeightDrop.open
            onPicked: (v) => {
                Flags.waybarHeight = v
            }
        }
    }

    SettingsRow {
        id: waybarDensityRow
        surface: root
        glyph: "密"
        name: "Waybar density"
        sub: "Spacing between bar modules"
        visible: Flags.mainDisplay === "waybar"

        Dropdown {
            id: waybarDensityDrop
            s: root.s
            options: [
                { label: "Tight", value: "tight" },
                { label: "Regular", value: "regular" },
                { label: "Roomy", value: "roomy" }
            ]
            value: Flags.waybarDensity
            onChipClicked: waybarDensityDrop.open = !waybarDensityDrop.open
            onPicked: (v) => {
                Flags.waybarDensity = v
            }
        }
    }

    SettingsRow {
        id: waybarWorkspaceRow
        surface: root
        glyph: "番"
        name: "Waybar workspaces"
        sub: "Workspace labels; Auto uses kanji for Rail"
        visible: Flags.mainDisplay === "waybar"

        Dropdown {
            id: waybarWorkspaceDrop
            s: root.s
            options: [
                { label: "Auto", value: "auto" },
                { label: "Numbers", value: "numbers" },
                { label: "Kanji", value: "kanji" }
            ]
            value: Flags.waybarWorkspaceStyle
            onChipClicked: waybarWorkspaceDrop.open = !waybarWorkspaceDrop.open
            onPicked: (v) => {
                Flags.waybarWorkspaceStyle = v
            }
        }
    }

    SettingsRow {
        id: waybarScrimRow
        surface: root
        glyph: "幕"
        name: "Minimal scrim"
        sub: "Soft theme-aware backdrop behind the Minimal bar"
        visible: Flags.mainDisplay === "waybar" && Waybar.style(Flags.styleWaybar) === "minimal"

        LinkToggle {
            s: root.s
            on: Flags.waybarScrim
            onToggled: Flags.waybarScrim = !Flags.waybarScrim
        }
    }

    SettingsRow {
        id: launcherStyleRow
        surface: root
        glyph: "起"
        name: "Launcher"
        sub: "Search, calculator and app layout"

        Dropdown {
            id: launcherStyleDrop
            s: root.s
            options: [
                { label: "Default", value: "default" },
                { label: "Tiles", value: "tiles" },
                { label: "Rail", value: "rail" },
                { label: "Spotlight", value: "spotlight" },
                { label: "Console", value: "console" }
            ]
            value: Flags.styleLauncher
            onChipClicked: launcherStyleDrop.open = !launcherStyleDrop.open
            onPicked: (v) => {
                Flags.styleLauncher = v
            }
        }
    }

    SettingsRow {
        id: launcherPositionRow
        surface: root
        glyph: "位"
        name: "Launcher position"
        sub: "Morph from the pill or open at a screen anchor"

        Dropdown {
            id: launcherPositionDrop
            s: root.s
            options: [
                { label: "Auto (pill)", value: "auto" },
                { label: "Top left", value: "topLeft" },
                { label: "Top right", value: "topRight" },
                { label: "Center", value: "center" },
                { label: "Bottom left", value: "bottomLeft" },
                { label: "Bottom center", value: "bottomCenter" },
                { label: "Bottom right", value: "bottomRight" }
            ]
            value: Flags.launcherPosition
            onChipClicked: launcherPositionDrop.open = !launcherPositionDrop.open
            onPicked: (v) => {
                Flags.launcherPosition = v
            }
        }
    }

    SettingsRow {
        id: mediaStyleRow
        surface: root
        glyph: "媒"
        name: "Media Player"

        Dropdown {
            id: mediaStyleDrop
            s: root.s
            options: [
                { label: "Default", value: "default" },
                { label: "Rail", value: "rail" },
                { label: "Sleeve", value: "sleeve" },
                { label: "Ledger", value: "ledger" },
                { label: "Matrix", value: "matrix" },
                { label: "Title", value: "title" }
            ]
            value: Flags.styleMedia
            onChipClicked: mediaStyleDrop.open = !mediaStyleDrop.open
            onPicked: (v) => {
                Flags.styleMedia = v
            }
        }
    }

    SettingsRow {
        id: mixerStyleRow
        surface: root
        glyph: "調"
        name: "Mixer"

        Dropdown {
            id: mixerStyleDrop
            s: root.s
            options: [
                { label: "Default", value: "default" },
                { label: "Comb", value: "comb" },
                { label: "Slats", value: "slats" },
                { label: "Stipple", value: "stipple" },
                { label: "Weave", value: "weave" }
            ]
            value: Flags.styleMixer
            onChipClicked: mixerStyleDrop.open = !mixerStyleDrop.open
            onPicked: (v) => {
                Flags.styleMixer = v
            }
        }
    }

    SettingsRow {
        id: sysmonStyleRow
        surface: root
        glyph: "系"
        name: "System Monitor"

        Dropdown {
            id: sysmonStyleDrop
            s: root.s
            options: [
                { label: "Default", value: "default" },
                { label: "Rail", value: "rail" },
                { label: "Ledger", value: "ledger" },
                { label: "Matrix", value: "matrix" },
                { label: "Title", value: "title" }
            ]
            value: Flags.styleSysmon
            onChipClicked: sysmonStyleDrop.open = !sysmonStyleDrop.open
            onPicked: (v) => {
                Flags.styleSysmon = v
            }
        }
    }

    SettingsRow {
        id: scratchStyleRow
        surface: root
        glyph: "記"
        name: "Scratchpad"

        Dropdown {
            id: scratchStyleDrop
            s: root.s
            options: [
                { label: "Default", value: "default" },
                { label: "Cassette", value: "cassette" },
                { label: "Index", value: "index" },
                { label: "Console", value: "console" },
                { label: "Ash", value: "ash" }
            ]
            value: Flags.styleScratch
            onChipClicked: scratchStyleDrop.open = !scratchStyleDrop.open
            onPicked: (v) => {
                Flags.styleScratch = v
            }
        }
    }

    SettingsRow {
        id: lockStyleRow
        surface: root
        glyph: "錠"
        name: "Lock Screen"
        last: true

        Dropdown {
            id: lockStyleDrop
            s: root.s
            options: [
                { label: "Default", value: "default" },
                { label: "Relay", value: "relay" },
                { label: "Folio", value: "folio" },
                { label: "Editorial", value: "editorial" },
                { label: "Phase", value: "phase" },
                { label: "Spine", value: "spine" },
                { label: "Reactive", value: "reactive" }
            ]
            value: Flags.styleLock
            onChipClicked: lockStyleDrop.open = !lockStyleDrop.open
            onPicked: (v) => {
                Flags.styleLock = v
            }
        }
    }

}
