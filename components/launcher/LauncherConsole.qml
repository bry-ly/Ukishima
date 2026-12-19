pragma ComponentBehavior: Bound

import QtQuick
import "../../Singletons"
import ".."

Item {
    id: root
    anchors.fill: parent
    property var host: null
    readonly property real s: host ? host.s : 1

    function pad(n) {
        return n < 10 ? "0" + n : String(n);
    }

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

    Item {
        id: header
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        height: 13 * root.s

        Text {
            anchors.left: parent.left
            anchors.leftMargin: 2 * root.s
            anchors.verticalCenter: parent.verticalCenter
            text: "LAUNCHER // INDEX"
            color: Theme.faint
            font.family: Theme.fontMono
            font.pixelSize: 8.5 * root.s
            font.weight: Font.Bold
            font.letterSpacing: 1.2 * root.s
            opacity: 0.8
        }

        Text {
            anchors.right: parent.right
            anchors.rightMargin: 2 * root.s
            anchors.verticalCenter: parent.verticalCenter
            text: "[" + root.pad(host.totalCount) + " APPS]"
            color: Theme.faint
            font.family: Theme.fontMono
            font.pixelSize: 8.5 * root.s
            font.weight: Font.Bold
            font.letterSpacing: 1.2 * root.s
            opacity: 0.8
        }
    }

    SearchField {
        id: search
        anchors.top: header.bottom
        anchors.topMargin: 4 * root.s
        anchors.left: parent.left
        anchors.right: parent.right
        s: root.s
        fontFamily: Theme.fontMono
        kanji: "探"
        placeholder: "search.apps"
        counterText: root.pad(host.results.length) + "/" + root.pad(host.totalCount)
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
        anchors.topMargin: 7 * root.s
        anchors.left: parent.left
        anchors.right: parent.right
        height: 1
        color: Theme.hair
    }

    Item {
        id: calcRow
        visible: host.calcActive
        anchors.top: divider.bottom
        anchors.topMargin: 6 * root.s
        anchors.left: parent.left
        anchors.right: parent.right
        height: visible ? 32 * root.s : 0

        Rectangle {
            anchors.fill: parent
            radius: 7 * root.s
            color: Theme.frameBg
            border.width: 1
            border.color: Theme.frameBorder
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: host.copyResult()
        }

        Text {
            anchors.left: parent.left
            anchors.leftMargin: 10 * root.s
            anchors.right: copyHint.left
            anchors.rightMargin: 8 * root.s
            anchors.verticalCenter: parent.verticalCenter
            text: "= " + host.calc.display
            color: Theme.bright
            font.family: Theme.fontMono
            font.pixelSize: 13 * root.s
            font.weight: Font.DemiBold
            elide: Text.ElideRight
        }

        Text {
            id: copyHint
            anchors.right: parent.right
            anchors.rightMargin: 10 * root.s
            anchors.verticalCenter: parent.verticalCenter
            text: host.calcCopied ? "COPIED" : "↵ COPY"
            color: host.calcCopied ? Theme.dim : Theme.vermLit
            font.family: Theme.fontMono
            font.pixelSize: 9.5 * root.s
            font.weight: Font.Bold
            font.letterSpacing: 0.6 * root.s
        }
    }

    Text {
        anchors.centerIn: list
        visible: host.results.length === 0 && !host.calcActive
        text: host.query.length ? "// no matches" : "// no apps"
        color: Theme.faint
        font.family: Theme.fontMono
        font.pixelSize: 10.5 * root.s
    }

    ListView {
        id: list
        anchors.top: host.calcActive ? calcRow.bottom : divider.bottom
        anchors.topMargin: 6 * root.s
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: editStrip.visible ? editStrip.top : (footer.visible ? footer.top : parent.bottom)
        anchors.bottomMargin: 4 * root.s
        spacing: 2 * root.s
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        model: host.results.length

        delegate: Item {
            id: appRow
            required property int index
            width: list.width
            height: 27 * root.s

            readonly property var entry: host.results[index]
            readonly property bool selected: index === host.selectedIndex
            readonly property bool pinned: host.isPinned(entry)
            readonly property string secondary: host.secondary(entry)

            Rectangle {
                anchors.fill: parent
                radius: 5 * root.s
                color: appRow.selected ? Theme.frameBg
                    : (rowArea.containsMouse ? Qt.rgba(0.94, 0.88, 0.84, 0.025) : "transparent")
            }

            Rectangle {
                anchors.left: parent.left
                anchors.verticalCenter: parent.verticalCenter
                width: appRow.selected ? 2 * root.s : 0
                height: 14 * root.s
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

            Text {
                anchors.left: parent.left
                anchors.leftMargin: 10 * root.s
                anchors.verticalCenter: parent.verticalCenter
                width: 22 * root.s
                text: root.pad(appRow.index + 1)
                color: appRow.selected ? Theme.vermLit : Theme.faint
                opacity: appRow.selected ? 1 : 0.75
                font.family: Theme.fontMono
                font.pixelSize: 9.5 * root.s
                font.features: { "tnum": 1 }
            }

            LauncherIcon {
                anchors.left: parent.left
                anchors.leftMargin: 34 * root.s
                anchors.verticalCenter: parent.verticalCenter
                host: root.host
                entry: appRow.entry
                s: root.s
                px: 17 * root.s
                radius: 4 * root.s
            }

            Text {
                id: pinText
                anchors.right: secText.left
                anchors.rightMargin: 8 * root.s
                anchors.verticalCenter: parent.verticalCenter
                width: appRow.pinned ? implicitWidth : 0
                visible: appRow.pinned
                text: "PIN"
                color: Theme.vermLit
                font.family: Theme.fontMono
                font.pixelSize: 8 * root.s
                font.weight: Font.Bold
                font.letterSpacing: 0.8 * root.s
            }

            Text {
                id: nameText
                anchors.left: parent.left
                anchors.leftMargin: 58 * root.s
                anchors.right: pinText.left
                anchors.rightMargin: 8 * root.s
                anchors.verticalCenter: parent.verticalCenter
                text: appRow.entry ? appRow.entry.name : ""
                color: appRow.selected ? Theme.bright : Theme.cream
                font.family: Theme.fontMono
                font.pixelSize: 11.5 * root.s
                font.weight: appRow.selected ? Font.DemiBold : Font.Normal
                elide: Text.ElideRight
            }

            Text {
                id: secText
                anchors.right: parent.right
                anchors.rightMargin: 9 * root.s
                anchors.verticalCenter: parent.verticalCenter
                width: Math.min(implicitWidth, list.width * 0.34)
                horizontalAlignment: Text.AlignRight
                visible: text.length > 0
                text: appRow.secondary ? appRow.secondary.toUpperCase() : ""
                color: appRow.selected ? Theme.dim : Theme.faint
                font.family: Theme.fontMono
                font.pixelSize: 8.5 * root.s
                elide: Text.ElideRight
            }
        }
    }

    WheelScroller {
        anchors.fill: list
        s: root.s
        flick: list
    }

    Text {
        id: footer
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 2 * root.s
        visible: host.editIndex === -1
        opacity: 0.62
        text: root.pad(Math.min(host.selectedIndex + 1, host.results.length)) + "/" + root.pad(host.results.length)
            + "  ↵ launch · right-click pin · esc close"
        color: Theme.faint
        font.family: Theme.fontMono
        font.pixelSize: 9 * root.s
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
