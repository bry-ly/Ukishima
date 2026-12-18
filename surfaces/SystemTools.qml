pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io
import "../Singletons"
import "../components"

/**
 * System tools: the default applications for the common file and link types.
 * The current handler and every installed candidate are read from the
 * .desktop entries live, and a pick is written through xdg-mime so it applies
 * to every app at once. Fonts live in their own surface (the font picker).
 */
SettingsSurface {
    id: root

    backSurface: "appearance"
    rows: [
        { item: browserRow, kind: "app", adjust: function (d) { browserRow.stepChoice(d); }, activate: function () { browserRow.openPicker(); } },
        { item: editorRow, kind: "app", adjust: function (d) { editorRow.stepChoice(d); }, activate: function () { editorRow.openPicker(); } },
        { item: fileManagerRow, kind: "app", adjust: function (d) { fileManagerRow.stepChoice(d); }, activate: function () { fileManagerRow.openPicker(); } },
        { item: videoRow, kind: "app", adjust: function (d) { videoRow.stepChoice(d); }, activate: function () { videoRow.openPicker(); } },
        { item: imageRow, kind: "app", adjust: function (d) { imageRow.stepChoice(d); }, activate: function () { imageRow.openPicker(); } },
        { item: pdfRow, kind: "app", adjust: function (d) { pdfRow.stepChoice(d); }, activate: function () { pdfRow.openPicker(); } },
        { item: cursorRow, kind: "app", adjust: function (d) { root.stepCursor(d); }, activate: function () { cursorDrop.open = !cursorDrop.open; } }
    ]

    glyph: "設"
    title: "SYSTEM"
    showBack: true

    function applyCursor(theme) {
        if (!theme || theme.length === 0)
            return;
        cursorApply.command = ["bash", Config.hyprPath("scripts", "set-default-app.sh"), "cursor", theme];
        cursorApply.running = true;
        root.cursorTheme = theme;
    }

    function stepCursor(dir) {
        if (root.cursorThemes.length === 0)
            return;
        var idx = root.cursorThemes.indexOf(root.cursorTheme);
        if (idx < 0) idx = 0;
        var next = root.cursorThemes[((idx + dir) % root.cursorThemes.length + root.cursorThemes.length) % root.cursorThemes.length];
        root.applyCursor(next);
    }

    //* Cursor theme, read from the compositor's variables.lua.
    property string cursorTheme: ""
    property var cursorThemes: []

    Process {
        id: cursorProbe
        command: ["bash", Config.hyprPath("scripts", "set-default-app.sh"), "--cursors"]
        stdout: StdioCollector {
            onStreamFinished: {
                var lines = this.text.trim().split("\n").filter(function (l) { return l.length > 0; });
                root.cursorTheme = lines.length > 0 ? lines[0] : "";
                root.cursorThemes = lines.slice(1);
            }
        }
    }

    Process {
        id: cursorApply
    }

    Component.onCompleted: cursorProbe.running = true


    //* One row per default-application category. The Hyprland variables.lua
    //* is the source of truth: the row reads its app variable and a pick
    //* writes both that variable and the matching xdg-mime default.
    component AppRow: SettingsRow {
        id: appRow
        property string mime: ""
        property string varKey: ""

        property var candidates: []
        property string currentId: ""
        property string currentCmd: ""
        property string currentLabel: ""
        property string currentIcon: ""

        readonly property string iconSource: appRow.currentIcon.length > 0
            ? Quickshell.iconPath(appRow.currentIcon, "application-x-executable") : ""

        surface: root
        name: ""
        iconImage: appRow.iconSource

        function probe() {
            probeProc.running = true;
        }

        function pick(id) {
            var found = null;
            for (var i = 0; i < appRow.candidates.length; i++)
                if (appRow.candidates[i].id === id)
                    found = appRow.candidates[i];
            var cmd = found ? found.cmd : appRow.currentCmd;
            applyProc.command = ["bash", Config.hyprPath("scripts", "set-default-app.sh"),
                "apply", appRow.mime, id, appRow.varKey, cmd];
            applyProc.running = true;
            appRow.currentId = id;
            appRow.currentCmd = cmd;
            if (found) {
                appRow.currentLabel = found.label;
                appRow.currentIcon = found.icon;
            }
        }

        function openPicker() {
            appDrop.open = !appDrop.open;
        }

        function stepChoice(dir) {
            var ids = [];
            if (appRow.currentId.length > 0)
                ids.push(appRow.currentId);
            for (var i = 0; i < appRow.candidates.length; i++) {
                var id = appRow.candidates[i].id;
                if (id.length > 0 && ids.indexOf(id) < 0)
                    ids.push(id);
            }
            if (ids.length < 2)
                return;
            var idx = ids.indexOf(appRow.currentId);
            if (idx < 0)
                idx = dir > 0 ? -1 : 0;
            appRow.pick(ids[((idx + dir) % ids.length + ids.length) % ids.length]);
        }

        Process {
            id: probeProc
            command: ["bash", Config.hyprPath("scripts", "set-default-app.sh"),
                "--probe", appRow.mime, appRow.varKey]
            stdout: StdioCollector {
                onStreamFinished: {
                    var lines = this.text.trim().split("\n").filter(function (l) { return l.length > 0; });
                    var head = (lines.length > 0 ? lines[0] : "").split("|");
                    appRow.currentCmd = head[0] || "";
                    appRow.currentIcon = head[1] || "";
                    appRow.currentLabel = head[2] || head[0] || "";
                    appRow.currentId = head[3] || "";
                    var out = [];
                    for (var i = 1; i < lines.length; i++) {
                        var t = lines[i].split("\t");
                        if (!t[0])
                            continue;
                        out.push({
                            id: t[0],
                            label: t[1] || t[0].replace(/\.desktop$/, ""),
                            icon: t[2] || "",
                            cmd: t[3] || ""
                        });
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
            options: (appRow.currentLabel.length > 0
                ? [{ label: appRow.currentLabel, value: appRow.currentId.length > 0 ? appRow.currentId : appRow.currentCmd }] : [])
                .concat(appRow.candidates.filter(function (c) {
                    return c.id !== appRow.currentId;
                }).map(function (c) {
                    return { label: c.label, value: c.id };
                }))
            value: appRow.currentId.length > 0 ? appRow.currentId : appRow.currentCmd
            onChipClicked: appDrop.open = !appDrop.open
            onPicked: (v) => appRow.pick(v)
        }
    }

    Column {
        width: parent.width
        spacing: 0

        AppRow {
            id: browserRow
            mime: "x-scheme-handler/https"
            varKey: "browser"
            name: "Web browser"
        }

        AppRow {
            id: editorRow
            mime: "text/plain"
            varKey: "editor"
            name: "Text editor"
        }

        AppRow {
            id: fileManagerRow
            mime: "inode/directory"
            varKey: "fileExplorer"
            name: "File manager"
        }

        AppRow {
            id: videoRow
            mime: "video/mp4"
            varKey: "videoPlayer"
            name: "Video player"
        }

        AppRow {
            id: imageRow
            mime: "image/png"
            varKey: "imageViewer"
            name: "Image viewer"
        }

        AppRow {
            id: pdfRow
            mime: "application/pdf"
            varKey: "pdfViewer"
            name: "PDF viewer"
        }

        SettingsRow {
            id: cursorRow
            surface: root
            name: "Cursor"
            icon: "cursor"
            last: true

            Dropdown {
                id: cursorDrop
                s: root.s
                options: root.cursorThemes.map(function (t) { return { label: t, value: t }; })
                value: root.cursorTheme
                onChipClicked: cursorDrop.open = !cursorDrop.open
                onPicked: (v) => root.applyCursor(v)
            }
        }
    }
}
