import QtQuick
import QtQuick.Shapes

Shape {
    id: root

    property color fillColor: "black"
    property real flare: 12
    property real bottomRadius: 16
    property bool mirrored: false

    preferredRendererType: Shape.CurveRenderer

    ShapePath {
        strokeWidth: -1
        fillColor: root.fillColor
        startX: root.mirrored ? root.width : 0
        startY: 0

        PathLine {
            x: root.mirrored ? 0 : root.width
            y: 0
        }

        PathArc {
            x: root.mirrored ? root.flare : root.width - root.flare
            y: root.flare
            radiusX: root.flare
            radiusY: root.flare
            direction: root.mirrored ? PathArc.Clockwise : PathArc.Counterclockwise
        }

        PathLine {
            x: root.mirrored ? root.flare : root.width - root.flare
            y: root.height - root.bottomRadius
        }

        PathArc {
            x: root.mirrored
                ? root.flare + root.bottomRadius
                : root.width - root.flare - root.bottomRadius
            y: root.height
            radiusX: root.bottomRadius
            radiusY: root.bottomRadius
            direction: root.mirrored ? PathArc.Counterclockwise : PathArc.Clockwise
        }

        PathLine {
            x: root.mirrored ? root.width : 0
            y: root.height
        }

        PathLine {
            x: root.mirrored ? root.width : 0
            y: 0
        }
    }
}