import QtQuick
import QtQuick.Shapes
import "../Singletons"

/**
 * Pill-side port of the lockscreen battery (lockscreen/LockBattery.qml).
 *
 * The lock runs in a separate process, so its copy bakes UPower access, sizes
 * and colours. This shared component keeps the same artwork for the pill's
 * Status face: a rounded 35%-ink shell, a green fill (red at or below 20%)
 * with the percentage inside, a bolt + percentage row while charging, a
 * travelling fill sweep while charging, and a travelling glow across the
 * number and bolt only. The lockscreen copy remains the source of the
 * geometry; keep the two in sync by hand.
 */
Item {
    id: root

    property real s: 1
    /** Sweep the charging row; hosts pass !Flags.reduceMotion. */
    property bool shimmerOn: true
    /** Draw the charge number inside the shell; off leaves the fill and bolt. */
    property bool showPercent: true

    readonly property int pct: Battery.pct
    readonly property bool full: Battery.full || root.pct >= 100
    readonly property bool charging: Battery.charging && !root.full
    readonly property bool low: root.pct <= 20
    readonly property bool roundedEnd: root.pct >= 85
    readonly property bool sheenActive: root.charging && root.shimmerOn
    readonly property color fillColor: root.low ? "#ff3b30" : "#34c759"
    readonly property color bodyColor: Qt.alpha(Theme.cream, 0.35)
    readonly property color inkColor: Theme.cream
    property real fillSweep: 0
    readonly property real sweepCenter: -0.3 + root.fillSweep * 1.6

    function clamp01(v) {
        return Math.max(0, Math.min(1, v));
    }

    onSheenActiveChanged: if (!root.sheenActive) root.fillSweep = 0;
    //* Keep the shell a fixed width whether the percentage is hidden or shown,
    //* so toggling the number never resizes the status pill.
    readonly property real bodyW: 34 * root.s

    visible: Battery.present
    implicitWidth: root.bodyW + 3 * root.s
    implicitHeight: 17 * root.s
    Accessible.role: Accessible.StaticText
    Accessible.name: "Battery " + root.pct + " percent" + (root.charging ? ", charging" : (root.full ? ", fully charged" : ""))

    Rectangle {
        id: body

        anchors.left: parent.left
        anchors.verticalCenter: parent.verticalCenter
        width: root.bodyW
        height: 17 * root.s
        radius: 6 * root.s
        color: root.bodyColor
        clip: true

        Rectangle {
            id: fill
            anchors.left: parent.left
            anchors.top: parent.top
            anchors.bottom: parent.bottom
            topLeftRadius: 6 * root.s
            bottomLeftRadius: 6 * root.s
            topRightRadius: root.roundedEnd ? 6 * root.s : 0
            bottomRightRadius: root.roundedEnd ? 6 * root.s : 0
            width: Math.max((root.showPercent ? 12 : 7) * root.s, parent.width * root.pct / 100)
            color: root.fillColor

            Behavior on width {
                NumberAnimation { duration: Motion.standard; easing.type: Motion.easeStandard }
            }
            Behavior on color { ColorAnimation { duration: Motion.standard } }

            //* Charging sweep clipped to the rounded fill itself. Only visible
            //* while charging and motion is allowed.
            Canvas {
                id: fillSheen
                anchors.fill: parent
                visible: opacity > 0.01
                opacity: root.sheenActive ? 1 : 0
                Behavior on opacity { NumberAnimation { duration: Motion.fast } }
                renderStrategy: Canvas.Cooperative

                Connections {
                    target: root
                    function onSweepCenterChanged() { fillSheen.requestPaint(); }
                    function onRoundedEndChanged() { fillSheen.requestPaint(); }
                }
                onWidthChanged: requestPaint()
                onHeightChanged: requestPaint()
                onVisibleChanged: if (visible) requestPaint()

                onPaint: {
                    const ctx = getContext("2d");
                    ctx.reset();
                    const w = width;
                    const h = height;
                    if (w <= 0 || h <= 0)
                        return;

                    const r = 6 * root.s;
                    const rr = root.roundedEnd ? r : 0;
                    ctx.beginPath();
                    ctx.moveTo(r, 0);
                    ctx.lineTo(w - rr, 0);
                    ctx.quadraticCurveTo(w, 0, w, rr);
                    ctx.lineTo(w, h - rr);
                    ctx.quadraticCurveTo(w, h, w - rr, h);
                    ctx.lineTo(r, h);
                    ctx.quadraticCurveTo(0, h, 0, h - r);
                    ctx.lineTo(0, r);
                    ctx.quadraticCurveTo(0, 0, r, 0);
                    ctx.closePath();
                    ctx.clip();

                    const c = root.sweepCenter;
                    const g = ctx.createLinearGradient(0, 0, w, 0);
                    g.addColorStop(0, "rgba(255,255,255,0)");
                    g.addColorStop(root.clamp01(c - 0.26), "rgba(255,255,255,0)");
                    g.addColorStop(root.clamp01(c), "rgba(255,255,255,0.28)");
                    g.addColorStop(root.clamp01(c + 0.26), "rgba(255,255,255,0)");
                    g.addColorStop(1, "rgba(255,255,255,0)");
                    ctx.fillStyle = g;
                    ctx.fillRect(0, 0, w, h);
                }

                SequentialAnimation {
                    loops: Animation.Infinite
                    running: root.sheenActive

                    PauseAnimation { duration: 650 }

                    NumberAnimation {
                        target: root
                        property: "fillSweep"
                        from: 0
                        to: 1
                        duration: 1500
                        easing.type: Easing.InOutSine
                    }
                }
            }
        }

        //* Charging overlay: % + bolt, kept bright so the number stays legible.
        //* The sheen below is a travelling glow clipped to the text only; the
        //* fill has its own charging sweep above.
        Item {
            id: chargeShimmer

            anchors.centerIn: parent
            width: chargeBase.implicitWidth
            height: chargeBase.implicitHeight
            visible: root.charging && root.showPercent
            z: 2

            MiniBatteryChargeRow {
                id: chargeBase

                anchors.centerIn: parent
                u: root.s
                value: root.pct
                tint: root.inkColor
                opacity: 0.9
            }

            Item {
                id: sheenMover

                readonly property real coreWidth: Math.max(8 * root.s, chargeShimmer.width * 0.3)

                width: Math.max(20 * root.s, chargeShimmer.width * 0.6)
                height: chargeShimmer.height
                visible: root.sheenActive

                Item {
                    anchors.fill: parent
                    clip: true

                    MiniBatteryChargeRow {
                        y: (chargeShimmer.height - implicitHeight) / 2
                        x: (chargeShimmer.width - implicitWidth) / 2 - sheenMover.x
                        u: root.s
                        value: root.pct
                        tint: "#ffffff"
                        opacity: 0.45
                    }
                }

                Item {
                    anchors.top: parent.top
                    anchors.bottom: parent.bottom
                    anchors.horizontalCenter: parent.horizontalCenter
                    width: sheenMover.coreWidth
                    clip: true

                    MiniBatteryChargeRow {
                        y: (chargeShimmer.height - implicitHeight) / 2
                        x: (chargeShimmer.width - implicitWidth) / 2 - sheenMover.x - (sheenMover.width - sheenMover.coreWidth) / 2
                        u: root.s
                        value: root.pct
                        tint: "#ffffff"
                    }
                }

                SequentialAnimation on x {
                    loops: Animation.Infinite
                    running: root.sheenActive

                    PauseAnimation { duration: 250 }

                    NumberAnimation {
                        from: -sheenMover.width
                        to: chargeShimmer.width
                        duration: 1800
                        easing.type: Easing.Linear
                    }
                }
            }
        }

        FontMetrics {
            id: pctMetrics
            font: pctText.font
        }

        Text {
            id: pctText
            anchors.horizontalCenter: parent.horizontalCenter
            readonly property string label: root.pct + ""
            readonly property rect inkBounds: pctMetrics.tightBoundingRect(label)
            readonly property real inkCenterFromTop: baselineOffset
                + inkBounds.y + inkBounds.height / 2 - 1 * root.s
            y: body.height / 2 - inkCenterFromTop
            visible: !root.charging && root.showPercent
            z: 2
            text: label
            color: root.inkColor
            font.family: Theme.font
            font.pixelSize: 13 * root.s
            font.weight: root.low ? Font.Bold : Font.DemiBold
        }

        MiniBatteryBolt {
            anchors.centerIn: parent
            u: root.s
            tint: root.inkColor
            visible: root.charging && !root.showPercent
            z: 2
        }
    }

    Rectangle {
        anchors.left: body.right
        anchors.leftMargin: 1 * root.s
        anchors.verticalCenter: parent.verticalCenter
        width: 2 * root.s
        height: 5 * root.s
        radius: 1 * root.s
        color: root.pct >= 100 ? root.fillColor : root.bodyColor

        Behavior on color { ColorAnimation { duration: 300 } }
    }

}
