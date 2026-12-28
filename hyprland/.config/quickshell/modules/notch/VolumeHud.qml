import QtQuick
import "../../ui"
import "../../ui/components"

Item {
    id: root

    property real volume: 0
    property bool muted: false
    property string outputName: ""
    property string iconName: "audio-volume-high-symbolic"
    property bool dragging: false

    readonly property real level: root.muted
        ? 0
        : Math.max(0, Math.min(1, root.volume))
    readonly property int percent: Math.round(root.level * 100)

    signal volumeRequested(real value)
    signal interactionStarted()
    signal interactionEnded()
    signal muteToggled()

    implicitWidth: 332
    implicitHeight: 104

    Theme { id: theme }

    Item {
        id: header
        anchors.top: parent.top
        anchors.topMargin: 18
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.leftMargin: 18
        anchors.rightMargin: 18
        height: 32

        Rectangle {
            id: iconBox
            anchors.left: parent.left
            anchors.top: parent.top
            width: 28
            height: 28
            radius: theme.radius.xs
            color: Qt.rgba(
                theme.colors.primaryText.r,
                theme.colors.primaryText.g,
                theme.colors.primaryText.b,
                0.08
            )

            Icon {
                anchors.centerIn: parent
                name: root.iconName
                size: 16
                color: root.muted ? theme.colors.secondaryText : theme.colors.primaryText
            }

            MouseArea {
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: root.muteToggled()
            }
        }

        Text {
            id: titleText
            anchors.left: iconBox.right
            anchors.leftMargin: 10
            anchors.top: parent.top
            text: "Volume"
            color: theme.colors.primaryText
            font.family: Fonts.text
            font.pixelSize: 14
            font.variableAxes: ({ "wght": 600 })
        }

        Text {
            anchors.left: titleText.left
            anchors.top: titleText.bottom
            anchors.topMargin: 1
            anchors.right: percentText.left
            anchors.rightMargin: 10
            text: root.outputName
            color: theme.colors.secondaryText
            elide: Text.ElideRight
            textFormat: Text.PlainText
            font.family: Fonts.text
            font.pixelSize: 11
            font.variableAxes: ({ "wght": 450 })
        }

        Text {
            id: percentText
            anchors.right: parent.right
            anchors.top: parent.top
            text: root.muted ? "Muted" : root.percent + "%"
            color: root.muted ? theme.colors.secondaryText : theme.colors.primaryText
            font.family: Fonts.text
            font.pixelSize: 14
            font.variableAxes: ({ "wght": 600 })
            font.features: { "tnum": 1 }
        }
    }

    Rectangle {
        id: track
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.leftMargin: 16
        anchors.rightMargin: 16
        anchors.bottomMargin: 16
        height: 24
        radius: height / 2
        color: Qt.rgba(
            theme.colors.primaryText.r,
            theme.colors.primaryText.g,
            theme.colors.primaryText.b,
            trackMouse.containsMouse || root.dragging ? 0.14 : 0.10
        )

        Behavior on color {
            ColorAnimation { duration: theme.animation.fast }
        }

        Rectangle {
            id: fill
            anchors.left: parent.left
            anchors.top: parent.top
            anchors.bottom: parent.bottom
            width: root.level <= 0
                ? 0
                : Math.min(
                    track.width,
                    track.height + root.level * Math.max(0, track.width - track.height)
                )
            radius: track.radius
            color: root.muted ? theme.colors.secondaryText : theme.colors.accent

            Behavior on width {
                enabled: !root.dragging
                NumberAnimation {
                    duration: theme.animation.fast
                    easing.type: Easing.OutCubic
                }
            }

            Behavior on color {
                ColorAnimation {
                    duration: theme.animation.fast
                }
            }
        }
    }

    MouseArea {
        id: trackMouse
        x: track.x
        y: track.y - 8
        width: track.width
        height: track.height + 16
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        preventStealing: true

        function valueAt(px) {
            const usableWidth = Math.max(1, track.width - track.height)
            return Math.max(0, Math.min(1, (px - track.height) / usableWidth))
        }

        onPressed: mouse => {
            root.dragging = true
            root.interactionStarted()
            root.volumeRequested(valueAt(mouse.x))
        }

        onPositionChanged: mouse => {
            if (pressed)
                root.volumeRequested(valueAt(mouse.x))
        }

        onReleased: {
            root.dragging = false
            root.interactionEnded()
        }

        onCanceled: {
            root.dragging = false
            root.interactionEnded()
        }

        onWheel: wheel => {
            const dy = wheel.angleDelta.y
            if (dy === 0)
                return
            root.volumeRequested(Math.max(
                0,
                Math.min(1, root.level + (dy > 0 ? 0.05 : -0.05))
            ))
            wheel.accepted = true
        }
    }
}