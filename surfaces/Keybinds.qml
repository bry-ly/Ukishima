pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import Quickshell
import Quickshell.Io
import "../Singletons"
import "../components"

/**
 * Keybindings cheatsheet: every bind Hyprland reports, grouped by submap and
 * searchable. Read-only; it is the `keybinds` surface (`page keybinds`).
 */
PillSurface {
    id: root

    mTop: 14
    mLeft: 18
    mRight: 18
    mBottom: 14

    implicitHeight: content.implicitHeight

    property string screenName: ""
    property string query: ""
    property var binds: []

    function focusField() {
        searchField.forceActiveFocus();
    }

    readonly property string emptyText: {
        if (root.query.length > 0)
            return "No matching binds";
        if (Wm.compositor !== "hyprland")
            return "Keybindings are read from Hyprland";
        return "No binds reported";
    }

    //* hyprctl's modmask bits.
    readonly property var modNames: [
        { bit: 1, name: "SHIFT" },
        { bit: 2, name: "CAPS" },
        { bit: 4, name: "CTRL" },
        { bit: 8, name: "ALT" },
        { bit: 16, name: "MOD2" },
        { bit: 32, name: "MOD3" },
        { bit: 64, name: "SUPER" },
        { bit: 128, name: "MOD5" }
    ]

    function modLabel(mask) {
        var out = [];
        for (var i = 0; i < root.modNames.length; i++)
            if (mask & root.modNames[i].bit)
                out.push(root.modNames[i].name);
        return out.join(" + ");
    }

    function keyLabel(b) {
        if (b.mouse) {
            var buttons = { 272: "Left click", 273: "Right click", 274: "Middle click", 275: "Side click", 276: "Extra click" };
            return buttons[b.keycode] || ("Mouse " + b.keycode);
        }
        var k = String(b.key || "");
        var map = {
            Left: "←", Right: "→", Up: "↑", Down: "↓",
            Return: "⏎", Space: "Space", Tab: "Tab", Escape: "Esc",
            BackSpace: "⌫", Delete: "Del", Home: "Home", End: "End",
            Page_Up: "PgUp", Page_Down: "PgDn", Print: "PrtSc",
            comma: ",", period: ".", slash: "/", minus: "-", equal: "=",
            bracketleft: "[", bracketright: "]", semicolon: ";", apostrophe: "'",
            grave: "`", backslash: "\\"
        };
        if (map[k] !== undefined)
            return map[k];
        return k.length === 1 ? k.toUpperCase() : k;
    }

    function actionLabel(b) {
        var description = String(b.description || "").trim();
        if (description.length > 0)
            return description;
        var raw = String(b.dispatcher || "");
        var m = raw.match(/^HL\.Dispatcher\((.*)\)$/);
        if (!m && (/^function:/.test(raw) || raw === "__lua"))
            return "Lua action";
        var d = m ? m[1] : raw;
        //* Hyprland's Lua config serializes bind args as opaque numeric
        //* registry indices, not the command/argument text. Never show those
        //* as if they were names; descriptions come from the bind options.
        var arg = String(b.arg === undefined || b.arg === null ? "" : b.arg).trim();
        if (/^\d+$/.test(arg))
            arg = "";
        var labels = {
            exec_cmd: "Run command",
            resize: "Resize window",
            focus: "Focus",
            move: "Move window",
            submap: "Submap",
            layout: "Layout action",
            fullscreen: "Fullscreen",
            pin: "Pin window",
            close: "Close window",
            cycle_next: "Cycle window",
            next: "Next",
            prev: "Previous",
            drag: "Drag window",
            center: "Center window",
            lock: "Lock group",
            toggle: "Toggle",
            dpms: "Display power"
        };
        d = labels[d] || d || "Action";
        return d + (arg.length > 0 ? "  " + arg : "");
    }

    function bindLabel(b) {
        var mods = root.modLabel(b.modmask);
        return (mods.length > 0 ? mods + " + " : "") + root.keyLabel(b);
    }

    /**
     * Flat list of section headers and rows: binds grouped by submap (global
     * first), filtered by the query, each group sorted by the printed combo.
     */
    readonly property var model: {
        var q = root.query.trim().toLowerCase();
        var groups = {};
        var order = [];
        for (var i = 0; i < root.binds.length; i++) {
            var b = root.binds[i];
            if (!b)
                continue;
            var key = root.bindLabel(b);
            var act = root.actionLabel(b);
            if (q.length > 0 && (key + " " + act).toLowerCase().indexOf(q) < 0)
                continue;
            var sub = b.submap && b.submap.length > 0 ? b.submap : "global";
            if (!groups[sub]) {
                groups[sub] = [];
                order.push(sub);
            }
            groups[sub].push({ key: key, action: act });
        }
        order.sort(function (a, b) {
            if (a === "global") return -1;
            if (b === "global") return 1;
            return a < b ? -1 : 1;
        });
        var out = [];
        for (var j = 0; j < order.length; j++) {
            var rows = groups[order[j]];
            rows.sort(function (a, b) { return a.key < b.key ? -1 : (a.key > b.key ? 1 : 0); });
            out.push({ header: order[j].toUpperCase(), count: rows.length });
            for (var k = 0; k < rows.length; k++)
                out.push(rows[k]);
        }
        return out;
    }

    Process {
        id: bindsProc
        command: ["hyprctl", "-j", "binds"]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    root.binds = JSON.parse(this.text) || [];
                } catch (e) {
                    root.binds = [];
                }
            }
        }
    }

    onActiveChanged: {
        if (active) {
            root.query = "";
            searchField.text = "";
            bindsProc.running = false;
            if (Wm.compositor === "hyprland")
                bindsProc.running = true;
            Qt.callLater(root.focusField);
        } else {
            bindsProc.running = false;
        }
    }

    Column {
        id: content
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        spacing: 0

        Item {
            width: parent.width
            height: 22 * root.s

            Row {
                anchors.left: parent.left
                anchors.verticalCenter: parent.verticalCenter
                spacing: 8 * root.s

                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    visible: Flags.showGlyphs
                    text: "鍵"
                    color: Theme.cream
                    font.family: Theme.fontJp
                    font.weight: Theme.fontJpWeight
                    font.pixelSize: 16 * root.s
                }
                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    text: "KEYBINDS"
                    color: Theme.subtle
                    font.family: Theme.font
                    font.pixelSize: 10 * root.s
                    font.weight: Font.DemiBold
                    font.capitalization: Font.AllUppercase
                    font.letterSpacing: 1.6 * root.s
                }
            }

            Text {
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                text: Wm.compositor === "hyprland" ? (root.binds.length + " binds") : "HYPRLAND ONLY"
                color: Theme.dim
                font.family: Theme.font
                font.pixelSize: 9.5 * root.s
                font.weight: Font.Bold
                font.capitalization: Font.AllUppercase
                font.letterSpacing: 1.1 * root.s
            }
        }

        Item {
            width: parent.width
            height: 30 * root.s

            TextField {
                id: searchField
                anchors.left: parent.left
                anchors.leftMargin: 4 * root.s
                anchors.right: parent.right
                anchors.rightMargin: 4 * root.s
                anchors.verticalCenter: parent.verticalCenter
                background: null
                padding: 0
                color: Theme.cream
                font.family: Theme.font
                font.pixelSize: 13 * root.s
                placeholderText: "search binds"
                placeholderTextColor: Theme.faint
                selectByMouse: true
                selectionColor: Theme.verm
                onTextChanged: root.query = text
                Keys.onDownPressed: (e) => { listFlick.contentY = Math.min(listFlick.contentHeight - listFlick.height, listFlick.contentY + 40 * root.s); e.accepted = true; }
                Keys.onUpPressed: (e) => { listFlick.contentY = Math.max(0, listFlick.contentY - 40 * root.s); e.accepted = true; }
                Keys.onEscapePressed: (e) => { if (text.length > 0) { text = ""; e.accepted = true; } }
            }
        }

        Item {
            width: parent.width
            height: 8 * root.s
        }

        Item {
            id: listWrap
            width: parent.width
            height: listFlick.height

            Flickable {
                id: listFlick
                width: parent.width
                height: Math.min(listCol.implicitHeight, 360 * root.s)
                contentHeight: listCol.implicitHeight
                clip: true
                boundsBehavior: Flickable.StopAtBounds

                Column {
                    id: listCol
                    width: parent.width
                    spacing: 1 * root.s

                Repeater {
                    model: root.model

                    delegate: Item {
                        id: entry
                        required property var modelData
                        readonly property bool section: modelData.header !== undefined
                        width: listCol.width
                        height: section ? 24 * root.s : 18 * root.s

                        Text {
                            visible: entry.section
                            anchors.left: parent.left
                            anchors.bottom: parent.bottom
                            anchors.bottomMargin: 3 * root.s
                            text: (entry.modelData.header || "") + "   " + (entry.modelData.count || 0)
                            color: Theme.dim
                            font.family: Theme.fontMono
                            font.pixelSize: 8.5 * root.s
                            font.letterSpacing: 1.1 * root.s
                        }

                        Text {
                            visible: !entry.section
                            anchors.left: parent.left
                            anchors.verticalCenter: parent.verticalCenter
                            width: 176 * root.s
                            text: entry.section ? "" : (entry.modelData.key || "")
                            color: Theme.cream
                            font.family: Theme.fontMono
                            font.pixelSize: 9.5 * root.s
                            elide: Text.ElideRight
                        }

                        Text {
                            visible: !entry.section
                            anchors.left: parent.left
                            anchors.leftMargin: 186 * root.s
                            anchors.right: parent.right
                            anchors.verticalCenter: parent.verticalCenter
                            text: entry.section ? "" : (entry.modelData.action || "")
                            color: Theme.subtle
                            font.family: Theme.font
                            font.pixelSize: 10.5 * root.s
                            elide: Text.ElideRight
                        }
                    }
                }

                Item {
                    width: parent.width
                    height: visible ? 40 * root.s : 0
                    visible: root.model.length === 0

                    Text {
                        anchors.centerIn: parent
                        text: root.emptyText
                        color: Theme.faint
                        font.family: Theme.font
                        font.pixelSize: 11 * root.s
                    }
                }
            }
        }

            WheelScroller {
                anchors.fill: parent
                s: root.s
                flick: listFlick
            }
        }
    }
}
