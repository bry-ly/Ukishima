pragma ComponentBehavior: Bound

import QtQuick
import "../../Singletons"
import ".."

Item {
    id: root
    anchors.fill: parent
    property var host: null
    readonly property real s: host ? host.s : 1
    readonly property int columns: 4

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
    function revealSelection() { grid.positionViewAtIndex(host.selectedIndex, GridView.Contain); }

    function step(dx, dy) {
        const n = host.results.length;
        if (n === 0)
            return;
        const cols = root.columns;
        const cur = Math.max(0, Math.min(n - 1, host.selectedIndex));
        if (dy !== 0) {
            const rows = Math.ceil(n / cols);
            const row = Math.floor(cur / cols);
            const col = cur % cols;
            const nr = Math.max(0, Math.min(rows - 1, row + dy));
            let idx = nr * cols + col;
            if (idx >= n)
                idx = n - 1;
            host.select(idx);
            return;
        }
        if (dx !== 0) {
            const rowStart = Math.floor(cur / cols) * cols;
            const rowCount = Math.min(cols, n - rowStart);
            const col = cur - rowStart;
            const nc = ((col + dx) % rowCount + rowCount) % rowCount;
            host.select(rowStart + nc);
        }
    }

    SearchField {
        id: search
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        s: root.s
        axisNav: true
        kanji: "探"
        placeholder: "Search apps"
        counterText: host.results.length + " / " + host.totalCount
        onTextChanged: {
            if (host.query !== text) {
                host.query = text;
                host.selectedIndex = 0;
            }
        }
        onMovedAxis: (dx, dy) => host.moveAxis(dx, dy)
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
        anchors.topMargin: 8 * root.s
        anchors.left: parent.left
        anchors.right: parent.right
        height: 1
        color: Theme.hair
    }

    Item {
        id: calcBanner
        visible: host.calcActive
        anchors.top: divider.bottom
        anchors.topMargin: 6 * root.s
        anchors.left: parent.left
        anchors.right: parent.right
        height: visible ? 36 * root.s : 0

        Rectangle {
            anchors.fill: parent
            radius: 9 * root.s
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
            anchors.leftMargin: 12 * root.s
            anchors.right: copyHint.left
            anchors.rightMargin: 8 * root.s
            anchors.verticalCenter: parent.verticalCenter
            text: "= " + host.calc.display
            color: Theme.bright
            font.family: Theme.font
            font.pixelSize: 13.5 * root.s
            font.weight: Font.DemiBold
            elide: Text.ElideRight
        }

        Text {
            id: copyHint
            anchors.right: parent.right
            anchors.rightMargin: 12 * root.s
            anchors.verticalCenter: parent.verticalCenter
            text: host.calcCopied ? "copied" : "↵ copy"
            color: host.calcCopied ? Theme.dim : Theme.vermLit
            font.family: Theme.font
            font.pixelSize: 10.5 * root.s
        }
    }

    Text {
        anchors.centerIn: grid
        visible: host.results.length === 0 && !host.calcActive
        text: host.query.length ? "No matches" : "No apps found"
        color: Theme.faint
        font.family: Theme.font
        font.pixelSize: 10.5 * root.s
    }

    GridView {
        id: grid
        anchors.top: host.calcActive ? calcBanner.bottom : divider.bottom
        anchors.topMargin: 6 * root.s
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: editStrip.visible ? editStrip.top : (footer.visible ? footer.top : parent.bottom)
        anchors.bottomMargin: 4 * root.s
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        cellWidth: width / root.columns
        cellHeight: 80 * root.s
        model: host.results.length

        delegate: Item {
            id: tile
            required property int index
            width: grid.cellWidth
            height: grid.cellHeight

            readonly property var entry: host.results[index]
            readonly property bool selected: index === host.selectedIndex
            readonly property bool pinned: host.isPinned(entry)

            Rectangle {
                anchors.fill: parent
                anchors.margins: 4 * root.s
                radius: 12 * root.s
                color: tile.selected ? Theme.frameBg
                    : (tileArea.containsMouse ? Qt.rgba(0.94, 0.88, 0.84, 0.03) : "transparent")
                border.width: tile.selected ? 1 : 0
                border.color: Qt.alpha(Theme.vermLit, 0.55)
            }

            MouseArea {
                id: tileArea
                anchors.fill: parent
                hoverEnabled: true
                acceptedButtons: Qt.LeftButton | Qt.RightButton
                cursorShape: Qt.PointingHandCursor
                onPositionChanged: (m) => {
                    var g = tileArea.mapToItem(null, m.x, m.y);
                    if (g.x !== host.lastPointer.x || g.y !== host.lastPointer.y) {
                        host.lastPointer = Qt.point(g.x, g.y);
                        host.selectedIndex = tile.index;
                    }
                }
                onClicked: (m) => {
                    if (m.button === Qt.RightButton) {
                        host.rowMenu(tile.entry, tile.index);
                        return;
                    }
                    if (host.editIndex === tile.index && host.editEntry === tile.entry)
                        return;
                    host.activateIndex(tile.index);
                }
            }

            Column {
                anchors.centerIn: parent
                width: parent.width - 12 * root.s
                spacing: 6 * root.s

                LauncherIcon {
                    anchors.horizontalCenter: parent.horizontalCenter
                    host: root.host
                    entry: tile.entry
                    s: root.s
                    px: 32 * root.s
                    radius: 8 * root.s
                }

                Text {
                    width: parent.width
                    horizontalAlignment: Text.AlignHCenter
                    text: tile.entry ? tile.entry.name : ""
                    color: Theme.cream
                    font.family: Theme.font
                    font.pixelSize: 10.5 * root.s
                    font.weight: tile.selected ? Font.DemiBold : Font.Normal
                    elide: Text.ElideRight
                    maximumLineCount: 1
                }
            }

            GlyphIcon {
                anchors.top: parent.top
                anchors.right: parent.right
                anchors.topMargin: 9 * root.s
                anchors.rightMargin: 10 * root.s
                width: 10 * root.s
                height: 10 * root.s
                visible: tile.pinned
                opacity: 0.7
                stroke: 2
                name: "pin"
                color: Theme.vermLit
            }
        }
    }

    WheelScroller {
        anchors.fill: grid
        s: root.s
        flick: grid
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
            text: "Drag an AppImage onto the pill · arrows navigate"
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
