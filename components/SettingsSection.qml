pragma ComponentBehavior: Bound

import QtQuick
import "../Singletons"

/** Small uppercase group caption used to separate settings sections. */
Item {
    id: root

    property real s: 1
    property string text: ""
    property string hint: ""
    property color color: Theme.faint
    property real topPad: 14
    property real bottomPad: 4

    visible: root.text.length > 0 || root.hint.length > 0
    width: parent ? parent.width : 0
    height: visible
        ? (label.implicitHeight
            + (root.hint.length > 0 ? hintText.implicitHeight + 3 * root.s : 0)
            + (root.topPad + root.bottomPad) * root.s)
        : 0

    Text {
        id: label
        anchors.left: parent.left
        anchors.leftMargin: 4 * root.s
        anchors.top: parent.top
        anchors.topMargin: root.topPad * root.s
        text: root.text
        color: root.color
        font.family: Theme.font
        font.pixelSize: 8.5 * root.s
        font.weight: Font.Bold
        font.letterSpacing: 1.3 * root.s
        font.capitalization: Font.AllUppercase
    }

    Text {
        id: hintText
        visible: root.hint.length > 0
        anchors.left: label.left
        anchors.right: parent.right
        anchors.rightMargin: 14 * root.s
        anchors.top: label.bottom
        anchors.topMargin: 3 * root.s
        text: root.hint
        color: Theme.faint
        font.family: Theme.font
        font.pixelSize: 9.5 * root.s
        wrapMode: Text.WordWrap
        lineHeight: 1.15
    }
}
