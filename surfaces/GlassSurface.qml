pragma ComponentBehavior: Bound

import QtQuick
import "../Singletons"
import "../components"

SettingsSurface {
    id: root

    backSurface: "appcat"

    rows: [
        { item: glassRow, kind: "toggle", get: function () { return Flags.glass; }, set: function (v) { Flags.glass = v; } },
        { item: opacityRow, kind: "seg", vals: [0.5, 0.75, 1], get: function () { return Flags.pillOpacity; }, set: function (v) { Flags.pillOpacity = v; } },
        { item: glassTextRow, kind: "seg", vals: [0, 0.5, 1], get: function () { return Flags.glassText; }, set: function (v) { Flags.glassText = v; } }
    ]

    glyph: "玻"
    title: "GLASS"
    showBack: true

    SettingsRow {
        id: glassRow
        surface: root
        name: "Transparency mode"
        icon: "droplet"
        sub: "Translucent pill and waybar · desktop shows through"

        LinkToggle {
            s: root.s
            on: Flags.glass
            onToggled: Flags.glass = !Flags.glass
        }
    }

    SettingsRow {
        id: opacityRow
        surface: root
        name: "Pill & waybar opacity"
        icon: "layers"
        sub: "Surface opacity of the pill and waybar material"

        Dropdown {
            id: opacityDrop
            s: root.s
            options: [
                { label: "50%", value: 0.5 },
                { label: "75%", value: 0.75 },
                { label: "100%", value: 1 }
            ]
            value: Flags.pillOpacity
            onChipClicked: opacityDrop.open = !opacityDrop.open
            onPicked: (v) => Flags.pillOpacity = v
        }
    }

    SettingsRow {
        id: glassTextRow
        surface: root
        name: "Contrast"
        icon: "type"
        sub: "Extra contrast for copy on glass, pill and waybar"
        enabled: Flags.glass
        last: true

        Dropdown {
            id: glassTextDrop
            s: root.s
            options: [
                { label: "Off", value: 0 },
                { label: "Soft", value: 0.5 },
                { label: "Strong", value: 1 }
            ]
            value: Flags.glassText || 0
            onChipClicked: glassTextDrop.open = !glassTextDrop.open
            onPicked: (v) => Flags.glassText = v
        }
    }

}