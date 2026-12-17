import QtQuick
import "../../ui"

Item {
    id: root

    signal opened()

    property var player: null

    Theme { id: theme }

    implicitWidth: wave.implicitWidth
    implicitHeight: theme.notch.idleHeight

    MediaVisualizer {
        id: wave
        anchors.centerIn: parent
        active: root.player !== null && root.player.isPlaying
        opacity: active ? 1 : 0.45

        Behavior on opacity {
            NumberAnimation { duration: theme.animation.fast }
        }
    }

    MouseArea {
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.opened()
    }
}