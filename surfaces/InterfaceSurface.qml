pragma ComponentBehavior: Bound

import QtQuick
import "../Singletons"
import "../components"

SettingsSurface {
    id: root

    backSurface: "appearance"

    rows: [
        { item: scaleRow, kind: "seg", vals: [0.9, 1.0, 1.1, 1.25], get: function () { return Flags.uiScale; }, set: function (v) { Flags.uiScale = v; } },
        { item: motionStyleRow, kind: "seg", vals: ["standard", "snap", "float", "bounce"], get: function () { return Flags.motionStyle; }, set: function (v) { Flags.motionStyle = v; } },
        { item: motionRow, kind: "toggle", get: function () { return Flags.reduceMotion; }, set: function (v) { Flags.reduceMotion = v; } },
        { item: autoHideRow, kind: "toggle", get: function () { return Flags.autoHide; }, set: function (v) { Flags.autoHide = v; } },
        { item: saverRow, kind: "toggle", get: function () { return Flags.memorySaver; }, set: function (v) { Flags.memorySaver = v; } },
        { item: osdRow, kind: "seg", vals: ["top", "bottom", "topRight", "bottomRight"], get: function () { return Flags.osdPosition; }, set: function (v) { Flags.osdPosition = v; } },
        { item: workspaceOsdRow, kind: "seg", vals: ["auto", "always", "off"], get: function () { return Flags.workspaceOsd; }, set: function (v) { Flags.workspaceOsd = v; } },
        { item: recordStatusRow, kind: "seg", vals: ["timer", "dot"], get: function () { return Flags.recordStatus; }, set: function (v) { Flags.recordStatus = v; } },
        { item: keybindsRow, kind: "nav", surface: "keybinds" },
        { item: clickRow, kind: "nav", surface: "rightclick" }
    ]

    glyph: "面"
    title: "INTERFACE"
    showBack: true

    SettingsRow {
        id: scaleRow
        surface: root
        name: "UI scale"
        icon: "scaling"

        Dropdown {
            id: scaleDrop
            s: root.s
            options: [{ label: "90%", value: 0.9 }, { label: "100%", value: 1.0 }, { label: "110%", value: 1.1 }, { label: "125%", value: 1.25 }]
            value: Flags.uiScale
            onChipClicked: scaleDrop.open = !scaleDrop.open
            onPicked: (v) => Flags.uiScale = v
        }
    }

    SettingsRow {
        id: motionStyleRow
        surface: root
        name: "Motion"
        icon: "sparkles"

        Dropdown {
            id: motionStyleDrop
            s: root.s
            options: [{ label: "Standard", value: "standard" }, { label: "Snap", value: "snap" }, { label: "Float", value: "float" }, { label: "Bounce", value: "bounce" }]
            value: Flags.motionStyle
            onChipClicked: motionStyleDrop.open = !motionStyleDrop.open
            onPicked: (v) => Flags.motionStyle = v
        }
    }

    SettingsRow {
        id: motionRow
        surface: root
        name: "Reduce motion"
        icon: "waves"

        LinkToggle {
            s: root.s
            on: Flags.reduceMotion
            onToggled: Flags.reduceMotion = !Flags.reduceMotion
        }
    }

    SettingsRow {
        id: autoHideRow
        surface: root
        name: "Auto hide"
        icon: "eye-off"

        LinkToggle {
            s: root.s
            on: Flags.autoHide
            onToggled: Flags.autoHide = !Flags.autoHide
        }
    }

    SettingsRow {
        id: saverRow
        surface: root
        name: "Memory saver"
        icon: "stopwatch"

        LinkToggle {
            s: root.s
            on: Flags.memorySaver
            onToggled: Flags.memorySaver = !Flags.memorySaver
        }
    }

    SettingsRow {
        id: osdRow
        surface: root
        name: "OSD position"
        icon: "scaling"

        Dropdown {
            id: osdDrop
            s: root.s
            options: [{ label: "Top", value: "top" }, { label: "Bottom", value: "bottom" }, { label: "Top right", value: "topRight" }, { label: "Bottom right", value: "bottomRight" }]
            value: Flags.osdPosition
            onChipClicked: osdDrop.open = !osdDrop.open
            onPicked: (v) => Flags.osdPosition = v
        }
    }

    SettingsRow {
        id: workspaceOsdRow
        surface: root
        name: "Workspace OSD"
        icon: "layers"
        sub: "Flash the workspace capsule on switch"

        Dropdown {
            id: workspaceOsdDrop
            s: root.s
            options: [
                { label: "Auto", value: "auto" },
                { label: "Always", value: "always" },
                { label: "Off", value: "off" }
            ]
            value: Flags.workspaceOsd
            onChipClicked: workspaceOsdDrop.open = !workspaceOsdDrop.open
            onPicked: (v) => Flags.workspaceOsd = v
        }
    }

    SettingsRow {
        id: recordStatusRow
        surface: root
        name: "Recording status"
        sub: "Dot only, or dot with elapsed time"
        icon: "video"

        Dropdown {
            id: recordStatusDrop
            s: root.s
            options: [{ label: "Dot + timer", value: "timer" }, { label: "Dot only", value: "dot" }]
            value: Flags.recordStatus
            onChipClicked: recordStatusDrop.open = !recordStatusDrop.open
            onPicked: (v) => Flags.recordStatus = v
        }
    }

    SettingsRow {
        id: keybindsRow
        surface: root
        name: "Keybindings"
        sub: "Searchable cheatsheet of compositor shortcuts"
        icon: "keyboard"
        chevron: true
    }

    SettingsRow {
        id: clickRow
        surface: root
        name: "Right-click"
        sub: "Pill · media · timer · two more"
        icon: "cursor"
        last: true

        chevron: true
    }

}
