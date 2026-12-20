import QtQuick
import "../Singletons"

Item {
    id: head

    property real s: 1
    property string title: ""
    property bool showBack: false
    property var pal: null

    readonly property color ink: head.pal ? head.pal.ink : Theme.cream
    readonly property color subInk: head.pal ? head.pal.sub : Theme.subtle
    readonly property color iconInk: head.pal ? head.pal.sub : Theme.iconDim

    width: parent ? parent.width : 0
    height: 22 * head.s

    readonly property real bareLabelInset: 12

    Text {
        id: headTitle
        anchors.left: parent.left
        anchors.leftMargin: head.bareLabelInset * head.s
        anchors.verticalCenter: parent.verticalCenter
        text: head.title
        color: head.subInk
        font.family: Theme.font
        font.pixelSize: 10 * head.s
        font.weight: Font.DemiBold
        font.capitalization: Font.AllUppercase
        font.letterSpacing: 1.6 * head.s
    }

    GlyphIcon {
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        width: 16 * head.s
        height: 16 * head.s
        name: head.showBack ? "chevron-left" : "cog"
        color: head.iconInk
        stroke: head.showBack ? 2.2 : 1.7
    }
}
