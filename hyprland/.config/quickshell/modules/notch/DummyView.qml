import QtQuick
import "../../ui"

Item {
    id: root

    signal closeRequested()

    implicitWidth: 408
    implicitHeight: 160

    Theme { id: theme }

    Text {
        anchors.centerIn: parent
        text: "dummy panel — click to close"
        color: theme.colors.primaryText
        font.family: Fonts.text
        font.pixelSize: theme.typography.body
    }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: root.closeRequested()
    }
}