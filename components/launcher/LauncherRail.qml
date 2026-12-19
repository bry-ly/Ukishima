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

    Rectangle {
        id: railPane
        anchors.top: parent.top
        anchors.bottom: parent.bottom
        anchors.left: parent.left
        width: 56 * root.s
        radius: 12 * root.s
        color: Theme.frameBg
        border.width: 1
        border.color: Theme.frameBorder

        GlyphIcon {
            anchors.centerIn: parent
            visible: host.pinnedEntries.length === 0
            width: 14 * root.s
            height: 14 * root.s
            opacity: 0.35
            stroke: 2
            name: "pin"
            color: Theme.faint
        }

        ListView {
            id: railList
            anchors.fill: parent
            anchors.topMargin: 8 * root.s
            anchors.bottomMargin: 8 * root.s
            anchors.leftMargin: 8 * root.s
            anchors.rightMargin: 8 * root.s
            spacing: 6 * root.s
            clip: true
            boundsBehavior: Flickable.StopAtBounds
            model: host.pinnedEntries

            delegate: Item {
                id: railEntry
                required property var modelData
                required property int index
                width: railList.width
                height: 38 * root.s

                Rectangle {
                    anchors.fill: parent
                    radius: 9 * root.s
                    color: railArea.containsMouse ? Qt.rgba(0.94, 0.88, 0.84, 0.07) : "transparent"
                    border.width: 0
                }

                LauncherIcon {
                    anchors.centerIn: parent
                    host: root.host
                    entry: railEntry.modelData
                    s: root.s
                    px: 24 * root.s
                    radius: 6 * root.s
                }

                MouseArea {
                    id: railArea
                    anchors.fill: parent
                    hoverEnabled: true
                    acceptedButtons: Qt.LeftButton | Qt.RightButton
                    cursorShape: Qt.PointingHandCursor
                    onClicked: (m) => {
                        if (m.button === Qt.RightButton) {
                            host.togglePin(railEntry.modelData);
                            return;
                        }
                        host.launchEntry(railEntry.modelData);
                    }
                }
            }
        }

        WheelScroller {
            anchors.fill: railList
            s: root.s
            flick: railList
        }
    }

    Item {
        id: rightPane
        anchors.left: railPane.right
        anchors.leftMargin: 10 * root.s
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.bottom: parent.bottom

        SearchField {
            id: search
            anchors.top: parent.top
            anchors.left: parent.left
            anchors.right: parent.right
            s: root.s
            kanji: "探"
            placeholder: "Search apps"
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
            anchors.topMargin: 8 * root.s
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
                anchors.leftMargin: 11 * root.s
                anchors.right: copyHint.left
                anchors.rightMargin: 8 * root.s
                anchors.verticalCenter: parent.verticalCenter
                text: "= " + host.calc.display
                color: Theme.bright
                font.family: Theme.font
                font.pixelSize: 13 * root.s
                font.weight: Font.DemiBold
                elide: Text.ElideRight
            }

            Text {
                id: copyHint
                anchors.right: parent.right
                anchors.rightMargin: 11 * root.s
                anchors.verticalCenter: parent.verticalCenter
                text: host.calcCopied ? "copied" : "↵ copy"
                color: host.calcCopied ? Theme.dim : Theme.vermLit
                font.family: Theme.font
                font.pixelSize: 10.5 * root.s
            }
        }

        Text {
            anchors.centerIn: list
            visible: host.results.length === 0 && !host.calcActive
            text: host.query.length ? "No matches" : "No apps found"
            color: Theme.faint
            font.family: Theme.font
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
            spacing: 4 * root.s
            clip: true
            boundsBehavior: Flickable.StopAtBounds
            model: host.results.length

            delegate: Item {
                id: appRow
                required property int index
                width: list.width
                height: 36 * root.s

                readonly property var entry: host.results[index]
                readonly property bool selected: index === host.selectedIndex
                readonly property bool pinned: host.isPinned(entry)
                readonly property string secondary: host.secondary(entry)

                Rectangle {
                    anchors.fill: parent
                    radius: 8 * root.s
                    color: appRow.selected ? Theme.frameBg
                        : (rowArea.containsMouse ? Qt.rgba(0.94, 0.88, 0.84, 0.03) : "transparent")
                    border.width: appRow.selected ? 1 : 0
                    border.color: Theme.frameBorder
                }

                Rectangle {
                    anchors.left: parent.left
                    anchors.leftMargin: 1 * root.s
                    anchors.verticalCenter: parent.verticalCenter
                    width: appRow.selected ? 2 * root.s : 0
                    height: 18 * root.s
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
                    anchors.leftMargin: 10 * root.s
                    anchors.verticalCenter: parent.verticalCenter
                    host: root.host
                    entry: appRow.entry
                    s: root.s
                    px: 22 * root.s
                    radius: 5 * root.s
                }

                Text {
                    id: nameText
                    anchors.left: parent.left
                    anchors.leftMargin: 40 * root.s
                    anchors.right: secText.left
                    anchors.rightMargin: 8 * root.s
                    anchors.verticalCenter: parent.verticalCenter
                    text: appRow.entry ? appRow.entry.name : ""
                    color: Theme.cream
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
}
