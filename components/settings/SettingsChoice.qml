import QtQuick
import "../../Singletons"
import ".."

/**
 * Right-aligned value control used by reference card rows. For two to four
 * short options it renders an inline segmented control (dense, one click, no
 * modal); for longer lists it shows the current choice with a chevron and
 * hands the selection to the shell's centred Selector.
 */
Item {
    id: root

    property real s: parent && parent.s !== undefined ? parent.s : 1
    required property var options
    property var value
    property string title: ""
    property bool hovered: false

    signal picked(var value)

    readonly property int curIndex: {
        for (var i = 0; i < root.options.length; i++)
            if (String(root.options[i].value) === String(root.value))
                return i;
        return -1;
    }
    readonly property string curLabel: root.curIndex >= 0 ? root.options[root.curIndex].label : ""

    /**
     * Inline segments fit 2-3 options always; 4 only when every label is short
     * enough to stay on one line in a half-width row.
     */
    readonly property bool segmented: {
        if (!root.options || root.options.length < 2 || root.options.length > 4)
            return false;
        if (root.options.length < 4)
            return true;
        var longest = 0;
        for (var i = 0; i < root.options.length; i++)
            longest = Math.max(longest, String(root.options[i].label).length);
        return longest <= 6;
    }

    readonly property string pickerTitle: {
        if (root.title.length > 0)
            return root.title;
        var p = root.parent;
        while (p) {
            if (p.label !== undefined && String(p.label).length > 0)
                return String(p.label);
            p = p.parent;
        }
        return "";
    }

    width: root.segmented
        ? segRow.implicitWidth
        : Math.min(260 * root.s, Math.max(72 * root.s, valueText.implicitWidth + 26 * root.s))
    height: 28 * root.s

    HoverHandler {
        onHoveredChanged: root.hovered = hovered
    }

    Text {
        id: valueText

        visible: !root.segmented
        anchors.left: parent.left
        anchors.right: chevron.left
        anchors.rightMargin: 6 * root.s
        anchors.verticalCenter: parent.verticalCenter
        text: root.curLabel.length > 0 ? root.curLabel : "—"
        color: root.hovered ? Theme.cream : Theme.subtle
        font.family: Theme.font
        font.pixelSize: 12.5 * root.s
        elide: Text.ElideRight
        horizontalAlignment: Text.AlignRight
    }

    GlyphIcon {
        id: chevron

        visible: !root.segmented
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        width: 14 * root.s
        height: width
        name: "chevron-right"
        color: root.hovered ? Theme.cream : Theme.iconDim
        stroke: 2
    }

    Row {
        id: segRow

        visible: root.segmented
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        spacing: 2 * root.s

        Repeater {
            model: root.segmented ? root.options : []

            Rectangle {
                id: segment

                required property var modelData
                readonly property bool selected: String(modelData.value) === String(root.value)

                width: segLabel.implicitWidth + 14 * root.s
                height: 22 * root.s
                radius: 6 * root.s
                color: segment.selected
                    ? Qt.alpha(Theme.vermLit, 0.16)
                    : (segHover.hovered ? Theme.frameBg : "transparent")

                Text {
                    id: segLabel
                    anchors.centerIn: parent
                    text: String(segment.modelData.label)
                    color: segment.selected ? Theme.cream : Theme.subtle
                    font.family: Theme.font
                    font.pixelSize: 11.5 * root.s
                    font.weight: segment.selected ? Font.DemiBold : Font.Normal
                }

                HoverHandler {
                    id: segHover
                }

                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    Accessible.role: Accessible.RadioButton
                    Accessible.name: String(segment.modelData.label)
                    Accessible.checked: segment.selected
                    onClicked: root.picked(segment.modelData.value)
                }
            }
        }
    }

    function hostKey() {
        var p = root.parent;
        while (p) {
            if (p.pickerKey !== undefined)
                return p.pickerKey;
            p = p.parent;
        }
        return "";
    }

    function openPicker() {
        Selector.show({
            title: root.pickerTitle,
            options: root.options,
            value: root.value,
            tag: root,
            owner: root.hostKey()
        });
    }

    MouseArea {
        anchors.fill: parent
        enabled: !root.segmented
        cursorShape: Qt.PointingHandCursor
        Accessible.role: Accessible.Button
        Accessible.name: root.pickerTitle.length > 0
            ? root.pickerTitle + (root.curLabel.length > 0 ? ": " + root.curLabel : "")
            : root.curLabel
        Accessible.onPressAction: root.openPicker()
        onClicked: root.openPicker()
    }

    Connections {
        target: Selector
        function onPicked(value, tag) {
            if (tag === root)
                root.picked(value);
        }
    }
}
