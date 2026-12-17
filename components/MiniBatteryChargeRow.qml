import QtQuick
import "../Singletons"

/** The percentage + bolt row used inside the pill's status battery. */
Row {
    id: root

    property real u: 1
    property int value: 0
    property color tint: Theme.cream

    spacing: 2 * root.u

    FontMetrics {
        id: metrics
        font: pctText.font
    }

    Text {
        id: pctText
        text: root.value + ""
        color: root.tint
        font.family: Theme.font
        font.pixelSize: 12 * root.u
        font.weight: Font.DemiBold
    }

    MiniBatteryBolt {
        //* Centre the bolt on the digits, not on the text's line box: the
        //* box carries descent below the baseline, so a plain vertical
        //* centre leaves the bolt sitting low. The digit box is measured
        //* from the baseline, hence baselineOffset first; the 1u nudge
        //* compensates the metric-to-ink residual measured on screen.
        readonly property real digitCenter: pctText.baselineOffset
            + metrics.boundingRect("0").y + metrics.boundingRect("0").height / 2
        y: pctText.y + digitCenter - height / 2 - 1 * root.u
        u: root.u
        tint: root.tint
    }
}
