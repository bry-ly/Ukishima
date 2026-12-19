pragma ComponentBehavior: Bound

import QtQuick
import "../../Singletons"

Item {
    id: root

    property var host: null
    property var entry: null
    property real s: 1
    property real px: 22
    property real radius: 5
    readonly property string source: root.host && root.entry ? root.host.iconSource(root.entry) : ""

    width: px
    height: px

    Rectangle {
        anchors.fill: parent
        radius: root.radius
        color: Qt.rgba(1, 1, 1, 0.05)
    }

    Image {
        id: img
        anchors.fill: parent
        source: root.source
        sourceSize.width: Math.round(root.px * 2)
        sourceSize.height: Math.round(root.px * 2)
        fillMode: Image.PreserveAspectFit
        asynchronous: true
        smooth: true
        visible: status === Image.Ready && source !== ""
    }

    Text {
        anchors.centerIn: parent
        visible: !(img.status === Image.Ready && img.source !== "")
        text: root.entry ? String(root.entry.name || "?").trim().charAt(0).toUpperCase() : ""
        color: Theme.cream
        opacity: 0.55
        font.family: Theme.font
        font.pixelSize: Math.max(8, root.px * 0.42)
        font.weight: Font.DemiBold
    }
}
