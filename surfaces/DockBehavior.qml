pragma ComponentBehavior: Bound

import QtQuick
import "../Singletons"
import "../components"

DockPanel {
    id: root

    backSurface: "dockSettings"
    implicitHeight: col.implicitHeight + (root.padTop + root.padBottom) * root.s

    rows: [
        { item: autoHideRow, kind: "toggle", get: function () { return Flags.dockAutoHide; }, set: function (v) { Flags.dockAutoHide = v; } },
        { item: scaleRow, kind: "seg", vals: [0.9, 1.0, 1.1, 1.25], get: function () { return Flags.dockUiScale; }, set: function (v) { Flags.dockUiScale = v; } },
        { item: gapRow, kind: "seg", vals: [0.25, 0.5, 1.0, 1.5], get: function () { return Flags.dockGap; }, set: function (v) { Flags.dockGap = v; } },
        { item: minimalRow, kind: "toggle", get: function () { return Flags.dockMinimal; }, set: function (v) { Flags.dockMinimal = v; } },
        { item: positionRow, kind: "seg", vals: ["center", "aboveDock", "topLeft", "topRight", "bottomLeft", "bottomRight"], get: function () { return Flags.dockLauncherPosition; }, set: function (v) { Flags.dockLauncherPosition = v; } },
        { item: motionRow, kind: "seg", vals: ["standard", "snap", "float", "bounce"], get: function () { return Flags.dockMotionStyle; }, set: function (v) { Flags.dockMotionStyle = v; } }
    ]

    Column {
        id: col
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        spacing: 0

        SettingsHeader {
            s: root.s
            pal: root.pal
            glyph: "制"
            title: "BEHAVIOR & MOTION"
            showBack: true
        }

        Item { width: 1; height: 10 * root.s }

        SettingsRow {
            id: autoHideRow
            surface: root
            name: "Auto-hide"
            icon: "eye-off"

            LinkToggle {
                s: root.s
                pal: root.pal
                on: Flags.dockAutoHide
                onToggled: Flags.dockAutoHide = !Flags.dockAutoHide
            }
        }

        SettingsRow {
            id: scaleRow
            surface: root
            name: "UI scale"
            icon: "scaling"

            Dropdown {
                id: scaleDrop
                s: root.s
                pal: root.pal
                options: [{ label: "90%", value: 0.9 }, { label: "100%", value: 1.0 }, { label: "110%", value: 1.1 }, { label: "125%", value: 1.25 }]
                value: Flags.dockUiScale
                onChipClicked: scaleDrop.open = !scaleDrop.open
                onPicked: (v) => Flags.dockUiScale = v
            }
        }

        SettingsRow {
            id: gapRow
            surface: root
            name: "Window gap"
            icon: "monitor"
            visible: !Flags.dockAutoHide

            Dropdown {
                id: gapDrop
                s: root.s
                pal: root.pal
                options: [{ label: "25%", value: 0.25 }, { label: "50%", value: 0.5 }, { label: "100%", value: 1 }, { label: "150%", value: 1.5 }]
                value: Flags.dockGap
                onChipClicked: gapDrop.open = !gapDrop.open
                onPicked: (v) => Flags.dockGap = v
            }
        }

        SettingsRow {
            id: minimalRow
            surface: root
            name: "Minimal dock"
            icon: "dot"

            LinkToggle {
                s: root.s
                pal: root.pal
                on: Flags.dockMinimal
                onToggled: Flags.dockMinimal = !Flags.dockMinimal
            }
        }

        SettingsRow {
            id: positionRow
            surface: root
            name: "App launcher"
            sub: "Where the dock Apps panel opens"
            icon: "monitor"

            Dropdown {
                id: positionDrop
                s: root.s
                pal: root.pal
                options: [
                    { label: "Center", value: "center" },
                    { label: "Above dock", value: "aboveDock" },
                    { label: "Top left", value: "topLeft" },
                    { label: "Top right", value: "topRight" },
                    { label: "Bottom left", value: "bottomLeft" },
                    { label: "Bottom right", value: "bottomRight" }
                ]
                value: Flags.dockLauncherPosition
                onChipClicked: positionDrop.open = !positionDrop.open
                onPicked: (v) => Flags.dockLauncherPosition = v
            }
        }

        SettingsSection {
            s: root.s
            text: "Motion"
            color: root.pal ? root.pal.faint : Theme.faint
        }

        SettingsRow {
            id: motionRow
            surface: root
            name: "Motion"
            icon: "bolt"
            last: true

            Dropdown {
                id: motionDrop
                s: root.s
                pal: root.pal
                options: [{ label: "Standard", value: "standard" }, { label: "Snap", value: "snap" }, { label: "Float", value: "float" }, { label: "Bounce", value: "bounce" }]
                value: Flags.dockMotionStyle
                onChipClicked: motionDrop.open = !motionDrop.open
                onPicked: (v) => Flags.dockMotionStyle = v
            }
        }
    }
}
