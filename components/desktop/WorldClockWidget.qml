pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io
import "../../Singletons"

WidgetCard {
    id: root

    property var zones: [
        { name: "Tokyo", tz: "Asia/Tokyo" },
        { name: "London", tz: "Europe/London" },
        { name: "New York", tz: "America/New_York" },
        { name: "Los Angeles", tz: "America/Los_Angeles" }
    ]
    property var times: ({})

    SystemClock {
        id: sysClock
        precision: SystemClock.Minutes
    }

    function refresh() {
        proc.running = true;
    }

    Component.onCompleted: root.refresh()

    Timer {
        interval: 30000
        running: true
        repeat: true
        onTriggered: root.refresh()
    }

    Process {
        id: proc
        command: ["sh", "-c",
            "for tz in Asia/Tokyo Europe/London America/New_York America/Los_Angeles; do "
            + "printf '%s|%s\\n' \"$tz\" \"$(TZ=$tz date +%H:%M)\"; done"]
        stdout: StdioCollector {
            onStreamFinished: {
                var map = {};
                var lines = this.text.split("\n");
                for (var i = 0; i < lines.length; i++) {
                    var p = lines[i].split("|");
                    if (p.length === 2)
                        map[p[0].trim()] = p[1].trim();
                }
                root.times = map;
            }
        }
    }

    Column {
        anchors.fill: parent
        anchors.margins: 12 * root.s
        spacing: 7 * root.s

        Repeater {
            model: root.zones

            Row {
                required property var modelData
                width: parent.width
                spacing: 8 * root.s

                Text {
                    width: parent.width * 0.52
                    text: modelData.name
                    color: Theme.dim
                    font.family: Theme.font
                    font.pixelSize: 11.5 * root.s
                    font.weight: Font.Medium
                    elide: Text.ElideRight
                }
                Text {
                    text: root.times[modelData.tz] || "--:--"
                    color: Theme.cream
                    font.family: Theme.fontMono
                    font.pixelSize: 12.5 * root.s
                    font.weight: Font.Medium
                    font.features: { "tnum": 1 }
                }
            }
        }

        Rectangle {
            width: parent.width
            height: 1
            color: Theme.hair
        }

        Row {
            width: parent.width
            spacing: 8 * root.s

            Text {
                width: parent.width * 0.52
                text: "Local"
                color: Theme.subtle
                font.family: Theme.font
                font.pixelSize: 11.5 * root.s
                font.weight: Font.DemiBold
                elide: Text.ElideRight
            }
            Text {
                text: {
                    var d = sysClock.date;
                    var h = d.getHours(), m = d.getMinutes();
                    return (h < 10 ? "0" : "") + h + ":" + (m < 10 ? "0" : "") + m;
                }
                color: Theme.vermLit
                font.family: Theme.fontMono
                font.pixelSize: 12.5 * root.s
                font.weight: Font.Bold
                font.features: { "tnum": 1 }
            }
        }
    }
}
