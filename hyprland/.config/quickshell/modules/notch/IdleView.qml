import QtQuick
import "../../ui"

Item {
    id: root

    implicitWidth: row.implicitWidth + theme.spacing.lg * 2
    implicitHeight: theme.notch.idleHeight

    Theme { id: theme }

    Row {
        id: row
        anchors.centerIn: parent
        height: parent.height
        spacing: theme.spacing.md

        Clock {
            anchors.verticalCenter: parent.verticalCenter
        }
    }
}