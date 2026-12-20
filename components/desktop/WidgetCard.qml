pragma ComponentBehavior: Bound

import QtQuick
import "../../Singletons"
import ".."

Item {
    id: card

    property real s: 1
    property string title: ""
    property string widgetKey: ""
    property real fracX: 0
    property real fracY: 0
    property real screenW: 1
    property real screenH: 1

    signal moved(real fx, real fy)
    signal closed()

    readonly property bool dragging: headerArea.pressed

    default property alias content: body.data

    Rectangle {
        anchors.fill: parent
        radius: 14 * card.s
        color: Qt.alpha(Theme.cardBot, 0.88)
        border.width: 1
        border.color: Theme.border
    }

    Item {
        id: header
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        height: 26 * card.s

        Grid {
            anchors.left: parent.left
            anchors.leftMargin: 10 * card.s
            anchors.verticalCenter: parent.verticalCenter
            columns: 2
            spacing: 2.5 * card.s

            Repeater {
                model: 6

                Rectangle {
                    width: 2.2 * card.s
                    height: 2.2 * card.s
                    radius: width / 2
                    color: headerArea.containsMouse ? Theme.dim : Theme.faint
                }
            }
        }

        Text {
            anchors.left: parent.left
            anchors.leftMargin: 26 * card.s
            anchors.verticalCenter: parent.verticalCenter
            text: card.title
            color: Theme.subtle
            font.family: Theme.font
            font.pixelSize: 9.5 * card.s
            font.weight: Font.DemiBold
            font.capitalization: Font.AllUpperCase
            font.letterSpacing: 1.2 * card.s
        }

        Item {
            z: 2
            anchors.right: parent.right
            anchors.rightMargin: 6 * card.s
            anchors.verticalCenter: parent.verticalCenter
            width: 20 * card.s
            height: 20 * card.s
            opacity: cardHover.hovered ? 1 : 0.35
            Behavior on opacity { NumberAnimation { duration: Motion.fast } }

            GlyphIcon {
                anchors.fill: parent
                name: "close"
                color: closeArea.containsMouse ? Theme.vermLit : Theme.iconDim
                stroke: 1.8
            }

            MouseArea {
                id: closeArea
                anchors.fill: parent
                anchors.margins: -3 * card.s
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: card.closed()
            }
        }

        MouseArea {
            id: headerArea
            anchors.fill: parent
            cursorShape: pressed ? Qt.ClosedHandCursor : Qt.OpenHandCursor

            property real pressWinX: 0
            property real pressWinY: 0
            property real startFX: 0
            property real startFY: 0

            function winPos(mx, my) {
                var p = card.mapToItem(null, mx, my);
                return p ? Qt.point(p.x, p.y) : Qt.point(mx, my);
            }

            onPressed: (mouse) => {
                var w = winPos(mouse.x, mouse.y);
                pressWinX = w.x;
                pressWinY = w.y;
                startFX = card.fracX;
                startFY = card.fracY;
                card.z = 50;
            }
            onPositionChanged: (mouse) => {
                if (!pressed)
                    return;
                var w = winPos(mouse.x, mouse.y);
                var maxFX = Math.max(0, 1 - card.width / Math.max(1, card.screenW));
                var maxFY = Math.max(0, 1 - card.height / Math.max(1, card.screenH));
                var nfx = startFX + (w.x - pressWinX) / Math.max(1, card.screenW);
                var nfy = startFY + (w.y - pressWinY) / Math.max(1, card.screenH);
                nfx = Math.max(0, Math.min(maxFX, nfx));
                nfy = Math.max(0, Math.min(maxFY, nfy));
                if (!(mouse.modifiers & Qt.AltModifier)) {
                    nfx = Math.round(nfx * card.screenW / 20) * 20 / Math.max(1, card.screenW);
                    nfy = Math.round(nfy * card.screenH / 20) * 20 / Math.max(1, card.screenH);
                    nfx = Math.max(0, Math.min(maxFX, nfx));
                    nfy = Math.max(0, Math.min(maxFY, nfy));
                }
                card.fracX = nfx;
                card.fracY = nfy;
            }
            onReleased: {
                card.z = 0;
                card.moved(card.fracX, card.fracY);
            }
        }
    }

    HoverHandler { id: cardHover }

    Item {
        id: body
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.top: parent.top
        anchors.topMargin: 28 * card.s
    }
}
