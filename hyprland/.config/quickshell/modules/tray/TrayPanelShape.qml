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
        startX: root.width
        startY: 0

        PathLine {
            x: 0
            y: 0
        }

        PathArc {
            x: root.flare
            y: root.flare
            radiusX: root.flare
            radiusY: root.flare
            direction: PathArc.Clockwise
        }

        PathLine {
            x: root.flare
            y: root.height - root.bottomRadius
        }

        PathArc {
            x: root.flare + root.bottomRadius
            y: root.height
            radiusX: root.bottomRadius
            radiusY: root.bottomRadius
            direction: PathArc.Counterclockwise
        }

        PathLine {
            x: root.width - root.bottomRadius
            y: root.height
        }

        PathArc {
            x: root.width
            y: root.height - root.bottomRadius
            radiusX: root.bottomRadius
            radiusY: root.bottomRadius
            direction: PathArc.Counterclockwise
        }

        PathLine {
            x: root.width
            y: 0
        }
    }
}
