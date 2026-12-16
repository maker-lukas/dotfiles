import QtQuick
import Quickshell
import Qt5Compat.GraphicalEffects

Item {
    id: root

    property string name: ""
    property int size: 16
    property color color: "#ECECEF"

    implicitWidth: size
    implicitHeight: size

    Image {
        id: iconImage
        anchors.fill: parent
        source: root.name ? Quickshell.iconPath(root.name, true) : ""
        sourceSize.width: root.size
        sourceSize.height: root.size
        fillMode: Image.PreserveAspectFit
        smooth: true
        visible: false
    }

    ColorOverlay {
        anchors.fill: iconImage
        source: iconImage
        color: root.color
    }
}
