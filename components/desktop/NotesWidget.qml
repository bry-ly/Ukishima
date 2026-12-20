pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io
import "../../Singletons"

WidgetCard {
    id: root

    property bool loaded: false

    readonly property string notesPath: (Quickshell.env("XDG_STATE_HOME") || (Quickshell.env("HOME") + "/.local/state")) + "/atoll/notes.txt"

    FileView {
        id: file
        path: root.notesPath
        blockLoading: false
        printErrors: false

        onLoaded: {
            edit.text = file.text() || "";
            root.loaded = true;
        }
        onLoadFailed: function (error) {
            root.loaded = true;
        }
    }

    Timer {
        id: saveTimer
        interval: 600
        onTriggered: if (root.loaded) file.setText(edit.text)
    }

    TextEdit {
        id: edit
        anchors.fill: parent
        anchors.margins: 10 * root.s
        color: Theme.cream
        font.family: Theme.font
        font.pixelSize: 11.5 * root.s
        wrapMode: TextEdit.Wrap
        selectByMouse: true
        selectionColor: Theme.verm
        onTextChanged: if (root.loaded) saveTimer.restart()
    }
}
