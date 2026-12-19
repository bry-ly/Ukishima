pragma ComponentBehavior: Bound

import QtQuick
import "../../Singletons"
import ".."

Item {
    id: root
    anchors.fill: parent
    property var host: null
    readonly property real s: host ? host.s : 1

    readonly property point caretPoint: {
        void host.query;
        void width;
        void height;
        void search.input.width;
        if (!host)
            return Qt.point(0, 0);
        return search.input.mapToItem(host,
            search.input.cursorRectangle.x + search.input.cursorRectangle.width / 2,
            search.input.cursorRectangle.y + search.input.cursorRectangle.height / 2);
    }

    function focusSearch() { search.input.forceActiveFocus(); }
    function revealSelection() { list.positionViewAtIndex(host.selectedIndex, ListView.Contain); }

    SearchField {
        id: search
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        s: root.s * 1.14
        kanji: "探"
        placeholder: "Search apps or calculate"
        counterText: host.results.length + " / " + host.totalCount
        onTextChanged: {
            if (host.query !== text) {
                host.query = text;
                host.selectedIndex = 0;
            }
        }
        onMoved: (d) => host.move(d)
        onAccepted: host.activate()
        onDismissed: host.requestClose()
    }

    Connections {
        target: host
        function onQueryChanged() {
            if (search.text !== host.query)
                search.text = host.query;
        }
    }

    Rectangle {
        id: divider
        anchors.top: search.bottom
        anchors.topMargin: 10 * root.s
        anchors.left: parent.left
        anchors.right: parent.right
        height: 1
        color: Theme.hair
    }

    Item {
        id: calcPanel
        visible: host.calcActive
        anchors.top: divider.bottom
        anchors.topMargin: 8 * root.s
        anchors.left: parent.left
        anchors.right: parent.right
        height: visible ? 50 * root.s : 0

        Rectangle {
            anchors.fill: parent
            radius: 12 * root.s
            color: Theme.frameBg
            border.width: 1
            border.color: Theme.frameBorder
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: host.copyResult()
        }

        Column {
            anchors.left: parent.left
            anchors.leftMargin: 14 * root.s
            anchors.right: copyHint.left
            anchors.rightMargin: 10 * root.s
            anchors.verticalCenter: parent.verticalCenter
            spacing: 2 * root.s

            Text {
                width: parent.width
                text: "= " + host.calc.display
                color: Theme.bright
                font.family: Theme.font
                font.pixelSize: 19 * root.s
                font.weight: Font.DemiBold
                elide: Text.ElideRight
            }
            Text {
                width: parent.width
                text: host.query
                color: Theme.faint
                font.family: Theme.font
                font.pixelSize: 10.5 * root.s
                elide: Text.ElideRight
            }
        }

        Text {
            id: copyHint
            anchors.right: parent.right
            anchors.rightMargin: 14 * root.s
            anchors.verticalCenter: parent.verticalCenter
            text: host.calcCopied ? "copied" : "↵ copy"
            color: host.calcCopied ? Theme.dim : Theme.vermLit
            font.family: Theme.font
            font.pixelSize: 11 * root.s
        }
    }

    Text {
        anchors.centerIn: list
        visible: host.results.length === 0 && !host.calcActive
        text: host.query.length ? "No matches" : "No apps found"
        color: Theme.faint
        font.family: Theme.font
        font.pixelSize: 11.5 * root.s
    }

    ListView {
        id: list
        anchors.top: host.calcActive ? calcPanel.bottom : divider.bottom
        anchors.topMargin: 8 * root.s
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: editStrip.visible ? editStrip.top : (footer.visible ? footer.top : parent.bottom)
        anchors.bottomMargin: 4 * root.s
        spacing: 3 * root.s
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        model: host.results.length

        delegate: Item {
            id: appRow
            required property int index
            width: list.width
            height: 32 * root.s

            readonly property var entry: host.results[index]
            readonly property bool selected: index === host.selectedIndex
            readonly property bool pinned: host.isPinned(entry)
            readonly property string secondary: host.secondary(entry)

            Rectangle {
                anchors.fill: parent
                radius: 8 * root.s
                color: appRow.selected ? Theme.frameBg
                    : (rowArea.containsMouse ? Qt.rgba(0.94, 0.88, 0.84, 0.025) : "transparent")
            }

            Rectangle {
                anchors.left: parent.left
                anchors.leftMargin: 1 * root.s
                anchors.verticalCenter: parent.verticalCenter
                width: appRow.selected ? 2 * root.s : 0
                height: 16 * root.s
                radius: width / 2
                color: Theme.vermLit
                visible: appRow.selected
            }

            MouseArea {
                id: rowArea
                anchors.fill: parent
                hoverEnabled: true
                acceptedButtons: Qt.LeftButton | Qt.RightButton
                cursorShape: Qt.PointingHandCursor
                onPositionChanged: (m) => {
                    var g = rowArea.mapToItem(null, m.x, m.y);
                    if (g.x !== host.lastPointer.x || g.y !== host.lastPointer.y) {
                        host.lastPointer = Qt.point(g.x, g.y);
                        host.selectedIndex = appRow.index;
                    }
                }
                onClicked: (m) => {
                    if (m.button === Qt.RightButton) {
                        host.rowMenu(appRow.entry, appRow.index);
                        return;
                    }
                    host.activateIndex(appRow.index);
                }
            }

            LauncherIcon {
                anchors.left: parent.left
                anchors.leftMargin: 11 * root.s
                anchors.verticalCenter: parent.verticalCenter
                host: root.host
                entry: appRow.entry
                s: root.s
                px: 20 * root.s
                radius: 5 * root.s
            }

            Text {
                id: nameText
                anchors.left: parent.left
                anchors.leftMargin: 39 * root.s
                anchors.right: secText.left
                anchors.rightMargin: 10 * root.s
                anchors.verticalCenter: parent.verticalCenter
                text: appRow.entry ? appRow.entry.name : ""
                color: appRow.selected ? Theme.bright : Theme.cream
                font.family: Theme.font
                font.pixelSize: 12.5 * root.s
                font.weight: appRow.selected ? Font.DemiBold : Font.Normal
                elide: Text.ElideRight
            }

            Text {
                id: secText
                anchors.right: pinGlyph.left
                anchors.rightMargin: 8 * root.s
                anchors.verticalCenter: parent.verticalCenter
                width: Math.min(implicitWidth, list.width * 0.34)
                horizontalAlignment: Text.AlignRight
                visible: text.length > 0
                text: appRow.secondary
                color: appRow.selected ? Theme.dim : Theme.faint
                font.family: Theme.font
                font.pixelSize: 10 * root.s
                elide: Text.ElideRight
            }

            GlyphIcon {
                id: pinGlyph
                anchors.right: parent.right
                anchors.rightMargin: 11 * root.s
                anchors.verticalCenter: parent.verticalCenter
                width: appRow.pinned ? 11 * root.s : 0
                height: 11 * root.s
                visible: appRow.pinned
                opacity: 0.7
                stroke: 2
                name: "pin"
                color: Theme.vermLit
            }
        }
    }

    WheelScroller {
        anchors.fill: list
        s: root.s
        flick: list
    }

    Row {
        id: footer
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 2 * root.s
        spacing: 5 * root.s
        visible: host.query.length === 0 && host.editIndex === -1
        opacity: 0.6

        GlyphIcon {
            anchors.verticalCenter: parent.verticalCenter
            width: 12 * root.s
            height: 12 * root.s
            stroke: 1.7
            name: "download"
            color: Theme.faint
        }
        Text {
            anchors.verticalCenter: parent.verticalCenter
            text: "Drag an AppImage onto the pill"
            color: Theme.faint
            font.family: Theme.font
            font.pixelSize: 10.5 * root.s
        }
    }

    LauncherEditStrip {
        id: editStrip
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        host: root.host
        s: root.s
    }
}
