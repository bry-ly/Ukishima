pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import "../../Singletons"

WidgetCard {
    id: root

    SystemClock {
        id: sysClock
        precision: SystemClock.Seconds
    }

    readonly property date now: sysClock.date
    readonly property var loc: Qt.locale("en_US")

    Column {
        anchors.centerIn: parent
        spacing: 1 * root.s

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: {
                var h = root.now.getHours();
                var m = root.now.getMinutes();
                return (h < 10 ? "0" : "") + h + ":" + (m < 10 ? "0" : "") + m;
            }
            color: Theme.cream
            font.family: Theme.fontMono
            font.pixelSize: 34 * root.s
            font.weight: Font.Medium
            font.features: { "tnum": 1 }
        }
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: root.loc.toString(root.now, "dddd d MMMM")
            color: Theme.dim
            font.family: Theme.font
            font.pixelSize: 11 * root.s
            font.weight: Font.Medium
        }
    }
}
