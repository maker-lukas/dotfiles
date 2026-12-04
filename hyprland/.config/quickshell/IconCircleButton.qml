import QtQuick
import Qt5Compat.GraphicalEffects
import Quickshell

Item {
    id: root

    property real diameter: 32
    property real iconSize: 16
    property string icon: ""
    property string offIcon: ""
    property color baseColor: "white"
    property color iconColor: "white"

    property bool checkable: false
    property bool checked: true
    property color checkedColor: baseColor
    property color uncheckedColor: Qt.rgba(1, 1, 1, 0.12)

    readonly property bool showingOff: root.checkable && !root.checked
    readonly property string effectiveIcon: root.showingOff && root.offIcon !== ""
        ? root.offIcon
        : root.icon

    signal clicked()

    implicitWidth: diameter
    implicitHeight: diameter

    Rectangle {
        anchors.fill: parent
        radius: width / 2
        color: root.showingOff ? root.uncheckedColor : root.checkedColor

        Behavior on color {
            ColorAnimation { duration: 120 }
        }
    }

    Rectangle {
        anchors.fill: parent
        radius: width / 2
        color: "white"
        opacity: area.pressed ? 0.22 : (area.containsMouse ? 0.12 : 0)

        Behavior on opacity {
            NumberAnimation { duration: 100 }
        }
    }

    Image {
        id: iconImage
        anchors.centerIn: parent
        width: root.iconSize
        height: root.iconSize
        visible: root.effectiveIcon !== ""
        opacity: root.showingOff ? 0.6 : 1
        source: root.effectiveIcon !== "" ? Quickshell.iconPath(root.effectiveIcon, true) : ""
        fillMode: Image.PreserveAspectFit
        sourceSize.width: root.iconSize
        sourceSize.height: root.iconSize

        Behavior on opacity {
            NumberAnimation { duration: 120 }
        }
    }

    ColorOverlay {
        anchors.fill: iconImage
        visible: iconImage.visible
        source: iconImage
        color: root.iconColor
        opacity: root.showingOff ? 0.6 : 1

        Behavior on opacity {
            NumberAnimation { duration: 120 }
        }
    }

    MouseArea {
        id: area
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: {
            if (root.checkable)
                root.checked = !root.checked
            root.clicked()
        }
    }
}
