import QtQuick
import "../../Singletons"
import ".."

/**
 * Compact circular tool button used by the settings toolbar. Reachable with
 * Tab, activated with Enter/Space, and ringed like the rows when focused so
 * the toolbar is not a mouse-only dead end.
 */
Item {
    id: root

    property real s: 1
    property string icon: ""
    property string label: ""
    property bool hovered: false

    signal triggered()

    width: 32 * root.s
    height: width
    opacity: enabled ? 1 : 0.32
    activeFocusOnTab: root.enabled

    Accessible.role: Accessible.Button
    Accessible.name: root.label.length > 0 ? root.label : root.icon
    Accessible.onPressAction: if (root.enabled) root.triggered()

    Keys.onReturnPressed: if (root.enabled) root.triggered()
    Keys.onEnterPressed: if (root.enabled) root.triggered()
    Keys.onSpacePressed: if (root.enabled) root.triggered()

    HoverHandler {
        enabled: root.enabled
        onHoveredChanged: root.hovered = hovered
    }

    Rectangle {
        anchors.fill: parent
        radius: width / 2
        color: root.activeFocus ? Qt.alpha(Theme.vermLit, 0.14)
            : (root.hovered ? Qt.alpha(Theme.cream, 0.10) : Theme.frameBg)
        border.width: root.activeFocus ? 1.5 : 1
        border.color: root.activeFocus ? Theme.focusRing : Theme.hairSoft
        Behavior on color { ColorAnimation { duration: Motion.fast } }
    }

    GlyphIcon {
        anchors.centerIn: parent
        width: 15 * root.s
        height: width
        name: root.icon
        color: root.activeFocus || root.hovered ? Theme.cream : Theme.iconDim
        stroke: 2
    }

    MouseArea {
        anchors.fill: parent
        enabled: root.enabled
        cursorShape: Qt.PointingHandCursor
        onClicked: {
            root.forceActiveFocus();
            root.triggered();
        }
    }
}
