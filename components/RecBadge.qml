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
    /** Off leaves just the pulsing dot (Interface > Recording status). */
    property bool showTime: Flags.recordStatus !== "dot"

    readonly property real contentWidth: badge.dotSize
        + (badge.showTime ? badge.spacing + badgeTime.implicitWidth : 0)
    readonly property real dotOpacity: Flags.reduceMotion ? 1 : ScreenRec.pulse

    spacing: badge.showTime ? 6 * s : 0
    visible: ScreenRec.recording
    Accessible.role: Accessible.StaticText
    Accessible.name: badge.showTime
        ? "Recording, elapsed " + ScreenRec.elapsedLabel : "Recording"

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
        visible: badge.showTime
        Accessible.ignored: true
        text: ScreenRec.elapsedLabel
        color: badge.textColor
        font.family: Theme.font
        font.pixelSize: badge.timeSize
        font.weight: badge.timeWeight
        font.features: { "tnum": 1 }
    }
}
