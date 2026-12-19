import QtQuick
import "../Singletons"

/** The percentage + bolt row used inside the pill's status battery. */
Item {
    id: root

    property real u: 1
    property int value: 0
    property color tint: Theme.cream

    readonly property string label: String(root.value)
    readonly property real gap: 2 * root.u
    readonly property real padY: 2 * root.u

    FontMetrics {
        id: metrics
        font: pctText.font
    }

    readonly property rect inkBounds: metrics.tightBoundingRect(root.label)
    //* FontMetrics measures the glyph box about 1u higher than the painted ink
    //* box at this size; subtract that residual so the painted digits centre on
    //* the battery body's midline and on the bolt beside them.
    readonly property real inkCenterFromTop: pctText.baselineOffset
        + inkBounds.y + inkBounds.height / 2 - 1 * root.u

    implicitWidth: pctText.implicitWidth + root.gap + bolt.implicitWidth
    implicitHeight: Math.max(pctText.implicitHeight, bolt.implicitHeight) + 2 * root.padY
    width: implicitWidth
    height: implicitHeight

    Text {
        id: pctText
        x: 0
        y: root.height / 2 - root.inkCenterFromTop
        text: root.label
        color: root.tint
        font.family: Theme.font
        font.pixelSize: 12 * root.u
        font.weight: Font.DemiBold
    }

    MiniBatteryBolt {
        id: bolt
        x: pctText.implicitWidth + root.gap
        //* Shape rasterises its stroked ink slightly above the item centre;
        //* nudge it down so the bolt's ink box sits on the digits' midline.
        y: (root.height - height) / 2 + 1 * root.u
        u: root.u
        tint: root.tint
    }
}
