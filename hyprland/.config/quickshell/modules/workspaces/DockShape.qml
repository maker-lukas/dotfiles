import QtQuick
import QtQuick.Shapes

Shape {
    id: root

    property color fillColor: "black"
    property real flare: 12
    property real bottomRadius: 16

    preferredRendererType: Shape.CurveRenderer

    ShapePath {
        strokeWidth: -1
        fillColor: root.fillColor
        startX: 0; startY: 0

        PathLine { x: root.width; y: 0 }

        PathArc {
            x: root.width - root.flare
            y: root.flare
            radiusX: root.flare
            radiusY: root.flare
            direction: PathArc.Counterclockwise
        }

        PathLine { x: root.width - root.flare; y: root.height - root.bottomRadius }

        PathArc {
            x: root.width - root.flare - root.bottomRadius
            y: root.height
            radiusX: root.bottomRadius
            radiusY: root.bottomRadius
        }

        PathLine { x: 0; y: root.height }
        PathLine { x: 0; y: 0 }
    }
}