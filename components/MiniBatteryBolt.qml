import QtQuick
import QtQuick.Shapes
import "../Singletons"

/** The stroked bolt from the lockscreen battery, scaled to the pill. */
Item {
    id: root

    property real u: 1
    property color tint: Theme.cream

    implicitWidth: 10 * root.u
    implicitHeight: 10 * root.u
    width: implicitWidth
    height: implicitHeight

    Shape {
        width: 10
        height: 10
        scale: root.u
        transformOrigin: Item.TopLeft
        antialiasing: true
        preferredRendererType: Shape.CurveRenderer

        ShapePath {
            fillColor: "transparent"
            strokeColor: root.tint
            strokeWidth: 1.4
            joinStyle: ShapePath.RoundJoin
            capStyle: ShapePath.RoundCap

            PathSvg {
                // Recentred on the 10×10 box so the item centre is the bolt's
                // optical centre at every scale.
                path: "M6.25 0.9 L2.25 5.7 h2.5 L4.35 9.1 L7.75 4.5 H5.25 Z"
            }
        }
    }
}
