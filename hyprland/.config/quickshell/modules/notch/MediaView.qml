import QtQuick
import Quickshell.Services.Mpris
import Quickshell.Widgets
import "../../ui"
import "../../ui/components"

Item {
    id: root

    property var player: null
    property int tick: 0

    signal closeRequested()

    readonly property real progressRatio: {
        root.tick
        if (!player || !player.lengthSupported)
            return 0
        const len = player.length
        if (!(len > 0))
            return 0
        return Math.max(0, Math.min(1, player.position / len))
    }

    readonly property string artistText: {
        if (!player)
            return ""
        if (player.trackArtist)
            return player.trackArtist
        return (player.trackArtists || []).join(", ")
    }

    implicitWidth: 408
    implicitHeight: 158

    Theme { id: theme }

    function formatTime(seconds) {
        if (!isFinite(seconds) || seconds < 0)
            seconds = 0
        const total = Math.floor(seconds)
        const m = Math.floor(total / 60)
        const s = total % 60
        return m + ":" + (s < 10 ? "0" : "") + s
    }

    function remainingText() {
        if (!player || !player.lengthSupported)
            return ""
        return "-" + formatTime(Math.max(0, player.length - player.position))
    }

    function cycleLoop() {
        if (!player || !player.loopSupported)
            return
        player.loopState = player.loopState === MprisLoopState.None
            ? MprisLoopState.Track
            : player.loopState === MprisLoopState.Track
                ? MprisLoopState.Playlist
                : MprisLoopState.None
    }

    function seekAt(px, width) {
        if (!player || !player.canSeek || !player.lengthSupported || !(width > 0))
            return
        const len = player.length
        if (!(len > 0))
            return
        const target = Math.max(0, Math.min(1, px / width)) * len
        player.seek(target - player.position)
    }

    Timer {
        interval: 500
        repeat: true
        running: root.visible && root.player !== null && root.player.isPlaying
        onTriggered: root.tick++
    }

    // Artwork
    ClippingRectangle {
        id: art
        width: 64
        height: 64
        radius: 14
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
            size: 24
            color: theme.colors.secondaryText
        }
    }

    // Title / artist
    Column {
        x: art.width + theme.spacing.lg
        y: 4
        width: root.width - x - wave.width - theme.spacing.md
        spacing: 2

        Text {
            width: parent.width
            text: root.player
                ? root.player.trackTitle || root.player.identity || "Unknown title"
                : ""
            color: theme.colors.primaryText
            elide: Text.ElideRight
            textFormat: Text.PlainText
            font.family: Fonts.text
            font.pixelSize: theme.typography.heading2
            font.variableAxes: ({ "wght": 700 })
        }

        Text {
            width: parent.width
            visible: text.length > 0
            text: root.artistText
            color: theme.colors.secondaryText
            elide: Text.ElideRight
            textFormat: Text.PlainText
            font.family: Fonts.text
            font.pixelSize: theme.typography.body
            font.variableAxes: ({ "wght": 400 })
        }
    }

    // Small playing wave top-right
    MediaVisualizer {
        id: wave
        anchors.top: parent.top
        anchors.right: parent.right
        anchors.topMargin: 8
        barCount: 6
        barWidth: 3
        barGap: 2
        maxHeight: 16
        minHeight: 2
        active: root.player !== null && root.player.isPlaying
        opacity: active ? 1 : 0.35

        Behavior on opacity {
            NumberAnimation { duration: theme.animation.fast }
        }
    }

    // Progress row
    Item {
        id: progressBlock
        x: 0
        y: art.height + 18
        width: root.width
        height: 18

        Text {
            id: elapsed
            anchors.left: parent.left
            anchors.verticalCenter: parent.verticalCenter
            text: root.formatTime(root.player ? root.player.position : 0)
            color: theme.colors.secondaryText
            font.family: Fonts.text
            font.pixelSize: theme.typography.status
            font.features: { "tnum": 1 }
            font.variableAxes: ({ "wght": 500 })
        }

        Text {
            id: remaining
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            text: root.remainingText()
            color: theme.colors.secondaryText
            font.family: Fonts.text
            font.pixelSize: theme.typography.status
            font.features: { "tnum": 1 }
            font.variableAxes: ({ "wght": 500 })
        }

        Item {
            id: barArea
            anchors.left: elapsed.right
            anchors.right: remaining.left
            anchors.leftMargin: 10
            anchors.rightMargin: 10
            anchors.verticalCenter: parent.verticalCenter
            height: 18

            Rectangle {
                id: trackBg
                anchors.verticalCenter: parent.verticalCenter
                width: parent.width
                height: 5
                radius: 2.5
                color: theme.colors.notchHover

                Rectangle {
                    width: trackBg.width * root.progressRatio
                    height: parent.height
                    radius: parent.radius
                    color: theme.colors.primaryText
                }
            }

            MouseArea {
                anchors.fill: parent
                enabled: root.player !== null && root.player.canSeek
                cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor

                onPressed: event => root.seekAt(event.x, barArea.width)
                onPositionChanged: event => {
                    if (pressed)
                        root.seekAt(event.x, barArea.width)
                }
            }
        }
    }

    // Controls row — prev/play/next prominent, shuffle/repeat subtle when supported
    Row {
        id: controls
        anchors.top: progressBlock.bottom
        anchors.topMargin: 18
        anchors.horizontalCenter: parent.horizontalCenter
        spacing: theme.spacing.lg

        MediaButton {
            visible: root.player !== null && root.player.canGoPrevious
            iconSize: 26
            icon: "media-skip-backward-symbolic"
            onClicked: if (root.player) root.player.previous()
        }

        MediaButton {
            visible: root.player !== null && root.player.canTogglePlaying
            iconSize: 28
            icon: root.player && root.player.isPlaying
                ? "media-playback-pause-symbolic"
                : "media-playback-start-symbolic"
            onClicked: if (root.player) root.player.togglePlaying()
        }

        MediaButton {
            visible: root.player !== null && root.player.canGoNext
            iconSize: 26
            icon: "media-skip-forward-symbolic"
            onClicked: if (root.player) root.player.next()
        }
    }
}