pragma ComponentBehavior: Bound

import QtQuick
import "../Singletons"
import "../components"

SettingsSurface {
    id: root

    backSurface: "display"

    rows: root.visibleRows

    readonly property var allRows: [
        { item: sysmonRow, kind: "toggle", get: function () { return Flags.pillShowSysmon; }, set: function (v) { Flags.pillShowSysmon = v; } },
        { item: aiRow, kind: "toggle", get: function () { return Flags.pillShowAi; }, set: function (v) { Flags.pillShowAi = v; } },
        { item: recRow, kind: "toggle", get: function () { return Flags.pillShowRecorder; }, set: function (v) { Flags.pillShowRecorder = v; } },
        { item: timerRow, kind: "toggle", get: function () { return Flags.pillShowTimer; }, set: function (v) { Flags.pillShowTimer = v; } },
        { item: wallRow, kind: "toggle", get: function () { return Flags.pillShowWallpaper; }, set: function (v) { Flags.pillShowWallpaper = v; } },
        { item: scratchRow, kind: "toggle", get: function () { return Flags.pillShowScratch; }, set: function (v) { Flags.pillShowScratch = v; } },
        { item: launchRow, kind: "toggle", get: function () { return Flags.pillShowLauncher; }, set: function (v) { Flags.pillShowLauncher = v; } },
        { item: emojiRow, kind: "toggle", get: function () { return Flags.pillShowEmoji; }, set: function (v) { Flags.pillShowEmoji = v; } },
        { item: fileTrayRow, kind: "toggle", get: function () { return Flags.pillShowFileTray; }, set: function (v) { Flags.pillShowFileTray = v; } },
        { item: powerRow, kind: "toggle", get: function () { return Flags.pillShowPower; }, set: function (v) { Flags.pillShowPower = v; } },
        { item: waybarWeatherRow, kind: "toggle", get: function () { return Flags.waybarShowWeather; }, set: function (v) { Flags.waybarShowWeather = v; } },
        { item: waybarLoadRow, kind: "toggle", get: function () { return Flags.waybarShowLoad; }, set: function (v) { Flags.waybarShowLoad = v; } },
        { item: waybarAudioRow, kind: "toggle", get: function () { return Flags.waybarShowAudio; }, set: function (v) { Flags.waybarShowAudio = v; } },
        { item: waybarBatteryRow, kind: "toggle", get: function () { return Flags.waybarShowBattery; }, set: function (v) { Flags.waybarShowBattery = v; } },
        { item: waybarBrightnessRow, kind: "toggle", get: function () { return Flags.waybarShowBrightness; }, set: function (v) { Flags.waybarShowBrightness = v; } },
        { item: waybarWifiRow, kind: "toggle", get: function () { return Flags.waybarShowWifi; }, set: function (v) { Flags.waybarShowWifi = v; } },
        { item: waybarBluetoothRow, kind: "toggle", get: function () { return Flags.waybarShowBluetooth; }, set: function (v) { Flags.waybarShowBluetooth = v; } },
        { item: waybarInboxRow, kind: "toggle", get: function () { return Flags.waybarShowInbox; }, set: function (v) { Flags.waybarShowInbox = v; } },
        { item: waybarAwakeRow, kind: "toggle", get: function () { return Flags.waybarShowAwake; }, set: function (v) { Flags.waybarShowAwake = v; } },
        { item: waybarMediaRow, kind: "toggle", get: function () { return Flags.waybarShowMedia; }, set: function (v) { Flags.waybarShowMedia = v; } },
        { item: waybarTrayRow, kind: "toggle", get: function () { return Flags.waybarShowTray; }, set: function (v) { Flags.waybarShowTray = v; } },
        { item: waybarLayoutRow, kind: "toggle", get: function () { return Flags.waybarShowLayout; }, set: function (v) { Flags.waybarShowLayout = v; } }
    ]

    readonly property var visibleRows: {
        void Flags.mainDisplay;
        const out = [];
        for (const r of root.allRows) {
            if (r.item && r.item.visible !== false)
                out.push(r);
        }
        return out;
    }

    title: "MODULES"
    showBack: true

    SettingsSection {
        s: root.s
        text: "Pill hover row"
        hint: "Modules shown when the pill expands under the pointer."
        topPad: 4
    }

    SettingsRow {
        id: sysmonRow
        surface: root
        name: "System monitor"
        icon: "monitor"

        LinkToggle {
            s: root.s
            on: Flags.pillShowSysmon
            onToggled: Flags.pillShowSysmon = !Flags.pillShowSysmon
        }
    }

    SettingsRow {
        id: aiRow
        surface: root
        name: "AI usage"
        icon: "robot"

        LinkToggle {
            s: root.s
            on: Flags.pillShowAi
            onToggled: Flags.pillShowAi = !Flags.pillShowAi
        }
    }

    SettingsRow {
        id: recRow
        surface: root
        name: "Recorder"
        icon: "video"

        LinkToggle {
            s: root.s
            on: Flags.pillShowRecorder
            onToggled: Flags.pillShowRecorder = !Flags.pillShowRecorder
        }
    }

    SettingsRow {
        id: timerRow
        surface: root
        name: "Timer"
        icon: "stopwatch"

        LinkToggle {
            s: root.s
            on: Flags.pillShowTimer
            onToggled: Flags.pillShowTimer = !Flags.pillShowTimer
        }
    }

    SettingsRow {
        id: wallRow
        surface: root
        name: "Wallpaper"
        icon: "wallpaper"

        LinkToggle {
            s: root.s
            on: Flags.pillShowWallpaper
            onToggled: Flags.pillShowWallpaper = !Flags.pillShowWallpaper
        }
    }

    SettingsRow {
        id: scratchRow
        surface: root
        name: "Scratchpad"
        icon: "type"

        LinkToggle {
            s: root.s
            on: Flags.pillShowScratch
            onToggled: Flags.pillShowScratch = !Flags.pillShowScratch
        }
    }

    SettingsRow {
        id: launchRow
        surface: root
        name: "Launcher"
        icon: "app-window"

        LinkToggle {
            s: root.s
            on: Flags.pillShowLauncher
            onToggled: Flags.pillShowLauncher = !Flags.pillShowLauncher
        }
    }

    SettingsRow {
        id: emojiRow
        surface: root
        name: "Emoji"
        icon: "emoji"

        LinkToggle {
            s: root.s
            on: Flags.pillShowEmoji
            onToggled: Flags.pillShowEmoji = !Flags.pillShowEmoji
        }
    }

    SettingsRow {
        id: fileTrayRow
        surface: root
        name: "File tray"
        icon: "folder"

        LinkToggle {
            s: root.s
            on: Flags.pillShowFileTray
            onToggled: Flags.pillShowFileTray = !Flags.pillShowFileTray
        }
    }

    SettingsRow {
        id: powerRow
        surface: root
        name: "Power"
        icon: "shutdown"
        last: true

        LinkToggle {
            s: root.s
            on: Flags.pillShowPower
            onToggled: Flags.pillShowPower = !Flags.pillShowPower
        }
    }

    SettingsSection {
        s: root.s
        text: "Waybar"
        hint: "Workspaces, clock, recording chip and drawer chevron are always shown."
        visible: Flags.mainDisplay === "waybar"
    }

    SettingsRow {
        id: waybarWeatherRow
        surface: root
        name: "Waybar weather"
        icon: "cloud"
        visible: Flags.mainDisplay === "waybar"

        LinkToggle {
            s: root.s
            on: Flags.waybarShowWeather
            onToggled: Flags.waybarShowWeather = !Flags.waybarShowWeather
        }
    }

    SettingsRow {
        id: waybarLoadRow
        surface: root
        name: "Waybar load"
        icon: "monitor"
        visible: Flags.mainDisplay === "waybar"

        LinkToggle {
            s: root.s
            on: Flags.waybarShowLoad
            onToggled: Flags.waybarShowLoad = !Flags.waybarShowLoad
        }
    }

    SettingsRow {
        id: waybarAudioRow
        surface: root
        name: "Waybar audio"
        icon: "speaker"
        visible: Flags.mainDisplay === "waybar"

        LinkToggle {
            s: root.s
            on: Flags.waybarShowAudio
            onToggled: Flags.waybarShowAudio = !Flags.waybarShowAudio
        }
    }

    SettingsRow {
        id: waybarBatteryRow
        surface: root
        name: "Waybar battery"
        icon: "bolt"
        visible: Flags.mainDisplay === "waybar"

        LinkToggle {
            s: root.s
            on: Flags.waybarShowBattery
            onToggled: Flags.waybarShowBattery = !Flags.waybarShowBattery
        }
    }

    SettingsRow {
        id: waybarBrightnessRow
        surface: root
        name: "Waybar brightness"
        icon: "sun"
        visible: Flags.mainDisplay === "waybar"

        LinkToggle {
            s: root.s
            on: Flags.waybarShowBrightness
            onToggled: Flags.waybarShowBrightness = !Flags.waybarShowBrightness
        }
    }

    SettingsRow {
        id: waybarWifiRow
        surface: root
        name: "Waybar Wi-Fi"
        icon: "wifi"
        visible: Flags.mainDisplay === "waybar"

        LinkToggle {
            s: root.s
            on: Flags.waybarShowWifi
            onToggled: Flags.waybarShowWifi = !Flags.waybarShowWifi
        }
    }

    SettingsRow {
        id: waybarBluetoothRow
        surface: root
        name: "Waybar Bluetooth"
        icon: "bluetooth"
        visible: Flags.mainDisplay === "waybar"

        LinkToggle {
            s: root.s
            on: Flags.waybarShowBluetooth
            onToggled: Flags.waybarShowBluetooth = !Flags.waybarShowBluetooth
        }
    }

    SettingsRow {
        id: waybarInboxRow
        surface: root
        name: "Waybar inbox"
        icon: "inbox"
        visible: Flags.mainDisplay === "waybar"

        LinkToggle {
            s: root.s
            on: Flags.waybarShowInbox
            onToggled: Flags.waybarShowInbox = !Flags.waybarShowInbox
        }
    }

    SettingsRow {
        id: waybarAwakeRow
        surface: root
        name: "Waybar keep awake"
        icon: "awake"
        visible: Flags.mainDisplay === "waybar"

        LinkToggle {
            s: root.s
            on: Flags.waybarShowAwake
            onToggled: Flags.waybarShowAwake = !Flags.waybarShowAwake
        }
    }

    SettingsRow {
        id: waybarMediaRow
        surface: root
        name: "Waybar media"
        icon: "play"
        visible: Flags.mainDisplay === "waybar"

        LinkToggle {
            s: root.s
            on: Flags.waybarShowMedia
            onToggled: Flags.waybarShowMedia = !Flags.waybarShowMedia
        }
    }

    SettingsRow {
        id: waybarTrayRow
        surface: root
        name: "Waybar tray"
        icon: "grid"
        visible: Flags.mainDisplay === "waybar"

        LinkToggle {
            s: root.s
            on: Flags.waybarShowTray
            onToggled: Flags.waybarShowTray = !Flags.waybarShowTray
        }
    }

    SettingsRow {
        id: waybarLayoutRow
        surface: root
        name: "Waybar keyboard layout"
        icon: "language"
        visible: Flags.mainDisplay === "waybar"
        last: true

        LinkToggle {
            s: root.s
            on: Flags.waybarShowLayout
            onToggled: Flags.waybarShowLayout = !Flags.waybarShowLayout
        }
    }

}
