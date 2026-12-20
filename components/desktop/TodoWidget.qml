pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import "../../Singletons"
import ".."

WidgetCard {
    id: root

    Column {
        anchors.fill: parent
        anchors.margins: 10 * root.s
        spacing: 6 * root.s

        Column {
            width: parent.width
            spacing: 3 * root.s
            visible: Todo.openItems.length > 0

            Repeater {
                model: Todo.openItems.slice(0, 5)

                Item {
                    required property var modelData
                    width: parent.width
                    height: 20 * root.s

                    Rectangle {
                        anchors.left: parent.left
                        anchors.verticalCenter: parent.verticalCenter
                        width: 14 * root.s
                        height: 14 * root.s
                        radius: 4 * root.s
                        color: "transparent"
                        border.width: 1
                        border.color: Theme.border

                        MouseArea {
                            anchors.fill: parent
                            anchors.margins: -4 * root.s
                            cursorShape: Qt.PointingHandCursor
                            onClicked: Todo.toggle(modelData.id)
                        }
                    }

                    Text {
                        anchors.left: parent.left
                        anchors.leftMargin: 22 * root.s
                        anchors.right: parent.right
                        anchors.verticalCenter: parent.verticalCenter
                        text: modelData.title
                        color: Theme.cream
                        font.family: Theme.font
                        font.pixelSize: 11 * root.s
                        font.weight: Font.Medium
                        elide: Text.ElideRight
                    }
                }
            }

            Text {
                visible: Todo.openItems.length > 5
                text: "+ " + (Todo.openItems.length - 5) + " more"
                color: Theme.faint
                font.family: Theme.font
                font.pixelSize: 9.5 * root.s
                font.features: { "tnum": 1 }
            }
        }

        Text {
            visible: Todo.openItems.length === 0
            text: "All clear"
            color: Theme.faint
            font.family: Theme.font
            font.pixelSize: 10.5 * root.s
            font.italic: true
        }

        Item {
            width: parent.width
            height: 22 * root.s

            TextField {
                id: input
                anchors.fill: parent
                background: Rectangle {
                    anchors.bottom: parent.bottom
                    width: parent.width
                    height: 1
                    color: Theme.hair
                }
                padding: 0
                leftPadding: 2 * root.s
                verticalAlignment: TextInput.AlignVCenter
                color: Theme.cream
                font.family: Theme.font
                font.pixelSize: 11 * root.s
                placeholderText: "add to do…"
                placeholderTextColor: Theme.faint
                selectByMouse: true
                selectionColor: Theme.verm
                onAccepted: {
                    Todo.add(input.text, "");
                    input.text = "";
                }
            }
        }
    }
}
