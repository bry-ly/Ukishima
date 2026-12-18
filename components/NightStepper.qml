import QtQuick
import "../Singletons"

Item {
    id: stepper

    property real s: 1
    property string label: ""
    property int minutes: 0
    signal stepped(int delta)

    height: 30 * s

    Text {
        anchors.left: parent.left
        anchors.verticalCenter: parent.verticalCenter
        text: stepper.label
        color: Theme.faint
        font.family: Theme.font
        font.pixelSize: 9 * s
        font.weight: Font.DemiBold
        font.capitalization: Font.AllUppercase
        font.letterSpacing: 0.7 * s
    }

    Row {
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        spacing: 4 * s

        Item {
            anchors.verticalCenter: parent.verticalCenter
            width: 12 * s
            height: 12 * s

            GlyphIcon {
                anchors.fill: parent
                name: "chevron-left"
                color: stepperLeft.containsMouse ? Theme.cream : Theme.dim
                stroke: 2.2
            }

            MouseArea {
                id: stepperLeft
                anchors.fill: parent
                anchors.margins: -6 * s
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                Accessible.role: Accessible.Button
                Accessible.name: "Earlier " + stepper.label
                onClicked: stepper.stepped(-15)
            }
        }

        Text {
            anchors.verticalCenter: parent.verticalCenter
            text: NightLight.hhmm(stepper.minutes)
            color: Theme.cream
            font.family: Theme.fontMono
            font.pixelSize: 10.5 * s
            font.weight: Font.DemiBold
            font.features: { "tnum": 1 }
        }

        Item {
            anchors.verticalCenter: parent.verticalCenter
            width: 12 * s
            height: 12 * s

            GlyphIcon {
                anchors.fill: parent
                name: "chevron-right"
                color: stepperRight.containsMouse ? Theme.cream : Theme.dim
                stroke: 2.2
            }

            MouseArea {
                id: stepperRight
                anchors.fill: parent
                anchors.margins: -6 * s
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                Accessible.role: Accessible.Button
                Accessible.name: "Later " + stepper.label
                onClicked: stepper.stepped(15)
            }
        }
    }
}
