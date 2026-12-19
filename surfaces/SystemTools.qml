pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io
import "../Singletons"
import "../components"

/**
 * System tools: default applications for the common file and link types plus
 * the cursor theme. The current handler and every installed candidate are
 * read live from .desktop entries; a pick is written atomically to
 * ~/.config/hypr/variables.lua (and mirrored to xdg-mime for click handlers).
 * Fonts live in their own surface (the font picker).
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
    title: "SYSTEM TOOLS"
    showBack: true

    property string notice: ""
    property bool noticeError: false
    signal refreshRequested()

    function setNotice(text, error) {
        root.notice = text || "";
        root.noticeError = !!error;
    }

    function refreshAll() {
        cursorProbe.running = true;
        root.refreshRequested();
    }

    onActiveChanged: if (active) {
        root.setNotice("", false);
        root.refreshAll();
    }

    function applyCursor(theme) {
        if (!theme || theme.length === 0 || cursorApply.running)
            return;
        cursorApply.pendingTheme = theme;
        cursorApply.command = ["bash", Config.hyprPath("scripts", "set-default-app.sh"), "cursor", theme];
        cursorApply.running = true;
        root.setNotice("Saving cursor…", false);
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
                // The first line is always the current cursorTheme (possibly
                // empty); every following line is an installed theme.
                var raw = String(this.text || "").split("\n");
                var current = raw.length > 0 ? raw[0].trim() : "";
                var themes = [];
                for (var i = 1; i < raw.length; i++) {
                    var line = raw[i].trim();
                    if (line.length > 0)
                        themes.push(line);
                }
                root.cursorTheme = current;
                root.cursorThemes = themes;
            }
        }
    }

    Process {
        id: cursorApply
        property string pendingTheme: ""
        stderr: StdioCollector { id: cursorErr; waitForEnd: true }
        onExited: function (code) {
            if (code === 0) {
                root.cursorTheme = cursorApply.pendingTheme;
                root.setNotice("Cursor updated", false);
            } else {
                var msg = cursorErr.text.trim();
                root.setNotice("Could not update cursor: " + (msg.length > 0 ? msg : "write failed"), true);
            }
        }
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

        property bool applying: false

        function pick(id) {
            if (appRow.applying || id.length === 0 || id === appRow.currentId)
                return;
            var found = null;
            for (var i = 0; i < appRow.candidates.length; i++)
                if (appRow.candidates[i].id === id)
                    found = appRow.candidates[i];
            if (!found)
                return;
            applyProc.pendingId = found.id;
            applyProc.pendingCmd = found.cmd;
            applyProc.pendingLabel = found.label;
            applyProc.pendingIcon = found.icon;
            applyProc.command = ["bash", Config.hyprPath("scripts", "set-default-app.sh"),
                "apply", appRow.mime, found.id, appRow.varKey, found.cmd];
            applyProc.running = true;
            appRow.applying = true;
            root.setNotice("Saving…", false);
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
            property string pendingId: ""
            property string pendingCmd: ""
            property string pendingLabel: ""
            property string pendingIcon: ""
            stderr: StdioCollector { id: appErr; waitForEnd: true }
            onExited: function (code) {
                appRow.applying = false;
                if (code === 0) {
                    appRow.currentId = pendingId;
                    appRow.currentCmd = pendingCmd;
                    appRow.currentLabel = pendingLabel;
                    appRow.currentIcon = pendingIcon;
                    root.setNotice("Saved · reload Hyprland (hyprctl reload) to update keybinds", false);
                } else {
                    var msg = appErr.text.trim();
                    root.setNotice("Could not save: " + (msg.length > 0 ? msg : "update failed"), true);
                }
            }
        }

        Connections {
            target: root
            function onRefreshRequested() {
                if (!appRow.applying)
                    appRow.probe();
            }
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

    Rectangle {
        visible: root.notice.length > 0
        width: parent.width
        height: visible ? noticeText.implicitHeight + 16 * root.s : 0
        radius: 9 * root.s
        color: root.noticeError ? Qt.alpha(Theme.vermLit, 0.12) : Theme.frameBg
        border.width: 1
        border.color: root.noticeError ? Qt.alpha(Theme.vermLit, 0.45) : Theme.hairSoft

        Text {
            id: noticeText
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            anchors.leftMargin: 10 * root.s
            anchors.rightMargin: 10 * root.s
            text: root.notice
            color: root.noticeError ? Theme.vermLit : Theme.subtle
            font.family: Theme.font
            font.pixelSize: 9.5 * root.s
            wrapMode: Text.WordWrap
            lineHeight: 1.15
        }
    }

    Item {
        width: 1
        height: root.notice.length > 0 ? 8 * root.s : 0
    }

    Column {
        width: parent.width
        spacing: 0

        SettingsSection {
            s: root.s
            text: "Default applications"
            topPad: 2
        }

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

        SettingsSection {
            s: root.s
            text: "Pointer"
            visible: Wm.compositor === "hyprland"
        }

        SettingsRow {
            id: cursorRow
            surface: root
            name: "Cursor theme"
            icon: "cursor"
            last: true
            visible: Wm.compositor === "hyprland"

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
