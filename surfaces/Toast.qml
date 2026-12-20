pragma ComponentBehavior: Bound
import QtQuick
import Quickshell.Services.Notifications
import "../Singletons"
import "../components"

Item {
    id: root

    property real s: 1
    property bool live: true
    required property var notif

    readonly property bool critical: root.notif !== null && root.notif !== undefined && root.notif.urgency === NotificationUrgency.Critical
    readonly property var acts: {
        var a = (root.notif ? root.notif.actions : []).filter(function(x) { return x.text.length > 0; }).slice();
        a.sort(function(x, y) { return (y.identifier === "default") - (x.identifier === "default"); });
        return a.slice(0, 2);
    }
    readonly property int dupes: {
        if (!root.notif) return 0;
        var n = 0;
        for (var i = 0; i < Notifs.popups.length; i++) {
            var p = Notifs.popups[i];
            if (p && p.summary === root.notif.summary && p.body === root.notif.body && p.appName === root.notif.appName)
                n++;
        }
        return Math.max(1, n);
    }

    implicitHeight: Math.max(iconTile.height, col.implicitHeight)

    property double deadline: 0
    readonly property bool hovered: hoverHandler.hovered

    function arm(extend) {
        if (!root.notif || !root.live || (!extend && root.hovered)
            || root.notif.urgency === NotificationUrgency.Critical) {
            root.deadline = 0;
            toastTimer.stop();
            return;
        }
        root.deadline = extend ? Date.now() + 2500 : Notifs.armPopup(root.notif);
        toastTimer.interval = Math.max(300, root.deadline - Date.now());
        toastTimer.restart();
    }

    Component.onCompleted: root.arm(false)
    onNotifChanged: root.arm(false)
    onLiveChanged: if (root.live) root.arm(false); else toastTimer.stop()

    HoverHandler {
        id: hoverHandler
        onHoveredChanged: {
            if (hovered)
                toastTimer.stop();
            else if (root.live)
                root.arm(true);
        }
    }

    Timer {
        id: toastTimer
        onTriggered: Notifs.removePopup(root.notif)
    }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: {
            Notifs.activateNotif(root.notif);
            Notifs.dismissNotif(root.notif);
            Notifs.removePopup(root.notif);
        }
    }

    Rectangle {
        id: iconTile
        anchors.left: parent.left
        anchors.top: parent.top
        width: 28 * root.s
        height: 28 * root.s
        radius: 9 * root.s
        color: Theme.tileBg
        border.width: 1
        border.color: Theme.border

        Image {
            id: toastImg
            anchors.fill: parent
            anchors.margins: (root.notif && root.notif.image) ? 0 : 6 * root.s
            source: Notifs.iconFor(root.notif)
            sourceSize.width: 56
            sourceSize.height: 56
            fillMode: Image.PreserveAspectCrop
            smooth: true
            visible: source.toString().length > 0
        }

        Rectangle {
            anchors.centerIn: parent
            visible: !toastImg.visible
            width: 7 * root.s
            height: 7 * root.s
            radius: 2 * root.s
            rotation: 45
            color: root.critical ? Theme.vermLit : Theme.iconDim
        }
    }

    Item {
        id: closeBtn
        z: 5
        anchors.top: parent.top
        anchors.right: parent.right
        anchors.topMargin: 1 * root.s
        anchors.rightMargin: 1 * root.s
        width: 18 * root.s
        height: 18 * root.s
        opacity: root.hovered ? 1 : 0
        visible: opacity > 0.01
        Behavior on opacity { NumberAnimation { duration: Motion.fast } }

        GlyphIcon {
            anchors.centerIn: parent
            width: 11 * root.s
            height: 11 * root.s
            name: "close"
            color: closeArea.containsMouse ? Theme.cream : Theme.dim
            stroke: 1.9
        }

        MouseArea {
            id: closeArea
            anchors.fill: parent
            anchors.margins: -6 * root.s
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: {
                Notifs.dismissNotif(root.notif);
                Notifs.removePopup(root.notif);
            }
        }
    }

    Column {
        id: col
        anchors.left: iconTile.right
        anchors.leftMargin: 10 * root.s
        anchors.right: parent.right
        anchors.rightMargin: 8 * root.s
        anchors.top: parent.top
        spacing: 4 * root.s

        Row {
            id: labelRow
            width: parent.width
            spacing: 6 * root.s
            visible: appLabel.text.length > 0 || dupesText.visible

            Text {
                id: appLabel
                anchors.verticalCenter: parent.verticalCenter
                width: Math.min(implicitWidth, parent.width - (dupesText.visible ? dupesText.implicitWidth + 6 * root.s : 0))
                text: Notifs.displayApp(root.notif)
                color: Theme.dim
                font.family: Theme.font
                font.pixelSize: Math.max(9, 8.5 * root.s)
                font.weight: Font.DemiBold
                font.capitalization: Font.AllUppercase
                font.letterSpacing: 1.2 * root.s
                elide: Text.ElideRight
                textFormat: Text.PlainText
            }

            Text {
                id: dupesText
                visible: root.dupes > 1
                anchors.verticalCenter: parent.verticalCenter
                text: "×" + root.dupes
                color: Theme.vermDim
                font.family: Theme.font
                font.pixelSize: 9 * root.s
                font.weight: Font.Bold
            }
        }

        Row {
            width: parent.width
            spacing: 5 * root.s

            Item {
                visible: root.critical
                anchors.verticalCenter: parent.verticalCenter
                width: 8 * root.s
                height: 8 * root.s

                Rectangle {
                    anchors.centerIn: parent
                    width: 8 * root.s
                    height: 8 * root.s
                    radius: 999
                    color: Theme.flameGlow
                    opacity: 0.3
                }
                Rectangle {
                    anchors.centerIn: parent
                    width: 4 * root.s
                    height: 4 * root.s
                    radius: 999
                    color: Theme.flameGlow
                }
            }

            Text {
                width: parent.width - (root.critical ? 13 * root.s : 0)
                text: root.notif ? root.notif.summary : ""
                color: Theme.cream
                font.family: Theme.font
                font.pixelSize: 11.5 * root.s
                font.weight: Font.DemiBold
                maximumLineCount: 1
                elide: Text.ElideRight
                textFormat: Text.PlainText
            }
        }

        Text {
            width: parent.width
            visible: root.notif !== null && root.notif !== undefined && root.notif.body.length > 0
            text: root.notif ? root.notif.body : ""
            color: Theme.dim
            font.family: Theme.font
            font.pixelSize: 10.5 * root.s
            wrapMode: Text.Wrap
            maximumLineCount: 4
            elide: Text.ElideRight
            textFormat: Text.PlainText
        }

        Row {
            visible: root.acts.length > 0
            spacing: 6 * root.s
            topPadding: 4 * root.s

            Repeater {
                model: root.acts

                Rectangle {
                    id: actPill
                    required property var modelData
                    required property int index

                    height: 20 * root.s
                    width: Math.min(actText.implicitWidth, 96 * root.s) + 18 * root.s
                    radius: 999
                    color: Theme.tileBg
                    border.width: 1
                    border.color: Theme.border

                    Text {
                        id: actText
                        anchors.centerIn: parent
                        width: Math.min(implicitWidth, 96 * root.s)
                        text: actPill.modelData.text
                        color: actPill.index === 0 ? Theme.vermLit : Theme.dim
                        font.family: Theme.font
                        font.pixelSize: 9.5 * root.s
                        font.weight: Font.DemiBold
                        elide: Text.ElideRight
                        textFormat: Text.PlainText
                    }

                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            Notifs.markDismissed(root.notif);
                            actPill.modelData.invoke();
                            if (actPill.modelData.identifier === "default")
                                Notifs.raiseWindow(root.notif);
                            Notifs.dismissNotif(root.notif);
                            Notifs.removePopup(root.notif);
                        }
                    }
                }
            }
        }
    }
}
