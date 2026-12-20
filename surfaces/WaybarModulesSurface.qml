pragma ComponentBehavior: Bound

import QtQuick
import "../Singletons"
import "../components"

SettingsSurface {
    id: root

    backSurface: "display"

    rows: root.visibleRows

    readonly property var allRows: [
        { item: waybarEditRow, kind: "toggle", get: function () { return Flags.waybarEditMode; }, set: function (v) { Flags.waybarEditMode = v; } },
        { item: waybarWeatherRow, kind: "custom", get: function () { return Flags.waybarShowWeather; }, set: function (v) { Flags.waybarShowWeather = v; }, adjust: function (d) { Flags.waybarLeftWeather = d < 0; }, activate: function () { Flags.waybarShowWeather = !Flags.waybarShowWeather; } },
        { item: waybarWeatherFaceRow, kind: "seg", vals: ["full", "glyph", "text"], get: function () { return Flags.waybarFaceWeather; }, set: function (v) { Flags.waybarFaceWeather = v; } },
        { item: waybarLoadRow, kind: "custom", get: function () { return Flags.waybarShowLoad; }, set: function (v) { Flags.waybarShowLoad = v; }, adjust: function (d) { Flags.waybarLeftLoad = d < 0; }, activate: function () { Flags.waybarShowLoad = !Flags.waybarShowLoad; } },
        { item: waybarAudioRow, kind: "custom", get: function () { return Flags.waybarShowAudio; }, set: function (v) { Flags.waybarShowAudio = v; }, adjust: function (d) { Flags.waybarLeftAudio = d < 0; }, activate: function () { Flags.waybarShowAudio = !Flags.waybarShowAudio; } },
        { item: waybarAudioFaceRow, kind: "seg", vals: ["full", "glyph", "text"], get: function () { return Flags.waybarFaceAudio; }, set: function (v) { Flags.waybarFaceAudio = v; } },
        { item: waybarBatteryRow, kind: "custom", get: function () { return Flags.waybarShowBattery; }, set: function (v) { Flags.waybarShowBattery = v; }, adjust: function (d) { Flags.waybarLeftBattery = d < 0; }, activate: function () { Flags.waybarShowBattery = !Flags.waybarShowBattery; } },
        { item: waybarBatteryFaceRow, kind: "seg", vals: ["full", "glyph", "text"], get: function () { return Flags.waybarFaceBattery; }, set: function (v) { Flags.waybarFaceBattery = v; } },
        { item: waybarBrightnessRow, kind: "custom", get: function () { return Flags.waybarShowBrightness; }, set: function (v) { Flags.waybarShowBrightness = v; }, adjust: function (d) { Flags.waybarLeftBrightness = d < 0; }, activate: function () { Flags.waybarShowBrightness = !Flags.waybarShowBrightness; } },
        { item: waybarBrightnessFaceRow, kind: "seg", vals: ["full", "glyph", "text"], get: function () { return Flags.waybarFaceBrightness; }, set: function (v) { Flags.waybarFaceBrightness = v; } },
        { item: waybarWifiRow, kind: "custom", get: function () { return Flags.waybarShowWifi; }, set: function (v) { Flags.waybarShowWifi = v; }, adjust: function (d) { Flags.waybarLeftWifi = d < 0; }, activate: function () { Flags.waybarShowWifi = !Flags.waybarShowWifi; } },
        { item: waybarWifiFaceRow, kind: "seg", vals: ["full", "glyph", "text"], get: function () { return Flags.waybarFaceWifi; }, set: function (v) { Flags.waybarFaceWifi = v; } },
        { item: waybarBluetoothRow, kind: "custom", get: function () { return Flags.waybarShowBluetooth; }, set: function (v) { Flags.waybarShowBluetooth = v; }, adjust: function (d) { Flags.waybarLeftBluetooth = d < 0; }, activate: function () { Flags.waybarShowBluetooth = !Flags.waybarShowBluetooth; } },
        { item: waybarInboxRow, kind: "custom", get: function () { return Flags.waybarShowInbox; }, set: function (v) { Flags.waybarShowInbox = v; }, adjust: function (d) { Flags.waybarLeftInbox = d < 0; }, activate: function () { Flags.waybarShowInbox = !Flags.waybarShowInbox; } },
        { item: waybarAwakeRow, kind: "custom", get: function () { return Flags.waybarShowAwake; }, set: function (v) { Flags.waybarShowAwake = v; }, adjust: function (d) { Flags.waybarLeftAwake = d < 0; }, activate: function () { Flags.waybarShowAwake = !Flags.waybarShowAwake; } },
        { item: waybarMediaRow, kind: "custom", get: function () { return Flags.waybarShowMedia; }, set: function (v) { Flags.waybarShowMedia = v; }, adjust: function (d) { Flags.waybarLeftMedia = d < 0; }, activate: function () { Flags.waybarShowMedia = !Flags.waybarShowMedia; } },
        { item: waybarMediaFaceRow, kind: "seg", vals: ["full", "glyph", "text"], get: function () { return Flags.waybarFaceMedia; }, set: function (v) { Flags.waybarFaceMedia = v; } },
        { item: waybarTrayRow, kind: "custom", get: function () { return Flags.waybarShowTray; }, set: function (v) { Flags.waybarShowTray = v; }, adjust: function (d) { Flags.waybarLeftTray = d < 0; }, activate: function () { Flags.waybarShowTray = !Flags.waybarShowTray; } },
        { item: waybarLayoutRow, kind: "custom", get: function () { return Flags.waybarShowLayout; }, set: function (v) { Flags.waybarShowLayout = v; }, adjust: function (d) { Flags.waybarLeftLayout = d < 0; }, activate: function () { Flags.waybarShowLayout = !Flags.waybarShowLayout; } }
    ]

    readonly property var visibleRows: {
        void Flags.mainDisplay;
        void Flags.waybarShowWeather;
        void Flags.waybarShowBrightness;
        void Flags.waybarShowAudio;
        void Flags.waybarShowBattery;
        void Flags.waybarShowWifi;
        void Flags.waybarShowMedia;
        const out = [];
        for (const r of root.allRows) {
            if (r.item && r.item.visible !== false)
                out.push(r);
        }
        return out;
    }

    title: "WAYBAR MODULES"
    showBack: true

    SettingsRow {
        id: waybarEditRow
        surface: root
        name: "Bar edit mode"
        icon: "layers"
        sub: "Pause bar clicks and drag modules to rearrange; long-press a module on the bar to enter"

        LinkToggle {
            s: root.s
            on: Flags.waybarEditMode
            onToggled: Flags.waybarEditMode = !Flags.waybarEditMode
        }
    }

    SettingsSection {
        s: root.s
        text: "Waybar"
        topPad: 4
        hint: "Workspaces, clock, recording chip and drawer chevron are always shown."
        visible: Flags.mainDisplay === "waybar"
    }

    SettingsRow {
        id: waybarWeatherRow
        surface: root
        name: "Waybar weather"
        icon: "cloud"
        visible: Flags.mainDisplay === "waybar"

        Row {
            spacing: 8 * root.s

            SettingsSeg {
                s: root.s
                options: [{ label: "Left", value: "left" }, { label: "Right", value: "right" }]
                value: Flags.waybarLeftWeather ? "left" : "right"
                onPicked: (v) => Flags.waybarLeftWeather = (v === "left")
            }

            LinkToggle {
                s: root.s
                on: Flags.waybarShowWeather
                onToggled: Flags.waybarShowWeather = !Flags.waybarShowWeather
            }
        }
    }

    SettingsRow {
        id: waybarWeatherFaceRow
        surface: root
        name: "Waybar weather face"
        icon: "cloud"
        sub: "Full icon and text, glyph only, or text only"
        visible: Flags.mainDisplay === "waybar" && Flags.waybarShowWeather

        Dropdown {
            id: waybarWeatherFaceDrop
            s: root.s
            options: [
                { label: "Full", value: "full" },
                { label: "Glyph only", value: "glyph" },
                { label: "Text only", value: "text" }
            ]
            value: Flags.waybarFaceWeather
            onChipClicked: waybarWeatherFaceDrop.open = !waybarWeatherFaceDrop.open
            onPicked: (v) => Flags.waybarFaceWeather = v
        }
    }

    SettingsRow {
        id: waybarLoadRow
        surface: root
        name: "Waybar load"
        icon: "monitor"
        visible: Flags.mainDisplay === "waybar"

        Row {
            spacing: 8 * root.s

            SettingsSeg {
                s: root.s
                options: [{ label: "Left", value: "left" }, { label: "Right", value: "right" }]
                value: Flags.waybarLeftLoad ? "left" : "right"
                onPicked: (v) => Flags.waybarLeftLoad = (v === "left")
            }

            LinkToggle {
                s: root.s
                on: Flags.waybarShowLoad
                onToggled: Flags.waybarShowLoad = !Flags.waybarShowLoad
            }
        }
    }

    SettingsRow {
        id: waybarAudioRow
        surface: root
        name: "Waybar audio"
        icon: "speaker"
        visible: Flags.mainDisplay === "waybar"

        Row {
            spacing: 8 * root.s

            SettingsSeg {
                s: root.s
                options: [{ label: "Left", value: "left" }, { label: "Right", value: "right" }]
                value: Flags.waybarLeftAudio ? "left" : "right"
                onPicked: (v) => Flags.waybarLeftAudio = (v === "left")
            }

            LinkToggle {
                s: root.s
                on: Flags.waybarShowAudio
                onToggled: Flags.waybarShowAudio = !Flags.waybarShowAudio
            }
        }
    }

    SettingsRow {
        id: waybarAudioFaceRow
        surface: root
        name: "Waybar audio face"
        icon: "speaker"
        sub: "Full icon and text, glyph only, or text only"
        visible: Flags.mainDisplay === "waybar" && Flags.waybarShowAudio

        Dropdown {
            id: waybarAudioFaceDrop
            s: root.s
            options: [
                { label: "Full", value: "full" },
                { label: "Glyph only", value: "glyph" },
                { label: "Text only", value: "text" }
            ]
            value: Flags.waybarFaceAudio
            onChipClicked: waybarAudioFaceDrop.open = !waybarAudioFaceDrop.open
            onPicked: (v) => Flags.waybarFaceAudio = v
        }
    }

    SettingsRow {
        id: waybarBatteryRow
        surface: root
        name: "Waybar battery"
        icon: "bolt"
        visible: Flags.mainDisplay === "waybar"

        Row {
            spacing: 8 * root.s

            SettingsSeg {
                s: root.s
                options: [{ label: "Left", value: "left" }, { label: "Right", value: "right" }]
                value: Flags.waybarLeftBattery ? "left" : "right"
                onPicked: (v) => Flags.waybarLeftBattery = (v === "left")
            }

            LinkToggle {
                s: root.s
                on: Flags.waybarShowBattery
                onToggled: Flags.waybarShowBattery = !Flags.waybarShowBattery
            }
        }
    }

    SettingsRow {
        id: waybarBatteryFaceRow
        surface: root
        name: "Waybar battery face"
        icon: "bolt"
        sub: "Full icon and text, glyph only, or text only"
        visible: Flags.mainDisplay === "waybar" && Flags.waybarShowBattery

        Dropdown {
            id: waybarBatteryFaceDrop
            s: root.s
            options: [
                { label: "Full", value: "full" },
                { label: "Glyph only", value: "glyph" },
                { label: "Text only", value: "text" }
            ]
            value: Flags.waybarFaceBattery
            onChipClicked: waybarBatteryFaceDrop.open = !waybarBatteryFaceDrop.open
            onPicked: (v) => Flags.waybarFaceBattery = v
        }
    }

    SettingsRow {
        id: waybarBrightnessRow
        surface: root
        name: "Waybar brightness"
        icon: "sun"
        visible: Flags.mainDisplay === "waybar"

        Row {
            spacing: 8 * root.s

            SettingsSeg {
                s: root.s
                options: [{ label: "Left", value: "left" }, { label: "Right", value: "right" }]
                value: Flags.waybarLeftBrightness ? "left" : "right"
                onPicked: (v) => Flags.waybarLeftBrightness = (v === "left")
            }

            LinkToggle {
                s: root.s
                on: Flags.waybarShowBrightness
                onToggled: Flags.waybarShowBrightness = !Flags.waybarShowBrightness
            }
        }
    }

    SettingsRow {
        id: waybarBrightnessFaceRow
        surface: root
        name: "Waybar brightness face"
        icon: "sun"
        sub: "Full icon and text, glyph only, or text only"
        visible: Flags.mainDisplay === "waybar" && Flags.waybarShowBrightness

        Dropdown {
            id: waybarBrightnessFaceDrop
            s: root.s
            options: [
                { label: "Full", value: "full" },
                { label: "Glyph only", value: "glyph" },
                { label: "Text only", value: "text" }
            ]
            value: Flags.waybarFaceBrightness
            onChipClicked: waybarBrightnessFaceDrop.open = !waybarBrightnessFaceDrop.open
            onPicked: (v) => Flags.waybarFaceBrightness = v
        }
    }

    SettingsRow {
        id: waybarWifiRow
        surface: root
        name: "Waybar Wi-Fi"
        icon: "wifi"
        visible: Flags.mainDisplay === "waybar"

        Row {
            spacing: 8 * root.s

            SettingsSeg {
                s: root.s
                options: [{ label: "Left", value: "left" }, { label: "Right", value: "right" }]
                value: Flags.waybarLeftWifi ? "left" : "right"
                onPicked: (v) => Flags.waybarLeftWifi = (v === "left")
            }

            LinkToggle {
                s: root.s
                on: Flags.waybarShowWifi
                onToggled: Flags.waybarShowWifi = !Flags.waybarShowWifi
            }
        }
    }

    SettingsRow {
        id: waybarWifiFaceRow
        surface: root
        name: "Waybar Wi-Fi face"
        icon: "wifi"
        sub: "Full icon and text, glyph only, or text only"
        visible: Flags.mainDisplay === "waybar" && Flags.waybarShowWifi

        Dropdown {
            id: waybarWifiFaceDrop
            s: root.s
            options: [
                { label: "Full", value: "full" },
                { label: "Glyph only", value: "glyph" },
                { label: "Text only", value: "text" }
            ]
            value: Flags.waybarFaceWifi
            onChipClicked: waybarWifiFaceDrop.open = !waybarWifiFaceDrop.open
            onPicked: (v) => Flags.waybarFaceWifi = v
        }
    }

    SettingsRow {
        id: waybarBluetoothRow
        surface: root
        name: "Waybar Bluetooth"
        icon: "bluetooth"
        visible: Flags.mainDisplay === "waybar"

        Row {
            spacing: 8 * root.s

            SettingsSeg {
                s: root.s
                options: [{ label: "Left", value: "left" }, { label: "Right", value: "right" }]
                value: Flags.waybarLeftBluetooth ? "left" : "right"
                onPicked: (v) => Flags.waybarLeftBluetooth = (v === "left")
            }

            LinkToggle {
                s: root.s
                on: Flags.waybarShowBluetooth
                onToggled: Flags.waybarShowBluetooth = !Flags.waybarShowBluetooth
            }
        }
    }

    SettingsRow {
        id: waybarInboxRow
        surface: root
        name: "Waybar inbox"
        icon: "inbox"
        visible: Flags.mainDisplay === "waybar"

        Row {
            spacing: 8 * root.s

            SettingsSeg {
                s: root.s
                options: [{ label: "Left", value: "left" }, { label: "Right", value: "right" }]
                value: Flags.waybarLeftInbox ? "left" : "right"
                onPicked: (v) => Flags.waybarLeftInbox = (v === "left")
            }

            LinkToggle {
                s: root.s
                on: Flags.waybarShowInbox
                onToggled: Flags.waybarShowInbox = !Flags.waybarShowInbox
            }
        }
    }

    SettingsRow {
        id: waybarAwakeRow
        surface: root
        name: "Waybar keep awake"
        icon: "awake"
        visible: Flags.mainDisplay === "waybar"

        Row {
            spacing: 8 * root.s

            SettingsSeg {
                s: root.s
                options: [{ label: "Left", value: "left" }, { label: "Right", value: "right" }]
                value: Flags.waybarLeftAwake ? "left" : "right"
                onPicked: (v) => Flags.waybarLeftAwake = (v === "left")
            }

            LinkToggle {
                s: root.s
                on: Flags.waybarShowAwake
                onToggled: Flags.waybarShowAwake = !Flags.waybarShowAwake
            }
        }
    }

    SettingsRow {
        id: waybarMediaRow
        surface: root
        name: "Waybar media"
        icon: "play"
        visible: Flags.mainDisplay === "waybar"

        Row {
            spacing: 8 * root.s

            SettingsSeg {
                s: root.s
                options: [{ label: "Left", value: "left" }, { label: "Right", value: "right" }]
                value: Flags.waybarLeftMedia ? "left" : "right"
                onPicked: (v) => Flags.waybarLeftMedia = (v === "left")
            }

            LinkToggle {
                s: root.s
                on: Flags.waybarShowMedia
                onToggled: Flags.waybarShowMedia = !Flags.waybarShowMedia
            }
        }
    }

    SettingsRow {
        id: waybarMediaFaceRow
        surface: root
        name: "Waybar media face"
        icon: "play"
        sub: "Full icon and text, glyph only, or text only"
        visible: Flags.mainDisplay === "waybar" && Flags.waybarShowMedia

        Dropdown {
            id: waybarMediaFaceDrop
            s: root.s
            options: [
                { label: "Full", value: "full" },
                { label: "Glyph only", value: "glyph" },
                { label: "Text only", value: "text" }
            ]
            value: Flags.waybarFaceMedia
            onChipClicked: waybarMediaFaceDrop.open = !waybarMediaFaceDrop.open
            onPicked: (v) => Flags.waybarFaceMedia = v
        }
    }

    SettingsRow {
        id: waybarTrayRow
        surface: root
        name: "Waybar tray"
        icon: "grid"
        visible: Flags.mainDisplay === "waybar"

        Row {
            spacing: 8 * root.s

            SettingsSeg {
                s: root.s
                options: [{ label: "Left", value: "left" }, { label: "Right", value: "right" }]
                value: Flags.waybarLeftTray ? "left" : "right"
                onPicked: (v) => Flags.waybarLeftTray = (v === "left")
            }

            LinkToggle {
                s: root.s
                on: Flags.waybarShowTray
                onToggled: Flags.waybarShowTray = !Flags.waybarShowTray
            }
        }
    }

    SettingsRow {
        id: waybarLayoutRow
        surface: root
        name: "Waybar keyboard layout"
        icon: "language"
        visible: Flags.mainDisplay === "waybar"
        last: true

        Row {
            spacing: 8 * root.s

            SettingsSeg {
                s: root.s
                options: [{ label: "Left", value: "left" }, { label: "Right", value: "right" }]
                value: Flags.waybarLeftLayout ? "left" : "right"
                onPicked: (v) => Flags.waybarLeftLayout = (v === "left")
            }

            LinkToggle {
                s: root.s
                on: Flags.waybarShowLayout
                onToggled: Flags.waybarShowLayout = !Flags.waybarShowLayout
            }
        }
    }
}
