pragma ComponentBehavior: Bound

import QtQuick
import "../Singletons"
import "../components"

SettingsSurface {
    id: root

    backSurface: ""

    readonly property string deskDefaultLayout: "clock=0.030,0.070;weather=0.640,0.070;calendar=0.800,0.070;worldclock=0.440,0.070;todo=0.030,0.480;notes=0.790,0.560;visualizer=0.360,0.800"

    function deskHas(k) {
        var parts = (Flags.desktopLayout || "").split(";");
        for (var i = 0; i < parts.length; i++) {
            if (parts[i].split("=")[0].trim() === k)
                return true;
        }
        return false;
    }

    function deskSet(k, on) {
        var parts = (Flags.desktopLayout || "").split(";").filter(function (p) {
            return p.split("=")[0].trim() !== k && p.trim().length > 0;
        });
        if (on) {
            var d = {
                clock: "clock=0.030,0.070", calendar: "calendar=0.800,0.070",
                todo: "todo=0.030,0.480", notes: "notes=0.790,0.560",
                worldclock: "worldclock=0.440,0.070", visualizer: "visualizer=0.360,0.800",
                weather: "weather=0.640,0.070"
            };
            if (d[k])
                parts.push(d[k]);
        }
        Flags.desktopLayout = parts.join(";");
    }

    rows: [
        { item: barTile, kind: "nav", surface: "display" },
        { item: dockTile, kind: "nav", surface: "dock" },
        { item: appearTile, kind: "nav", surface: "appcat" },
        { item: ifaceTile, kind: "nav", surface: "interface" },
        { item: lockTile, kind: "nav", surface: "locksettings" },
        { item: systemTile, kind: "nav", surface: "systemtools" },
        { item: profileTile, kind: "nav", surface: "profile" },
        { item: updateTile, kind: "nav", surface: "update" },
        { item: deskMasterRow, kind: "toggle", get: function () { return Flags.desktopWidgets; }, set: function (v) { Flags.desktopWidgets = v; } },
        { item: deskClockRow, kind: "toggle", get: function () { return root.deskHas("clock"); }, set: function (v) { root.deskSet("clock", v); } },
        { item: deskCalendarRow, kind: "toggle", get: function () { return root.deskHas("calendar"); }, set: function (v) { root.deskSet("calendar", v); } },
        { item: deskTodoRow, kind: "toggle", get: function () { return root.deskHas("todo"); }, set: function (v) { root.deskSet("todo", v); } },
        { item: deskNotesRow, kind: "toggle", get: function () { return root.deskHas("notes"); }, set: function (v) { root.deskSet("notes", v); } },
        { item: deskWorldRow, kind: "toggle", get: function () { return root.deskHas("worldclock"); }, set: function (v) { root.deskSet("worldclock", v); } },
        { item: deskVizRow, kind: "toggle", get: function () { return root.deskHas("visualizer"); }, set: function (v) { root.deskSet("visualizer", v); } },
        { item: deskWeatherRow, kind: "toggle", get: function () { return root.deskHas("weather"); }, set: function (v) { root.deskSet("weather", v); } },
        { item: deskResetRow, kind: "custom", get: function () { return false; }, set: function (v) { }, adjust: function (d) { }, activate: function () { Flags.desktopLayout = root.deskDefaultLayout; } }
    ]

    title: "SETTINGS"
    showBack: false

    SettingsSection {
        s: root.s
        text: "Shell"
        topPad: 4
    }

    SettingsRow {
        id: barTile
        surface: root
        icon: "layers"
        name: "Bar & Pill"
        sub: "Top bar face, clock, indicators, modules and gaps"

        chevron: true
    }

    SettingsRow {
        id: dockTile
        surface: root
        icon: "dock"
        name: "Dock"
        sub: "Layout, appearance, pinned apps and motion"
        last: true

        chevron: true
    }

    SettingsSection {
        s: root.s
        text: "Customize"
    }

    SettingsRow {
        id: appearTile
        surface: root
        icon: "palette"
        name: "Appearance"
        sub: "Theme, accent, glass, typography, wallpaper and surface styles"
        last: true

        chevron: true
    }

    SettingsSection {
        s: root.s
        text: "System UI"
    }

    SettingsRow {
        id: ifaceTile
        surface: root
        icon: "grid"
        name: "Interface"
        sub: "Scale, motion, dock toggle, OSD feedback and controls"

        chevron: true
    }

    SettingsRow {
        id: lockTile
        surface: root
        icon: "lock"
        name: "Lock screen"
        sub: "Method, backdrop, avatar, style and indicators"

        chevron: true
    }

    SettingsSection {
        s: root.s
        text: "Desktop widgets"
    }

    SettingsRow {
        id: deskMasterRow
        surface: root
        name: "Desktop widgets"
        icon: "grid"
        sub: "Widgets on the wallpaper layer; drag them by their headers"

        LinkToggle {
            s: root.s
            on: Flags.desktopWidgets
            onToggled: Flags.desktopWidgets = !Flags.desktopWidgets
        }
    }

    SettingsRow {
        id: deskClockRow
        surface: root
        name: "Clock widget"
        icon: "clock"
        visible: Flags.desktopWidgets

        LinkToggle {
            s: root.s
            on: root.deskHas("clock")
            onToggled: root.deskSet("clock", !root.deskHas("clock"))
        }
    }

    SettingsRow {
        id: deskCalendarRow
        surface: root
        name: "Calendar widget"
        icon: "calendar"
        visible: Flags.desktopWidgets

        LinkToggle {
            s: root.s
            on: root.deskHas("calendar")
            onToggled: root.deskSet("calendar", !root.deskHas("calendar"))
        }
    }

    SettingsRow {
        id: deskTodoRow
        surface: root
        name: "To do widget"
        icon: "check"
        visible: Flags.desktopWidgets

        LinkToggle {
            s: root.s
            on: root.deskHas("todo")
            onToggled: root.deskSet("todo", !root.deskHas("todo"))
        }
    }

    SettingsRow {
        id: deskNotesRow
        surface: root
        name: "Notes widget"
        icon: "type"
        visible: Flags.desktopWidgets

        LinkToggle {
            s: root.s
            on: root.deskHas("notes")
            onToggled: root.deskSet("notes", !root.deskHas("notes"))
        }
    }

    SettingsRow {
        id: deskWorldRow
        surface: root
        name: "World clock widget"
        icon: "clock"
        visible: Flags.desktopWidgets

        LinkToggle {
            s: root.s
            on: root.deskHas("worldclock")
            onToggled: root.deskSet("worldclock", !root.deskHas("worldclock"))
        }
    }

    SettingsRow {
        id: deskVizRow
        surface: root
        name: "Visualizer widget"
        icon: "music"
        visible: Flags.desktopWidgets

        LinkToggle {
            s: root.s
            on: root.deskHas("visualizer")
            onToggled: root.deskSet("visualizer", !root.deskHas("visualizer"))
        }
    }

    SettingsRow {
        id: deskWeatherRow
        surface: root
        name: "Weather widget"
        icon: "cloud"
        visible: Flags.desktopWidgets

        LinkToggle {
            s: root.s
            on: root.deskHas("weather")
            onToggled: root.deskSet("weather", !root.deskHas("weather"))
        }
    }

    SettingsRow {
        id: deskResetRow
        surface: root
        name: "Reset widget layout"
        icon: "refresh"
        sub: "Restore default desktop widget positions"
        visible: Flags.desktopWidgets
        last: true

        Text {
            anchors.verticalCenter: parent.verticalCenter
            text: "Reset"
            color: Theme.vermLit
            font.family: Theme.font
            font.pixelSize: 12 * root.s
            font.weight: Font.DemiBold

            MouseArea {
                anchors.fill: parent
                anchors.margins: -6 * root.s
                cursorShape: Qt.PointingHandCursor
                onClicked: Flags.desktopLayout = root.deskDefaultLayout
            }
        }
    }

    SettingsSection {
        s: root.s
        text: "System"
    }

    SettingsRow {
        id: systemTile
        surface: root
        icon: "wrench"
        name: "System tools"
        sub: "Default applications and pointer cursor theme"

        chevron: true
    }

    SettingsRow {
        id: profileTile
        surface: root
        icon: "user"
        name: "System info"
        sub: "Distribution, hardware and session overview"

        chevron: true
    }

    SettingsRow {
        id: updateTile
        surface: root
        icon: "refresh"
        name: "Updates & dependencies"
        sub: "Check for updates and verify installed tools"
        last: true

        chevron: true
    }

}
