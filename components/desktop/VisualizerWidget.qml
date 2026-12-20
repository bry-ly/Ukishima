pragma ComponentBehavior: Bound

import QtQuick
import "../../Singletons"

WidgetCard {
    id: root

    Component.onCompleted: Cava.awake = true
    Component.onDestruction: Cava.awake = false

    function levelAt(u) {
        var lv = Cava.levels || [];
        if (lv.length === 0)
            return 0;
        if (lv.length === 1)
            return lv[0] || 0;
        var pos = u * (lv.length - 1);
        var i = Math.floor(pos);
        var f = pos - i;
        var a = lv[i] || 0;
        var b = lv[Math.min(lv.length - 1, i + 1)] || 0;
        return a + (b - a) * f;
    }

    Canvas {
        id: viz
        anchors.fill: parent
        anchors.margins: 10 * root.s

        Connections {
            target: Cava
            function onLevelsChanged() { viz.requestPaint(); }
            function onActiveChanged() { viz.requestPaint(); }
        }
        onWidthChanged: requestPaint()
        onHeightChanged: requestPaint()

        onPaint: {
            var ctx = getContext("2d");
            ctx.reset();
            if (width <= 0 || height <= 0)
                return;
            var n = 28;
            var slot = width / n;
            var bw = Math.max(2 * root.s, slot * 0.55);
            var grad = ctx.createLinearGradient(0, height, 0, 0);
            grad.addColorStop(0, Theme.flameGlow);
            grad.addColorStop(1, Theme.vermLit);
            ctx.fillStyle = grad;
            for (var i = 0; i < n; i++) {
                var u = (i + 0.5) / n;
                var v = Cava.active ? root.levelAt(u) : 0.04;
                var h = Math.max(2 * root.s, v * (height - 6 * root.s));
                var x = i * slot + (slot - bw) / 2;
                var y = height - h;
                var r = Math.min(bw / 2, 3 * root.s);
                ctx.beginPath();
                ctx.moveTo(x, height);
                ctx.lineTo(x, y + r);
                ctx.quadraticCurveTo(x, y, x + r, y);
                ctx.lineTo(x + bw - r, y);
                ctx.quadraticCurveTo(x + bw, y, x + bw, y + r);
                ctx.lineTo(x + bw, height);
                ctx.closePath();
                ctx.globalAlpha = Cava.active ? 0.95 : 0.4;
                ctx.fill();
            }
            ctx.globalAlpha = 1;
        }
    }
}
