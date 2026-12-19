pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Effects
import "../Singletons"

Rectangle {
    id: panel

    property real veilAlpha: 0
    property color edgeColor: Theme.hairSoft
    property bool hairline: true
    property bool shadowed: false
    property real shadowBlur: 0.7
    property real shadowVertical: 3
    property real shadowOpacity: Theme.shadowOpacity

    color: Theme.tileBg
    border.width: hairline ? 1 : 0
    border.color: panel.edgeColor

    layer.enabled: shadowed
    layer.effect: MultiEffect {
        shadowEnabled: true
        shadowColor: Qt.rgba(0, 0, 0, panel.shadowOpacity)
        shadowBlur: panel.shadowBlur
        shadowVerticalOffset: panel.shadowVertical
    }

    Rectangle {
        anchors.fill: parent
        anchors.margins: panel.border.width
        radius: Math.max(0, panel.radius - panel.border.width)
        color: Qt.rgba(0, 0, 0, panel.veilAlpha)
        visible: panel.veilAlpha > 0.001
    }
}
