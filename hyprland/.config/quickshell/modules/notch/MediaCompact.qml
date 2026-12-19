import QtQuick
import Quickshell.Widgets
import "../../ui"
import "../../ui/components"

Item {
    id: root

    property var player: null

    signal opened()
    signal clockClicked()

    readonly property real sideWidth: Math.max(20, wave.implicitWidth)

    implicitWidth: row.implicitWidth + theme.spacing.lg * 2
    implicitHeight: theme.notch.idleHeight

    Theme { id: theme }

    MouseArea {
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.opened()
    }

    Row {
        id: row
        anchors.centerIn: parent
        height: parent.height
        spacing: theme.spacing.lg + theme.spacing.md

        Item {
            anchors.verticalCenter: parent.verticalCenter
            width: root.sideWidth
            height: parent.height

        ClippingRectangle {
            anchors.centerIn: parent
            width: 20
            height: 20
            radius: 6
            color: Qt.rgba(
                theme.colors.primaryText.r,
                theme.colors.primaryText.g,
                theme.colors.primaryText.b,
                0.08
            )

            Image {
                id: cover
                anchors.fill: parent
                fillMode: Image.PreserveAspectCrop
                asynchronous: true
                source: root.player ? root.player.trackArtUrl || "" : ""
            }

            Icon {
                anchors.centerIn: parent
                visible: cover.status !== Image.Ready
                name: "audio-x-generic-symbolic"
                size: 12
                color: theme.colors.secondaryText
            }
        }
        }

        Clock {
            anchors.verticalCenter: parent.verticalCenter
            onClicked: root.clockClicked()
        }

        Item {
            anchors.verticalCenter: parent.verticalCenter
            width: root.sideWidth
            height: parent.height

            MediaVisualizer {
                id: wave
                anchors.centerIn: parent
                active: root.player !== null && root.player.isPlaying
                opacity: active ? 1 : 0.45

                Behavior on opacity {
                    NumberAnimation { duration: theme.animation.fast }
                }
            }
        }
    }
}