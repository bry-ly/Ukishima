import QtQuick
import "../Singletons"

/**
 * Live recording status: a pulsing record dot and the shared elapsed timer.
 * Every surface that calls out an active recording uses this so the status
 * reads the same wherever it appears.
 */
Row {
    id: badge

    property real s: 1
    property real dotSize: 8 * s
    property real timeSize: 11.5 * s
    property int timeWeight: Font.DemiBold
    property color dotColor: Theme.verm
    property color textColor: Theme.cream

    readonly property real timeWidth: badgeTime.implicitWidth
    readonly property real dotOpacity: Flags.reduceMotion ? 1 : ScreenRec.pulse

    spacing: 6 * s
    visible: ScreenRec.recording
    Accessible.role: Accessible.StaticText
    Accessible.name: "Recording, elapsed " + ScreenRec.elapsedLabel

    Rectangle {
        anchors.verticalCenter: parent.verticalCenter
        width: badge.dotSize
        height: badge.dotSize
        radius: width / 2
        color: badge.dotColor
        opacity: badge.dotOpacity
    }

    Text {
        id: badgeTime
        anchors.verticalCenter: parent.verticalCenter
        Accessible.ignored: true
        text: ScreenRec.elapsedLabel
        color: badge.textColor
        font.family: Theme.font
        font.pixelSize: badge.timeSize
        font.weight: badge.timeWeight
        font.features: { "tnum": 1 }
    }
}
