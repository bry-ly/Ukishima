import QtQuick
import "../../Singletons"

/**
 * Reference-style switch: a wider track, a round knob and the shell accent.
 * Off keeps a visible outline so the control never dissolves into the card;
 * on fills with the accent. Exposes checkbox semantics for screen readers.
 */
Rectangle {
    id: root

    property real s: parent && parent.s !== undefined ? parent.s : 1
    property bool on: false
    property bool hovered: false
    property bool pressed: false

    /** Nearest ancestor row's label, so the switch announces what it toggles. */
    readonly property string accessibleLabel: {
        var p = root.parent;
        while (p) {
            if (p.label !== undefined && String(p.label).length > 0)
                return String(p.label);
            if (p.name !== undefined && String(p.name).length > 0)
                return String(p.name);
            p = p.parent;
        }
        return "Toggle";
    }

    signal toggled()

    width: 40 * root.s
    height: 22 * root.s
    radius: 999
    color: root.on ? Theme.vermLit : Qt.alpha(Theme.cream, root.hovered ? 0.22 : 0.16)
    border.width: root.on ? 0 : 1
    border.color: root.on ? "transparent" : Qt.alpha(Theme.cream, 0.55)
    Behavior on color { ColorAnimation { duration: Motion.fast } }

    Accessible.role: Accessible.CheckBox
    Accessible.name: root.accessibleLabel
    Accessible.checkable: true
    Accessible.checked: root.on
    Accessible.onToggleAction: root.toggled()

    HoverHandler {
        onHoveredChanged: root.hovered = hovered
    }

    Rectangle {
        anchors.verticalCenter: parent.verticalCenter
        width: 16 * root.s
        height: 16 * root.s
        radius: width / 2
        color: Theme.cream
        x: root.on ? root.width - width - 3 * root.s : 3 * root.s
        scale: root.pressed ? 0.88 : 1
        Behavior on x { NumberAnimation { duration: Motion.fast; easing.type: Easing.OutCubic } }
        Behavior on scale { NumberAnimation { duration: Motion.fast } }
    }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onPressed: root.pressed = true
        onReleased: root.pressed = false
        onCanceled: root.pressed = false
        onClicked: root.toggled()
    }
}
