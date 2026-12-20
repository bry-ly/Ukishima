pragma ComponentBehavior: Bound

import QtQuick
import "../Singletons"
import "../components"

SettingsSurface {
    id: root

    backSurface: "appcat"

    rows: [
        { item: launcherStyleRow, kind: "seg", vals: ["default", "tiles", "rail", "spotlight", "console"], get: function () { return Flags.styleLauncher; }, set: function (v) { Flags.styleLauncher = v; } },
        { item: launcherPositionRow, kind: "seg", vals: ["auto", "topLeft", "topRight", "center", "bottomLeft", "bottomCenter", "bottomRight"], get: function () { return Flags.launcherPosition; }, set: function (v) { Flags.launcherPosition = v; } },
        { item: expandRow, kind: "seg", vals: ["media", "pill"], get: function () { return Flags.expandTo; }, set: function (v) { Flags.expandTo = v; } },
        { item: mediaStyleRow, kind: "seg", vals: ["default", "rail", "sleeve", "ledger", "matrix", "title"], get: function () { return Flags.styleMedia; }, set: function (v) { Flags.styleMedia = v; } },
        { item: mixerStyleRow, kind: "seg", vals: ["default", "comb", "slats", "stipple", "weave"], get: function () { return Flags.styleMixer; }, set: function (v) { Flags.styleMixer = v; } },
        { item: sysmonStyleRow, kind: "seg", vals: ["default", "rail", "ledger", "matrix", "title"], get: function () { return Flags.styleSysmon; }, set: function (v) { Flags.styleSysmon = v; } },
        { item: scratchStyleRow, kind: "seg", vals: ["default", "cassette", "index", "console", "ash"], get: function () { return Flags.styleScratch; }, set: function (v) { Flags.styleScratch = v; } }
    ]

    title: "SURFACE STYLES"
    showBack: true

    SettingsSection {
        s: root.s
        text: "Launcher"
        topPad: 4
    }

    SettingsRow {
        id: launcherStyleRow
        surface: root
        icon: "app-window"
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
        icon: "monitor"
        name: "Launcher position"
        sub: "Morph from the pill or open at a screen anchor"
        last: true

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

    SettingsSection {
        s: root.s
        text: "Media"
    }

    SettingsRow {
        id: expandRow
        surface: root
        name: "Media card action"
        icon: "layers"
        sub: "Open the media surface or expand the full pill"

        Dropdown {
            id: expandDrop
            s: root.s
            options: [{ label: "Media", value: "media" }, { label: "Full pill", value: "pill" }]
            value: Flags.expandTo
            onChipClicked: expandDrop.open = !expandDrop.open
            onPicked: (v) => Flags.expandTo = v
        }
    }

    SettingsRow {
        id: mediaStyleRow
        surface: root
        icon: "music"
        name: "Media Player"
        last: true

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

    SettingsSection {
        s: root.s
        text: "Panels & tools"
    }

    SettingsRow {
        id: mixerStyleRow
        surface: root
        icon: "mixer"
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
        icon: "monitor"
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
        icon: "type"
        name: "Scratchpad"
        last: true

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

}
