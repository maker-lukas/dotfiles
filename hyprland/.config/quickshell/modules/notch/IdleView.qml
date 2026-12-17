import QtQuick
import "../../ui"
import "../../services"

Item {
    id: root

    signal clockClicked()
    signal mediaClicked()

    readonly property real sideWidth: Math.max(
        media.active ? nowPlaying.implicitWidth : 0,
        workspaceDots.implicitWidth
    )

    implicitWidth: row.implicitWidth + theme.spacing.lg * 2
    implicitHeight: theme.notch.idleHeight

    Theme { id: theme }

    property var media: null

    Row {
        id: row
        anchors.centerIn: parent
        height: parent.height
        spacing: theme.spacing.md

        Item {
            anchors.verticalCenter: parent.verticalCenter
            width: root.sideWidth
            height: parent.height

            NowPlaying {
                id: nowPlaying
                anchors.centerIn: parent
                visible: media.active
                player: media.player
                onOpened: root.mediaClicked()
            }
        }

        Rectangle {
            anchors.verticalCenter: parent.verticalCenter
            width: 1
            height: 14
            color: theme.colors.notchHover
            opacity: media.active ? 1 : 0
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

        Item {
            anchors.verticalCenter: parent.verticalCenter
            width: root.sideWidth
            height: parent.height

            WorkspaceDots {
                id: workspaceDots
                anchors.centerIn: parent
            }
        }
    }
}