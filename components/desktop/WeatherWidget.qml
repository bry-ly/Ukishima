pragma ComponentBehavior: Bound

import QtQuick
import "../../Singletons"
import ".."

WidgetCard {
    id: root

    Row {
        anchors.centerIn: parent
        spacing: 14 * root.s

        GlyphIcon {
            anchors.verticalCenter: parent.verticalCenter
            width: 34 * root.s
            height: 34 * root.s
            name: Weather.ready ? Weather.glyphFor(Weather.codeNow, Weather.isDay) : "cloud"
            color: Theme.cream
            stroke: 1.5
        }

        Column {
            anchors.verticalCenter: parent.verticalCenter
            spacing: 1 * root.s

            Text {
                text: Weather.ready ? (Weather.tempNow + "°") : "—"
                color: Theme.cream
                font.family: Theme.fontMono
                font.pixelSize: 26 * root.s
                font.weight: Font.Medium
                font.features: { "tnum": 1 }
            }
            Text {
                text: Weather.ready ? Weather.labelFor(Weather.codeNow) : "Loading"
                color: Theme.dim
                font.family: Theme.font
                font.pixelSize: 11 * root.s
                font.weight: Font.Medium
            }
            Text {
                visible: Weather.ready && Weather.city.length > 0
                text: Weather.city
                color: Theme.faint
                font.family: Theme.font
                font.pixelSize: 9.5 * root.s
                elide: Text.ElideRight
            }
        }
    }
}
