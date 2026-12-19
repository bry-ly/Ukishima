pragma ComponentBehavior: Bound

import QtQuick
import "../../Singletons"
import ".."

Item {
    id: root

    property var host: null
    property real s: 1
    property bool armed: false
    readonly property bool active: !!host && host.editIndex >= 0 && !!host.editEntry

    visible: root.active
    height: root.active ? 40 * root.s : 0

    onActiveChanged: {
        if (active) {
            armed = false;
            Qt.callLater(function() {
                if (!root.active || !root.host || !root.host.editEntry)
                    return;
                nameEdit.text = root.host.editEntry.name;
                nameEdit.selectAll();
                nameEdit.forceActiveFocus();
            });
        } else {
            armed = false;
        }
    }

    Connections {
        target: host

        function onEditEntryChanged() {
            if (!root.active || !root.host || !root.host.editEntry)
                return;
            root.armed = false;
            nameEdit.text = root.host.editEntry.name;
            nameEdit.selectAll();
            nameEdit.forceActiveFocus();
        }

        function onEditIndexChanged() {
            if (root.host.editIndex < 0)
                root.armed = false;
        }
    }

    Rectangle {
        anchors.fill: parent
        radius: 9 * root.s
        color: Theme.frameBg
        border.width: 1
        border.color: Theme.frameBorder
    }

    Item {
        anchors.fill: parent
        anchors.leftMargin: 11 * root.s
        anchors.rightMargin: 9 * root.s

        Text {
            id: label
            anchors.left: parent.left
            anchors.verticalCenter: parent.verticalCenter
            text: "EDIT"
            color: Theme.faint
            font.family: Theme.fontMono
            font.pixelSize: 9 * root.s
            font.weight: Font.Bold
            font.letterSpacing: 1.1 * root.s
        }

        TextInput {
            id: nameEdit
            anchors.left: label.right
            anchors.leftMargin: 10 * root.s
            anchors.right: saveHint.left
            anchors.rightMargin: 8 * root.s
            anchors.verticalCenter: parent.verticalCenter
            height: 24 * root.s
            color: Theme.bright
            font.family: Theme.font
            font.pixelSize: 12.5 * root.s
            selectByMouse: true
            clip: true
            selectionColor: Theme.verm
            verticalAlignment: TextInput.AlignVCenter
            Keys.onEscapePressed: (e) => {
                root.host.cancelEdit();
                e.accepted = true;
            }
            onEditingFinished: {
                if (!root.active || !root.host || !root.host.editEntry)
                    return;
                root.host.commitRename(root.host.editEntry, nameEdit.text);
            }
        }

        Text {
            id: saveHint
            anchors.right: trash.left
            anchors.rightMargin: 12 * root.s
            anchors.verticalCenter: parent.verticalCenter
            text: "↵ save"
            color: Theme.vermLit
            font.family: Theme.font
            font.pixelSize: 10 * root.s
        }

        GlyphIcon {
            id: trash
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            width: 15 * root.s
            height: 15 * root.s
            stroke: 2
            name: "trash"
            color: root.armed ? "#e0533f" : Theme.dim

            MouseArea {
                anchors.fill: parent
                anchors.margins: -7 * root.s
                cursorShape: Qt.PointingHandCursor
                onClicked: {
                    if (!root.active || !root.host.editEntry)
                        return;
                    if (!root.armed) {
                        root.armed = true;
                        return;
                    }
                    root.host.removeAppImage(root.host.editEntry);
                }
            }
        }
    }
}
