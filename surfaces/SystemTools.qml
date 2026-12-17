pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io
import "../Singletons"
import "../components"

/**
 * System tools: the shell-side managers for the things a desktop shell owns
 * outside its own paint - the UI font, the GTK icon theme and the default
 * applications. Everything is read live and written through the standard
 * system tools (gsettings, xdg-mime), so changes apply to every app at once.
 */
SettingsSurface {
    id: root

    backSurface: "appearance"
    rows: [
        { item: fontRow, kind: "nav", surface: "fontpicker" }
    ]

    glyph: "設"
    title: "SYSTEM"
    showBack: true

    //* Icon themes found on the system, and the one GTK currently uses.
    property var iconThemes: []
    property string currentIcon: ""

    Process {
        id: iconProbe
        command: ["sh", "-c",
            "gsettings get org.gnome.desktop.interface icon-theme 2>/dev/null | tr -d \"'\"; "
            + "{ ls -1d /usr/share/icons/*/ ~/.local/share/icons/*/ 2>/dev/null || true; } "
            + "| sed 's|.*/icons/\\([^/]*\\)/|\\1|' | sort -u"]
        stdout: StdioCollector {
            onStreamFinished: {
                var lines = this.text.trim().split("\n").filter(function (l) { return l.length > 0; });
                root.currentIcon = lines.length > 0 ? lines[0] : "";
                root.iconThemes = lines.slice(1);
            }
        }
    }

    Process {
        id: iconApply
    }

    function setIconTheme(name) {
        iconApply.command = ["gsettings", "set", "org.gnome.desktop.interface", "icon-theme", name];
        iconApply.running = true;
        root.currentIcon = name;
    }

    //* One row per default-application category. The probe prints the current
    //* .desktop first, then every installed .desktop that handles the mime.
    component AppRow: SettingsRow {
        id: appRow
        property string mime: ""

        property var candidates: []
        property string current: ""
        /** Icon name from the current handler's .desktop file. */
        property string currentIcon: "application-x-executable"
        readonly property string iconSource: Quickshell.iconPath(appRow.currentIcon, "application-x-executable")

        surface: root
        name: ""
        iconImage: appRow.iconSource

        function probe() {
            probeProc.running = true;
        }

        function apply(name) {
            applyProc.command = ["xdg-mime", "default", name, appRow.mime];
            applyProc.running = true;
            appRow.current = name;
        }

        Process {
            id: probeProc
            command: ["sh", "-c",
                "cur=$(xdg-mime query default \"" + appRow.mime + "\" 2>/dev/null); "
                + "ico=$(grep -h '^Icon=' /usr/share/applications/\"$cur\" ~/.local/share/applications/\"$cur\" 2>/dev/null | head -1 | cut -d= -f2); "
                + "echo \"$cur|$ico\"; "
                + "grep -l \"" + appRow.mime + "\" /usr/share/applications/*.desktop ~/.local/share/applications/*.desktop 2>/dev/null "
                + "| sed 's|.*/||' | sort -u"]
            stdout: StdioCollector {
                onStreamFinished: {
                    var lines = this.text.trim().split("\n").filter(function (l) { return l.length > 0; });
                    var head = (lines.length > 0 ? lines[0] : "").split("|");
                    appRow.current = head[0] || "";
                    if (head.length > 1 && head[1].length > 0)
                        appRow.currentIcon = head[1];
                    appRow.candidates = lines.slice(1);
                }
            }
        }

        Process {
            id: applyProc
        }

        Component.onCompleted: probe()

        Dropdown {
            id: appDrop
            s: root.s
            options: appRow.candidates.map(function (c) {
                return { label: c.replace(/\.desktop$/, ""), value: c };
            })
            value: appRow.current
            onChipClicked: appDrop.open = !appDrop.open
            onPicked: (v) => appRow.apply(v)
        }
    }

    Column {
        width: parent.width
        spacing: 0

        SettingsRow {
            id: fontRow
            surface: root
            name: "UI font"
            sub: Theme.font
            icon: "type"
            chevron: true
        }

        SettingsRow {
            id: iconRow
            surface: root
            name: "Icon theme"
            icon: "grid"

            Dropdown {
                id: iconDrop
                s: root.s
                options: root.iconThemes.map(function (t) { return { label: t, value: t }; })
                value: root.currentIcon
                onChipClicked: iconDrop.open = !iconDrop.open
                onPicked: (v) => root.setIconTheme(v)
            }
        }

        AppRow {
            mime: "x-scheme-handler/https"
            name: "Web browser"
        }

        AppRow {
            mime: "text/plain"
            name: "Text editor"
        }

        AppRow {
            mime: "inode/directory"
            name: "File manager"
        }

        AppRow {
            mime: "video/mp4"
            name: "Video player"
        }

        AppRow {
            mime: "image/png"
            name: "Image viewer"
        }

        AppRow {
            mime: "application/pdf"
            name: "PDF viewer"
            last: true
        }
    }
}
