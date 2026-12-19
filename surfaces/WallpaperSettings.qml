pragma ComponentBehavior: Bound

import QtQuick
import "../Singletons"
import "../components"

SettingsSurface {
    id: root

    backSurface: "appcat"

    readonly property var fitOptions: [
        { label: "Cover", value: "crop" },
        { label: "Contain", value: "fit" },
        { label: "Stretch", value: "stretch" },
        { label: "Center", value: "no" }
    ]

    readonly property var transitionOptions: [
        { label: "Wave", value: "wave" },
        { label: "Fade", value: "fade" },
        { label: "Wipe", value: "wipe" },
        { label: "Grow", value: "grow" },
        { label: "Slide", value: "left" },
        { label: "Random", value: "random" },
        { label: "Off", value: "none" }
    ]

    function toggleFolderEdit() {
        if (folderRow.editing) {
            endFolderEdit(false, "");
            return;
        }
        folderRow.editing = true;
        folderField.text = Flags.wallpaperDir;
        Qt.callLater(folderField.forceActiveFocus);
    }

    function endFolderEdit(commit, typed) {
        if (commit) {
            Flags.wallpaperDir = typed.trim();
            Walls.refresh();
        }
        folderRow.editing = false;
        if (folderField.focus)
            folderField.focus = false;
    }

    onActiveChanged: if (!active && folderRow.editing) root.endFolderEdit(false, "");

    rows: [
        { item: folderRow, kind: "text", activate: function () { root.toggleFolderEdit(); } },
        { item: fitRow, kind: "seg", vals: ["crop", "fit", "stretch", "no"], get: function () { return Flags.wallpaperFit; }, set: function (v) { Flags.wallpaperFit = v; Walls.applyFit(v); } },
        { item: transitionRow, kind: "seg", vals: ["wave", "fade", "wipe", "grow", "left", "random", "none"], get: function () { return Flags.wallpaperTransition; }, set: function (v) { Flags.wallpaperTransition = v; Walls.applyTransition(v); } },
        { item: fpsRow, kind: "seg", vals: [15, 24, 30, 60], get: function () { return Flags.wallpaperFps; }, set: function (v) { Flags.wallpaperFps = v; Walls.applyFps(v); } }
    ]

    glyph: "壁"
    title: "WALLPAPER"
    showBack: true

    SettingsSection {
        s: root.s
        text: "Library"
        topPad: 4
    }

    SettingsRow {
        id: folderRow
        surface: root
        name: "Wallpaper folder"
        icon: "folder"
        sub: folderRow.editing ? "" : Walls.wpDir

        property bool editing: false

        Item {
            width: folderRow.editing ? folderRow.width - 58 * root.s : 26 * root.s
            height: 26 * root.s

            TextInput {
                id: folderField
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.rightMargin: 12 * root.s
                anchors.verticalCenter: parent.verticalCenter
                visible: folderRow.editing
                enabled: folderRow.editing
                clip: true
                color: Theme.cream
                font.family: Theme.font
                font.pixelSize: 11 * root.s
                selectByMouse: true
                selectionColor: Theme.verm

                Keys.onPressed: (e) => {
                    if (e.key === Qt.Key_Return || e.key === Qt.Key_Enter) {
                        root.endFolderEdit(true, text);
                        e.accepted = true;
                    } else if (e.key === Qt.Key_Escape) {
                        root.endFolderEdit(false, "");
                        e.accepted = true;
                    }
                }

                Text {
                    anchors.fill: parent
                    verticalAlignment: Text.AlignVCenter
                    visible: folderField.text.length === 0
                    text: Walls.wpDir
                    elide: Text.ElideMiddle
                    color: Theme.faint
                    font.family: Theme.font
                    font.pixelSize: 11 * root.s
                }
            }

            GlyphIcon {
                anchors.centerIn: parent
                visible: !folderRow.editing
                width: 15 * root.s
                height: 15 * root.s
                name: "folder"
                color: folderRow.focused ? Theme.cream : Theme.iconDim
                stroke: 1.7
            }
        }
    }

    SettingsSection {
        s: root.s
        text: "Display"
    }

    SettingsRow {
        id: fitRow
        surface: root
        name: "Fit"
        icon: "scaling"
        sub: "How the wallpaper fills each monitor"

        Dropdown {
            id: fitDrop
            s: root.s
            options: root.fitOptions
            value: Flags.wallpaperFit
            onChipClicked: fitDrop.open = !fitDrop.open
            onPicked: (v) => {
                Flags.wallpaperFit = v;
                Walls.applyFit(v);
            }
        }
    }

    SettingsRow {
        id: transitionRow
        surface: root
        name: "Transition"
        icon: "transition"
        sub: "Animation when the wallpaper changes"

        Dropdown {
            id: transitionDrop
            s: root.s
            options: root.transitionOptions
            value: Flags.wallpaperTransition
            onChipClicked: transitionDrop.open = !transitionDrop.open
            onPicked: (v) => {
                Flags.wallpaperTransition = v;
                Walls.applyTransition(v);
            }
        }
    }

    SettingsSection {
        s: root.s
        text: "Live wallpapers"
    }

    SettingsRow {
        id: fpsRow
        surface: root
        name: "Playback FPS"
        icon: "waves"
        sub: "Cap for motion wallpapers — lower runs cooler"
        last: true

        Dropdown {
            id: fpsDrop
            s: root.s
            options: [
                { label: "15 fps", value: 15 },
                { label: "24 fps", value: 24 },
                { label: "30 fps", value: 30 },
                { label: "60 fps", value: 60 }
            ]
            value: Flags.wallpaperFps
            onChipClicked: fpsDrop.open = !fpsDrop.open
            onPicked: (v) => {
                Flags.wallpaperFps = v;
                Walls.applyFps(v);
            }
        }
    }

}
