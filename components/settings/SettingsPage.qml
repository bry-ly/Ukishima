import QtQuick
import "../../Singletons"
import ".."

/**
 * Base for the reference-style settings pages: a vertical column of section
 * cards with the same keyboard row model the rest of the shell uses.
 *
 * The page owns only behaviour. Cards, rows, sliders and fields provide the
 * look, so a page can be rearranged without touching the cursor logic.
 */
Column {
    id: root

    property real s: 1
    property bool active: true
    property var rows: []
    /** Page heading, drawn above the first card. */
    property string title: ""
    property string subtitle: ""

    signal requestPage(string page)
    signal requestClose()

    readonly property SettingsRows nav: SettingsRows {
        active: root.active
        rows: root.rows
        hoverMovesFocus: false
        onRequestSurface: (name) => root.requestPage(name)
    }

    readonly property Item focusRowItem: nav.focusRowItem
    readonly property int kbIndex: nav.kbIndex

    function reportRowHover(item, hovered) { nav.reportRowHover(item, hovered); }
    function activateRow(item) { nav.activateRow(item); }
    function kbMove(dir) { nav.kbMove(dir); }
    function kbAdjust(dir) { nav.kbAdjust(dir); }
    function kbActivate() { nav.kbActivate(); }

    width: parent ? parent.width : 0
    spacing: 24 * root.s

    Item {
        id: header

        width: parent.width
        height: root.title.length > 0 ? headerCol.implicitHeight : 0

        Column {
            id: headerCol

            width: parent.width
            spacing: 4 * root.s

            Text {
                width: parent.width
                text: root.title
                color: Theme.cream
                font.family: Theme.font
                font.pixelSize: 21 * root.s
                font.weight: Font.DemiBold
                elide: Text.ElideRight
            }

            Text {
                width: parent.width
                visible: root.subtitle.length > 0
                text: root.subtitle
                color: Theme.caption
                font.family: Theme.font
                font.pixelSize: 12.5 * root.s
                wrapMode: Text.WordWrap
            }
        }
    }
}
