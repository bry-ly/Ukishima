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


}
