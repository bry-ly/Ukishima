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
        property string currentIcon: ""
        /** Display name of the current handler. */
        property string currentLabel: ""
        readonly property string iconSource: appRow.currentIcon.length > 0
            ? Quickshell.iconPath(appRow.currentIcon, "application-x-executable") : ""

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
                + "f=$(ls /usr/share/applications/\"$cur\" ~/.local/share/applications/\"$cur\" 2>/dev/null | head -1); "
                + "ico=$(grep -h '^Icon=' \"$f\" 2>/dev/null | head -1 | cut -d= -f2); "
                + "nm=$(grep -h '^Name=' \"$f\" 2>/dev/null | head -1 | cut -d= -f2); "
                + "printf '%s|%s|%s\\n' \"$cur\" \"$ico\" \"$nm\"; "
                + "grep -l \"" + appRow.mime + "\" /usr/share/applications/*.desktop ~/.local/share/applications/*.desktop 2>/dev/null "
                + "| while read -r d; do printf '%s\\t%s\\n' \"$(basename \"$d\")\" \"$(grep -m1 '^Name=' \"$d\" | cut -d= -f2-)\"; done "
                + "| sort -u"]
            stdout: StdioCollector {
                onStreamFinished: {
                    var lines = this.text.trim().split("\n").filter(function (l) { return l.length > 0; });
                    var head = (lines.length > 0 ? lines[0] : "").split("|");
                    appRow.current = head[0] || "";
                    appRow.currentIcon = head.length > 1 ? head[1] : "";
                    appRow.currentLabel = head.length > 2 && head[2].length > 0
                        ? head[2] : appRow.current.replace(/\.desktop$/, "");
                    var out = [];
                    for (var i = 1; i < lines.length; i++) {
                        var parts = lines[i].split("\t");
                        var id = parts[0];
                        if (!id || id === appRow.current)
                            continue;
                        out.push({ id: id, label: parts.length > 1 && parts[1].length > 0 ? parts[1] : id.replace(/\.desktop$/, "") });
                    }
                    appRow.candidates = out;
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
            options: (appRow.current.length > 0
                ? [{ label: appRow.currentLabel, value: appRow.current }] : [])
                .concat(appRow.candidates.map(function (c) {
                    return { label: c.label, value: c.id };
                }))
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
