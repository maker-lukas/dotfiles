import QtQuick
import Quickshell.Widgets
import "../../ui"
import "../../ui/components"

Item {
    id: root

    readonly property real rowWidth: row.implicitWidth
    readonly property real clockWidth: clock.implicitWidth
    readonly property real waveWidth: wave.implicitWidth
    readonly property real waveHeight: wave.implicitHeight

    property var player: null
    property bool active: false
    property bool closing: false

    signal opened()
    signal clockClicked()

    readonly property real sideWidth: Math.max(20, wave.implicitWidth)

    implicitWidth: row.implicitWidth + theme.spacing.lg * 2
    implicitHeight: theme.notch.idleHeight

    Theme { id: theme }

    MouseArea {
        anchors.fill: parent
        enabled: root.active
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
            id: art
            visible: false
            anchors.left: parent.left
            anchors.verticalCenter: parent.verticalCenter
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

        StaggeredFade {
            width: clock.implicitWidth
            height: parent.height
            anchors.verticalCenter: parent.verticalCenter
            shown: root.active
            showDelay: root.closing ? 190 : 0
            showDuration: root.closing ? 100 : 140
            hideDelay: 0
            hideDuration: 70

            Clock {
                id: clock
                anchors.centerIn: parent
                onClicked: root.clockClicked()
            }
        }

        Item {
            anchors.verticalCenter: parent.verticalCenter
            width: root.sideWidth
            height: parent.height

            MediaVisualizer {
                id: wave
                visible: false
                active: false
                anchors.centerIn: parent
                // active: root.player !== null && root.player.isPlaying
                opacity: active ? 1 : 0.45

                Behavior on opacity {
                    NumberAnimation { duration: theme.animation.fast }
                }
            }
        }
    }
}