import QtQuick
import "../../ui"
import "../../ui/components"

Item {
    id: root

    property var player: null

    Theme { id: theme }

    implicitWidth: row.implicitWidth
    implicitHeight: theme.notch.idleHeight

    Row {
        id: row
        anchors.verticalCenter: parent.verticalCenter
        spacing: theme.spacing.sm

        MediaVisualizer {
            anchors.verticalCenter: parent.verticalCenter
            active: root.player !== null && root.player.isPlaying
            opacity: active ? 1 : 0.45
            Behavior on opacity {
                NumberAnimation {
                    duration: theme.animation.fast
                }
            }
        }

        Item {
            anchors.verticalCenter: parent.verticalCenter
            width: 24
            height: 24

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
                size: 15
                color: theme.colors.primaryText
                name: root.player !== null && root.player.isPlaying
                    ? "media-playback-pause-symbolic"
                    : "media-playback-start-symbolic"
            }

            MouseArea {
                id: mouse
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: if (root.player && root.player.canTogglePlaying) root.player.togglePlaying()
            }
        }
    }
}