import QtQuick
import "../../ui"
import "../../services"

Item {
    id: root

    signal clockClicked()

    implicitWidth: row.implicitWidth + theme.spacing.lg * 2
    implicitHeight: theme.notch.idleHeight

    Theme { id: theme }
    Media { id: media }

    Row {
        id: row
        anchors.centerIn: parent
        height: parent.height
        spacing: theme.spacing.md

        NowPlaying {
            anchors.verticalCenter: parent.verticalCenter
            visible: media.active
            player: media.player
        }

        Rectangle {
            anchors.verticalCenter: parent.verticalCenter
            visible: media.active
            width: 1
            height: 14
            color: theme.colors.notchHover
        }

        Clock {
            anchors.verticalCenter: parent.verticalCenter
            onClicked: root.clockClicked()
        }

        Rectangle {
            anchors.verticalCenter: parent.verticalCenter
            width: 1
            height: 14
            color: theme.colors.notchHover
        }

        WorkspaceDots {
            anchors.verticalCenter: parent.verticalCenter
        }
    }
}