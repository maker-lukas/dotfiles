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

    Icon {
        anchors.centerIn: parent
        name: root.icon
        size: root.iconSize
        color: root.tint
    }

    MouseArea {
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }
}