import QtQuick
import Quickshell
import Quickshell.Widgets
import "../../ui"
import "../../ui/components"

FocusScope {
    id: root

    property var player: null
    property bool active: false
    property int tick: 0
    property bool scrubbing: false
    property real scrubRatio: 0
    property real pendingRatio: -1

    readonly property real waveWidth: wave.width

    signal closeRequested()
    signal deviceRequested()

    readonly property real progressRatio: {
        root.tick
        if (!player || !player.lengthSupported)
            return 0
        const len = player.length
        if (!(len > 0))
            return 0
        return Math.max(0, Math.min(1, player.position / len))
    }

    readonly property real displayRatio: scrubbing
        ? scrubRatio
        : pendingRatio >= 0 ? pendingRatio : progressRatio

    readonly property var meta: root.player && root.player.metadata
        ? root.player.metadata
        : ({})

    readonly property string artistText: {
        if (!root.player)
            return ""
        const raw = root.meta["xesam:artist"]
        if (Array.isArray(raw) && raw.length > 0)
            return raw.join(", ")
        if (raw && typeof raw === "string")
            return raw
        if (root.player.trackArtist)
            return root.player.trackArtist
        return (root.player.trackArtists || []).join(", ")
    }

    readonly property string xesamUrl: String(root.meta["xesam:url"] || "")
    readonly property string rawTrackId: String(root.meta["mpris:trackid"] || "")

    readonly property string spotifyTrackId: {
        let m = root.rawTrackId.match(/\/com\/spotify\/track\/([A-Za-z0-9]+)/)
        if (m)
            return m[1]
        m = root.xesamUrl.match(/open\.spotify\.com\/track\/([A-Za-z0-9]+)/)
        if (m)
            return m[1]
        return ""
    }

    readonly property bool isAd: root.rawTrackId.includes("/ad/")
    readonly property bool isSpotify: root.spotifyTrackId !== ""
        || /spotify/i.test(((root.player && root.player.identity) || "")
            + " " + ((root.player && root.player.desktopEntry) || ""))

    readonly property string titleUrl: {
        if (!root.player || root.isAd)
            return ""
        if (root.spotifyTrackId)
            return "spotify:track:" + root.spotifyTrackId
        if (/^(https?:\/\/|file:\/\/)/.test(root.xesamUrl))
            return root.xesamUrl
        const title = (root.player && root.player.trackTitle) || ""
        const q = (title + " " + root.artistText).trim()
        return q ? "https://www.google.com/search?q=" + encodeURIComponent(q) : ""
    }

    readonly property string artistUrl: {
        if (!root.player || root.isAd || root.artistText.length === 0)
            return ""
        if (root.isSpotify) {
            return "spotify:search:"
                + encodeURIComponent(root.artistText).replace(/%20/g, "+")
        }
        return "https://www.google.com/search?q=" + encodeURIComponent(root.artistText)
    }

    function openLink(url) {
        if (!url)
            return
        if (url.startsWith("spotify:"))
            Quickshell.execDetached(["/usr/bin/spotify", "--uri=" + url])
        else
            Quickshell.execDetached(["/usr/bin/xdg-open", url])
        root.closeRequested()
    }

    implicitWidth: 308
    implicitHeight: 158

    focus: active

    onActiveChanged: {
        if (active)
            Qt.callLater(() => root.forceActiveFocus())
    }

    Keys.onEscapePressed: root.closeRequested()
    Keys.onSpacePressed: {
        if (root.player && root.player.canTogglePlaying)
            root.player.togglePlaying()
    }

    Theme { id: theme }

    function formatTime(seconds) {
        if (!isFinite(seconds) || seconds < 0)
            seconds = 0
        const total = Math.floor(seconds)
        const m = Math.floor(total / 60)
        const s = total % 60
        return m + ":" + (s < 10 ? "0" : "") + s
    }

    function currentPosition() {
        const _tick = root.tick
        if (!player)
            return 0
        if (scrubbing && player.lengthSupported)
            return scrubRatio * player.length
        if (pendingRatio >= 0 && player.lengthSupported)
            return pendingRatio * player.length
        return player.position
    }

    function checkSeekSettled() {
        if (pendingRatio < 0 || !player || !player.lengthSupported)
            return
        const len = player.length
        if (!(len > 0))
            return
        if (Math.abs(player.position / len - pendingRatio) < 0.015)
            pendingRatio = -1
    }

    function remainingText() {
        if (!player || !player.lengthSupported)
            return ""
        return "-" + formatTime(Math.max(0, player.length - root.currentPosition()))
    }

    Timer {
        interval: 16
        repeat: true
        running: root.active && root.player !== null && root.player.isPlaying
        onTriggered: {
            root.tick++
            root.checkSeekSettled()
        }
    }

    Timer {
        id: seekSettle
        interval: 700
        onTriggered: {
            root.pendingRatio = -1
            root.tick++
        }
    }

    ClippingRectangle {
        id: art
        visible: false
        x: 0
        y: 6.2
        width: 59.6
        height: 59.6
        radius: 12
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
            size: 22
            color: theme.colors.secondaryText
        }
    }

    StaggeredFade {
        x: art.width + 8.825
        y: 17.24
        width: root.width - x - wave.width - 10
        height: titleColumn.implicitHeight
        shown: root.active
        showDelay: 0
        showDuration: 160
        hideDelay: 30
        hideDuration: 110

        Column {
            id: titleColumn
            anchors.fill: parent
            spacing: 2.5

        Item {
            width: parent.width
            height: titleText.implicitHeight

            Text {
                id: titleText
                anchors.left: parent.left
                anchors.verticalCenter: parent.verticalCenter
                width: parent.width
                text: root.player
                    ? root.player.trackTitle || root.player.identity || "Unknown title"
                    : ""
                color: theme.colors.primaryText
                elide: Text.ElideRight
                textFormat: Text.PlainText
                font.family: Fonts.text
                font.pixelSize: 18
                font.variableAxes: ({ "wght": 600 })
                font.underline: titleMouse.containsMouse && root.titleUrl !== ""
            }

            MouseArea {
                id: titleMouse
                anchors.left: parent.left
                anchors.verticalCenter: parent.verticalCenter
                width: Math.min(titleText.implicitWidth, titleText.width)
                height: parent.height
                hoverEnabled: true
                enabled: root.titleUrl !== ""
                cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
                onClicked: root.openLink(root.titleUrl)
            }
        }

        Item {
            width: parent.width
            height: artistText.implicitHeight
            visible: root.artistText.length > 0

            Text {
                id: artistText
                anchors.left: parent.left
                anchors.verticalCenter: parent.verticalCenter
                width: parent.width
                text: root.artistText
                color: theme.colors.secondaryText
                elide: Text.ElideRight
                textFormat: Text.PlainText
                font.family: Fonts.text
                font.pixelSize: 12
                font.variableAxes: ({ "wght": 400 })
                font.underline: artistMouse.containsMouse && root.artistUrl !== ""
            }

            MouseArea {
                id: artistMouse
                anchors.left: parent.left
                anchors.verticalCenter: parent.verticalCenter
                width: Math.min(artistText.implicitWidth, artistText.width)
                height: parent.height
                hoverEnabled: true
                enabled: root.artistUrl !== ""
                cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
                onClicked: root.openLink(root.artistUrl)
            }
        }
        }
    }

    MediaVisualizer {
        id: wave
        visible: false
        active: false
        anchors.top: parent.top
        anchors.topMargin: 6.2
        anchors.right: parent.right
        barCount: 6
        barWidth: 3
        barGap: 2
        maxHeight: 16
        minHeight: 2
        // active: root.player !== null && root.player.isPlaying
        opacity: active ? 1 : 0.35

        Behavior on opacity {
            NumberAnimation { duration: theme.animation.fast }
        }
    }

    StaggeredFade {
        x: 0
        y: 84.73
        width: root.width
        height: 14
        shown: root.active
        showDelay: 30
        showDuration: 160
        hideDelay: 20
        hideDuration: 110

        Item {
            id: progressBlock
            anchors.fill: parent

        Text {
            id: elapsed
            anchors.left: parent.left
            anchors.verticalCenter: parent.verticalCenter
            text: root.formatTime(root.currentPosition())
            color: theme.colors.secondaryText
            font.family: Fonts.text
            font.pixelSize: 12
            font.variableAxes: ({ "wght": 500 })
            font.features: { "tnum": 1 }
        }

        Text {
            id: remaining
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            text: root.remainingText()
            color: theme.colors.secondaryText
            font.family: Fonts.text
            font.pixelSize: 12
            font.variableAxes: ({ "wght": 500 })
            font.features: { "tnum": 1 }
        }

        Item {
            id: barArea
            anchors.left: elapsed.right
            anchors.right: remaining.left
            anchors.leftMargin: 12
            anchors.rightMargin: 12
            anchors.verticalCenter: parent.verticalCenter
            height: 14

            Rectangle {
                id: trackBg
                anchors.verticalCenter: parent.verticalCenter
                width: parent.width
                height: 5
                radius: 2.5
                color: theme.colors.notchHover

                Rectangle {
                    width: trackBg.width * root.displayRatio
                    height: parent.height
                    radius: parent.radius
                    color: theme.colors.primaryText
                }
            }

            MouseArea {
                anchors.fill: parent
                enabled: root.player !== null && root.player.canSeek
                cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor

                onPressed: event => {
                    if (!enabled)
                        return
                    seekSettle.stop()
                    root.pendingRatio = -1
                    root.scrubbing = true
                    root.scrubRatio = Math.max(0, Math.min(1, event.x / barArea.width))
                }

                onPositionChanged: event => {
                    if (!pressed || !root.scrubbing)
                        return
                    root.scrubRatio = Math.max(0, Math.min(1, event.x / barArea.width))
                }

                onReleased: event => {
                    if (!root.scrubbing)
                        return
                    const ratio = root.scrubRatio
                    root.scrubbing = false
                    if (root.player && root.player.canSeek && root.player.lengthSupported) {
                        const target = ratio * root.player.length
                        root.pendingRatio = ratio
                        root.player.seek(target - root.player.position)
                        seekSettle.restart()
                    }
                    root.tick++
                }

                onCanceled: {
                    root.scrubbing = false
                    root.pendingRatio = -1
                    seekSettle.stop()
                }
            }
        }
        }
    }

    StaggeredFade {
        anchors.fill: parent
        shown: root.active
        showDelay: 60
        showDuration: 160
        hideDelay: 0
        hideDuration: 110

        Row {
            id: controls
            y: 112.73
            anchors.horizontalCenter: parent.horizontalCenter
            height: 44
            spacing: 30

        MediaButton {
            visible: root.player !== null && root.player.canGoPrevious
            anchors.verticalCenter: parent.verticalCenter
            width: 40
            height: 40
            iconSize: 40
            icon: "media-seek-backward-symbolic"
            onClicked: if (root.player) root.player.previous()
        }

        MediaButton {
            visible: root.player !== null && root.player.canTogglePlaying
            anchors.verticalCenter: parent.verticalCenter
            width: 44
            height: 44
            iconSize: 38
            icon: root.player && root.player.isPlaying
                ? "media-playback-pause-symbolic"
                : "media-playback-start-symbolic"
            onClicked: if (root.player) root.player.togglePlaying()
        }

        MediaButton {
            visible: root.player !== null && root.player.canGoNext
            anchors.verticalCenter: parent.verticalCenter
            width: 40
            height: 40
            iconSize: 40
            icon: "media-seek-forward-symbolic"
            onClicked: if (root.player) root.player.next()
        }
        }
    }
}