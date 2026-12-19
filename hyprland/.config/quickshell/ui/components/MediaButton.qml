import QtQuick
import ".."

Item {
    id: root

    property string icon: ""
    property color tint: "#ECECEF"
    property int iconSize: 24

    signal clicked()

    width: 38
    height: 38

    Theme { id: theme }

    Rectangle {
        anchors.fill: parent
        radius: width / 2
        color: mouse.containsMouse ? theme.colors.notchHover : "transparent"

        Behavior on color {
            ColorAnimation { duration: theme.animation.fast }
        }
    }

    Icon {
        anchors.centerIn: parent
        name: root.icon
        size: root.iconSize
        color: root.tint
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }
}
