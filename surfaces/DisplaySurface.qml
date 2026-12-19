pragma ComponentBehavior: Bound

import QtQuick
import "../Singletons"
import "../components"
import "../lib/waybar.js" as Waybar

SettingsSurface {
    id: root

    backSurface: "appearance"

    readonly property var allRows: [
        { item: pillRow, kind: "seg", vals: ["minimal", "classic", "system", "status", "strip", "waybar"], get: function () { return Flags.mainDisplay; }, set: function (v) { Flags.mainDisplay = v; } },
        { item: waybarStyleRow, kind: "seg", vals: ["flat", "rail", "islands", "capsule", "minimal"], get: function () { return Waybar.style(Flags.styleWaybar); }, set: function (v) { Flags.styleWaybar = v; } },
        { item: waybarHeightRow, kind: "seg", vals: ["compact", "standard", "tall"], get: function () { return Flags.waybarHeight; }, set: function (v) { Flags.waybarHeight = v; } },
        { item: waybarDensityRow, kind: "seg", vals: ["tight", "regular", "roomy"], get: function () { return Flags.waybarDensity; }, set: function (v) { Flags.waybarDensity = v; } },
        { item: waybarWorkspaceRow, kind: "seg", vals: ["auto", "numbers", "kanji"], get: function () { return Flags.waybarWorkspaceStyle; }, set: function (v) { Flags.waybarWorkspaceStyle = v; } },
        { item: waybarScrimRow, kind: "toggle", get: function () { return Flags.waybarScrim; }, set: function (v) { Flags.waybarScrim = v; } },
        { item: autoHideRow, kind: "toggle", get: function () { return Flags.autoHide; }, set: function (v) { Flags.autoHide = v; } },
        { item: gapRow, kind: "seg", vals: [0.25, 0.5, 1, 1.5], get: function () { return Flags.appGap; }, set: function (v) { Flags.appGap = v; } },
        { item: timeRow, kind: "seg", vals: [false, true], get: function () { return Flags.time12h; }, set: function (v) { Flags.time12h = v; } },
        { item: secRow, kind: "toggle", get: function () { return Flags.clockSeconds; }, set: function (v) { Flags.clockSeconds = v; } },
        { item: clockIconRow, kind: "toggle", get: function () { return Flags.clockIcon; }, set: function (v) { Flags.clockIcon = v; } },
        { item: batteryRow, kind: "toggle", get: function () { return Flags.batteryPercent; }, set: function (v) { Flags.batteryPercent = v; } },
        { item: vizRow, kind: "toggle", get: function () { return Flags.musicViz; }, set: function (v) { Flags.musicViz = v; } },
        { item: recordStatusRow, kind: "seg", vals: ["timer", "dot"], get: function () { return Flags.recordStatus; }, set: function (v) { Flags.recordStatus = v; } },
        { item: modulesTile, kind: "nav", surface: "modules" }
    ]

    readonly property var visibleRows: {
        void Flags.mainDisplay;
        void Flags.styleWaybar;
        void Flags.showGlyphs;
        void Flags.autoHide;
        const out = [];
        for (const r of root.allRows) {
            if (r.item && r.item.visible !== false)
                out.push(r);
        }
        return out;
    }

    rows: root.visibleRows

    glyph: "帯"
    title: "BAR & PILL"
    showBack: true

    SettingsSection {
        s: root.s
        text: "Top bar"
        topPad: 4
    }

    SettingsRow {
        id: pillRow
        surface: root
        glyph: "時"
        name: "Pill display"
        sub: "Face for the top bar: pill, strip or Waybar"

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
        sub: "Chrome variant for the Waybar display"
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

    SettingsSection {
        s: root.s
        text: "Layout"
    }

    SettingsRow {
        id: autoHideRow
        surface: root
        name: "Auto-hide"
        icon: "eye-off"
        sub: "Hide the bar until the pointer reaches the top edge"

        LinkToggle {
            s: root.s
            on: Flags.autoHide
            onToggled: Flags.autoHide = !Flags.autoHide
        }
    }

    SettingsRow {
        id: gapRow
        surface: root
        name: "Window gap"
        icon: "monitor"
        sub: "Space kept between the bar and tiled windows"
        visible: !Flags.autoHide

        Dropdown {
            id: gapDrop
            s: root.s
            options: [{ label: "25%", value: 0.25 }, { label: "50%", value: 0.5 }, { label: "100%", value: 1 }, { label: "150%", value: 1.5 }]
            value: Flags.appGap
            onChipClicked: gapDrop.open = !gapDrop.open
            onPicked: (v) => Flags.appGap = v
        }
    }

    SettingsSection {
        s: root.s
        text: "Clock & indicators"
    }

    SettingsRow {
        id: timeRow
        surface: root
        name: "Time format"
        icon: "clock"

        Dropdown {
            id: timeDrop
            s: root.s
            options: [{ label: "24H", value: false }, { label: "12H", value: true }]
            value: Flags.time12h
            onChipClicked: timeDrop.open = !timeDrop.open
            onPicked: (v) => Flags.time12h = v
        }
    }

    SettingsRow {
        id: secRow
        surface: root
        name: "Clock seconds"
        icon: "stopwatch"

        LinkToggle {
            s: root.s
            on: Flags.clockSeconds
            onToggled: Flags.clockSeconds = !Flags.clockSeconds
        }
    }

    SettingsRow {
        id: clockIconRow
        surface: root
        name: "Clock icon"
        icon: "clock"
        sub: "Icon left of the time"
        visible: !Flags.showGlyphs

        LinkToggle {
            s: root.s
            on: Flags.clockIcon
            onToggled: Flags.clockIcon = !Flags.clockIcon
        }
    }

    SettingsRow {
        id: batteryRow
        surface: root
        name: "Battery percentage"
        icon: "bolt"
        sub: "Draw the charge number inside the battery"

        LinkToggle {
            s: root.s
            on: Flags.batteryPercent
            onToggled: Flags.batteryPercent = !Flags.batteryPercent
        }
    }

    SettingsRow {
        id: vizRow
        surface: root
        name: "Music visualizer"
        icon: "music"

        LinkToggle {
            s: root.s
            on: Flags.musicViz
            onToggled: Flags.musicViz = !Flags.musicViz
        }
    }

    SettingsRow {
        id: recordStatusRow
        surface: root
        name: "Recording badge"
        icon: "video"
        sub: "Dot with elapsed time, or dot only"

        Dropdown {
            id: recordStatusDrop
            s: root.s
            options: [{ label: "Dot + timer", value: "timer" }, { label: "Dot only", value: "dot" }]
            value: Flags.recordStatus
            onChipClicked: recordStatusDrop.open = !recordStatusDrop.open
            onPicked: (v) => Flags.recordStatus = v
        }
    }

    SettingsSection {
        s: root.s
        text: "Visibility"
    }

    SettingsRow {
        id: modulesTile
        surface: root
        glyph: "器"
        name: "Modules"
        sub: Flags.mainDisplay === "waybar"
            ? "Choose what appears in the pill hover row and Waybar"
            : "Choose what appears in the pill hover row"
        last: true

        chevron: true
    }

}
