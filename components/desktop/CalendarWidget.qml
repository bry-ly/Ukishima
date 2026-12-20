pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import "../../Singletons"

WidgetCard {
    id: root

    SystemClock {
        id: sysClock
        precision: SystemClock.Minutes
    }

    readonly property date today: sysClock.date
    readonly property var loc: Qt.locale("en_US")
    readonly property int year: today.getFullYear()
    readonly property int month: today.getMonth()
    readonly property int firstDow: (new Date(year, month, 1).getDay() + 6) % 7
    readonly property int monthLen: new Date(year, month + 1, 0).getDate()
    readonly property int rows: Math.ceil((firstDow + monthLen) / 7)

    Column {
        anchors.centerIn: parent
        spacing: 5 * root.s

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: root.loc.toString(root.today, "MMMM yyyy")
            color: Theme.cream
            font.family: Theme.font
            font.pixelSize: 12 * root.s
            font.weight: Font.DemiBold
            font.capitalization: Font.AllUppercase
            font.letterSpacing: 1.2 * root.s
        }

        Row {
            anchors.horizontalCenter: parent.horizontalCenter
            spacing: 2 * root.s

            Repeater {
                model: ["M", "T", "W", "T", "F", "S", "S"]

                Text {
                    required property var modelData
                    width: 26 * root.s
                    horizontalAlignment: Text.AlignHCenter
                    text: modelData
                    color: Theme.faint
                    font.family: Theme.font
                    font.pixelSize: 9 * root.s
                    font.weight: Font.Bold
                }
            }
        }

        Column {
            anchors.horizontalCenter: parent.horizontalCenter
            spacing: 2 * root.s

            Repeater {
                model: root.rows

                Row {
                    id: weekRow
                    required property int index
                    spacing: 2 * root.s

                    Repeater {
                        model: 7

                        Item {
                            required property int index
                            width: 26 * root.s
                            height: 24 * root.s

                            readonly property int dayNum: weekRow.index * 7 + index - root.firstDow + 1
                            readonly property bool inMonth: dayNum >= 1 && dayNum <= root.monthLen
                            readonly property bool isToday: inMonth && dayNum === root.today.getDate()

                            Rectangle {
                                anchors.centerIn: parent
                                width: 24 * root.s
                                height: 22 * root.s
                                radius: 6 * root.s
                                color: parent.isToday ? Theme.vermLit : "transparent"
                                visible: parent.isToday
                            }
                            Text {
                                anchors.centerIn: parent
                                text: parent.inMonth ? "" + parent.dayNum : ""
                                color: parent.isToday ? Theme.cream : (parent.inMonth ? Theme.dim : "transparent")
                                font.family: Theme.fontMono
                                font.pixelSize: 10.5 * root.s
                                font.weight: parent.isToday ? Font.Bold : Font.Medium
                                font.features: { "tnum": 1 }
                            }
                        }
                    }
                }
            }
        }
    }
}
