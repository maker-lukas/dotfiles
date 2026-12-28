import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Hyprland
import Quickshell.Widgets
import "../../ui"
import "../../ui/components"
import "../../services"

Scope {
    id: root

    property string page: ""

    property string hud: ""

    property bool closing: false
    property bool morphAnimating: false
    property bool revealDelay: false

    property int morphDuration: root.closing ? 280 : 250
    property var morphEasing: root.closing ? Easing.InOutCubic : Easing.OutQuad

    property bool mediaHold: false
    property int volumeHideDelay: 1800
    property bool volumeClosing: false
    property bool volumeDragging: false

    property var cachedNotification: null
    property bool notificationLeaving: false

    readonly property var incomingNotification: notifications.currentPopup
    readonly property var currentNotification: root.incomingNotification
        || (root.notificationLeaving ? root.cachedNotification : null)
    readonly property bool hasNotification: root.currentNotification !== null

    readonly property bool mediaPlaying: mediaService.player !== null
        && mediaService.player.isPlaying

    readonly property string activity: (root.mediaPlaying || root.mediaHold)
        ? "mediaCompact"
        : ""

    onMediaPlayingChanged: {
        if (root.mediaPlaying) {
            root.closing = false
            root.morphAnimating = false
            root.revealDelay = false
            mediaRevealTimer.stop()
            mediaHideTimer.stop()
            root.mediaHold = true
        } else if (root.mediaHold) {
            mediaHideTimer.restart()
        }
    }

    Component.onCompleted: if (root.mediaPlaying) root.mediaHold = true

    onIncomingNotificationChanged: {
        if (root.incomingNotification) {
            root.cachedNotification = root.incomingNotification
            root.notificationLeaving = false
            notificationExitTimer.stop()
            if (root.page === "" && root.view === "notification") {
                root.closing = false
                root.morphAnimating = false
                root.revealDelay = false
                mediaRevealTimer.stop()
            }
        } else if (root.cachedNotification) {
            root.notificationLeaving = true
            notificationExitTimer.restart()
            if (root.page === "") {
                root.closing = true
                root.revealDelay = false
                mediaRevealTimer.stop()
            }
        }
    }

    function finishNotificationExit() {
        if (!root.notificationLeaving)
            return
        if (root.page === "") {
            if (root.activity !== "") {
                root.revealDelay = true
                mediaRevealTimer.restart()
            } else {
                root.revealDelay = false
                mediaRevealTimer.stop()
            }
        }
        root.notificationLeaving = false
        root.cachedNotification = null
    }

    onViewChanged: {
        if (root.view === "notification") {
            root.closing = false
            root.morphAnimating = false
            root.revealDelay = false
            mediaRevealTimer.stop()
        }
    }

    readonly property string baseView: root.page !== ""
        ? root.page
        : root.hasNotification
            ? "notification"
            : root.activity !== "" ? root.activity : "idle"

    readonly property string view: root.hud !== "" ? root.hud : root.baseView
    readonly property string layoutView: root.volumeClosing ? root.baseView : root.view
    readonly property bool pageOverlay: (root.hud !== "" && !root.volumeClosing) || root.page !== ""
    readonly property bool overlay: root.pageOverlay || root.hasNotification
    readonly property bool showMedia: !root.revealDelay
        && (root.view === "mediaCompact" || root.view === "media")

    function clearVolumeHud() {
        volumeHideTimer.stop()
        volumeCloseTimer.stop()
        root.hud = ""
        root.volumeClosing = false
        root.volumeDragging = false
    }

    function openPage(next) {
        root.closing = false
        root.morphAnimating = next === "media" && root.view === "mediaCompact"
        root.revealDelay = false
        mediaRevealTimer.stop()
        root.clearVolumeHud()
        root.page = next
    }

    function closePage() {
        const fromPage = root.page
        root.closing = true
        root.morphAnimating = fromPage === "media"
        root.page = ""
        root.clearVolumeHud()
        if (fromPage !== "" && fromPage !== "media" && root.activity !== "") {
            root.revealDelay = true
            mediaRevealTimer.restart()
        } else {
            root.revealDelay = false
            mediaRevealTimer.stop()
        }
    }

    function showVolumeHud() {
        volumeCloseTimer.stop()
        root.volumeClosing = false
        root.hud = "volume"
        root.closing = false
        root.morphAnimating = false
        root.revealDelay = false
        mediaRevealTimer.stop()
        if (!volumeDragging)
            volumeHideTimer.restart()
    }

    function hideVolumeHud() {
        if (root.hud !== "volume" || root.volumeClosing || root.volumeDragging)
            return
        volumeHideTimer.stop()
        root.closing = true
        root.morphAnimating = false
        root.volumeClosing = true
        volumeCloseTimer.restart()
    }

    function finishVolumeClose() {
        if (!root.volumeClosing)
            return
        root.hud = ""
        root.volumeClosing = false
    }

    function toggleLauncher() {
        if (root.page === "launcher")
            root.closePage()
        else
            root.openPage("launcher")
    }

    function dismissNotification() {
        if (root.notificationLeaving || !root.incomingNotification)
            return
        notifications.dismissPopup(root.incomingNotification.entryKey)
    }

    readonly property real contentWidth: {
        if (root.layoutView === "volume")
            return volumeHud.implicitWidth
        if (root.layoutView === "launcher")
            return launcherView.implicitWidth + theme.spacing.lg * 2
        if (root.layoutView === "media")
            return mediaView.implicitWidth + theme.spacing.lg * 2
        if (root.layoutView === "notification")
            return notificationPopup.implicitWidth + theme.spacing.lg * 2
        if (root.layoutView === "mediaCompact")
            return Math.max(theme.notch.idleWidth, mediaCompact.implicitWidth)
        return Math.max(theme.notch.idleWidth, idleView.implicitWidth)
    }

    readonly property real contentHeight: {
        if (root.layoutView === "volume")
            return volumeHud.implicitHeight
        if (root.layoutView === "launcher")
            return launcherView.implicitHeight + theme.spacing.lg * 2
        if (root.layoutView === "media")
            return mediaView.implicitHeight + theme.spacing.lg * 2
        if (root.layoutView === "notification")
            return notificationPopup.implicitHeight + theme.spacing.lg * 2
        return theme.notch.idleHeight
    }

    Theme { id: theme }
    Media { id: mediaService }
    Audio {
        id: audioService
        onChanged: root.showVolumeHud()
    }

    Notifications {
        id: notifications
        timersSuspended: root.page !== "" || root.hud !== ""
    }

    Timer {
        id: notificationExitTimer
        interval: 150
        onTriggered: root.finishNotificationExit()
    }

    Timer {
        id: mediaHideTimer
        interval: 2500
        onTriggered: {
            if (!root.mediaPlaying) {
                root.closing = true
                root.morphAnimating = false
                root.revealDelay = false
                mediaRevealTimer.stop()
                root.mediaHold = false
            }
        }
    }

    Timer {
        id: mediaRevealTimer
        interval: Math.max(0, root.morphDuration - 40)
        onTriggered: root.revealDelay = false
    }

    Timer {
        id: volumeHideTimer
        interval: root.volumeHideDelay
        onTriggered: root.hideVolumeHud()
    }

    Timer {
        id: volumeCloseTimer
        interval: root.morphDuration
        onTriggered: root.finishVolumeClose()
    }

    PanelWindow {
        anchors {
            top: true
            left: true
            right: true
        }

        implicitHeight: theme.notch.idleHeight
        exclusiveZone: theme.notch.idleHeight
        color: "transparent"
        mask: Region {}
        WlrLayershell.layer: WlrLayer.Bottom
    }

    PanelWindow {
        id: outside

        visible: root.pageOverlay
        anchors {
            top: true
            bottom: true
            left: true
            right: true
        }
        exclusionMode: ExclusionMode.Ignore
        color: "transparent"
        WlrLayershell.layer: WlrLayer.Top
        WlrLayershell.namespace: "notch-outside"

        mask: Region {
            item: outsideArea
            Region {
                intersection: Intersection.Subtract
                x: Math.round((outside.width - island.width) / 2)
                y: 0
                width: Math.round(island.width)
                height: Math.round(island.height)
            }
        }

        MouseArea {
            id: outsideArea
            anchors.fill: parent
            acceptedButtons: Qt.AllButtons
            onPressed: {
                if (root.hud === "volume" && !root.volumeClosing)
                    root.hideVolumeHud()
                else
                    root.closePage()
            }
        }
    }

    PanelWindow {
        id: window

        anchors {
            top: true
            left: true
            right: true
        }

        implicitWidth: Math.max(680, root.contentWidth + theme.notch.flare * 2)
        implicitHeight: 720
        exclusionMode: ExclusionMode.Ignore
        color: "transparent"
        mask: Region { item: island }

        WlrLayershell.layer: WlrLayer.Top
        WlrLayershell.namespace: "notch"
        WlrLayershell.keyboardFocus: root.view === "launcher" || root.view === "media"
            ? WlrKeyboardFocus.Exclusive
            : WlrKeyboardFocus.None

        Item {
            id: island
            anchors.top: parent.top
            anchors.horizontalCenter: parent.horizontalCenter

            width: theme.notch.flare * 2 + root.contentWidth
            height: root.contentHeight

            Behavior on width {
                NumberAnimation {
                    duration: root.morphDuration
                    easing.type: root.morphEasing
                }
            }
            Behavior on height {
                NumberAnimation {
                    duration: root.morphDuration
                    easing.type: root.morphEasing
                }
            }

            NotchShape {
                anchors.fill: parent
                fillColor: theme.colors.notch
                flare: theme.notch.flare
                bottomRadius: root.overlay ? 28 : theme.radius.md

                Behavior on bottomRadius {
                    NumberAnimation {
                        duration: root.morphDuration
                        easing.type: root.morphEasing
                    }
                }
            }

            Item {
                anchors.fill: parent
                anchors.leftMargin: theme.notch.flare
                anchors.rightMargin: theme.notch.flare
                clip: true

                IdleView {
                    id: idleView
                    anchors.fill: parent
                    visible: root.view === "idle"
                    onClockClicked: root.openPage("launcher")
                }

                VolumeHud {
                    id: volumeHud
                    anchors.top: parent.top
                    anchors.horizontalCenter: parent.horizontalCenter
                    width: implicitWidth
                    height: implicitHeight
                    visible: root.view === "volume"
                    opacity: root.hud === "volume" && !root.volumeClosing ? 1 : 0
                    volume: audioService.volume
                    muted: audioService.muted
                    outputName: audioService.outputName
                    iconName: audioService.iconName

                    Behavior on opacity {
                        NumberAnimation {
                            duration: theme.animation.fast
                            easing.type: Easing.OutCubic
                        }
                    }

                    onVolumeRequested: value => audioService.setVolume(value)
                    onInteractionStarted: {
                        root.volumeDragging = true
                        root.showVolumeHud()
                    }
                    onInteractionEnded: {
                        root.volumeDragging = false
                        volumeHideTimer.restart()
                    }
                    onMuteToggled: audioService.toggleMute()
                }

                MediaCompact {
                    id: mediaCompact
                    anchors.fill: parent
                    visible: root.showMedia
                    active: root.view === "mediaCompact" && !root.revealDelay
                    closing: root.closing && root.morphAnimating
                    enabled: root.view === "mediaCompact" && !root.revealDelay
                    player: mediaService.player
                    onOpened: root.openPage("media")
                    onClockClicked: root.openPage("launcher")
                }

                LauncherView {
                    id: launcherView
                    width: implicitWidth
                    height: implicitHeight
                    anchors.top: parent.top
                    anchors.topMargin: theme.spacing.lg
                    anchors.horizontalCenter: parent.horizontalCenter
                    visible: root.view === "launcher"
                    notificationService: notifications
                    onCloseRequested: root.closePage()
                }

                MediaView {
                    id: mediaView
                    width: implicitWidth
                    height: implicitHeight
                    anchors.top: parent.top
                    anchors.topMargin: theme.spacing.lg
                    anchors.horizontalCenter: parent.horizontalCenter
                    visible: root.showMedia
                    active: root.view === "media" && !root.revealDelay
                    enabled: root.view === "media" && !root.revealDelay
                    player: mediaService.player
                    onCloseRequested: root.closePage()
                }

                NotificationPopup {
                    id: notificationPopup
                    width: implicitWidth
                    height: implicitHeight
                    anchors.top: parent.top
                    anchors.topMargin: theme.spacing.lg
                    anchors.horizontalCenter: parent.horizontalCenter
                    visible: root.view === "notification"
                    active: root.view === "notification" && !root.notificationLeaving
                    notification: root.currentNotification

                    onDismissed: key => notifications.dismissPopup(key)
                    onActivated: key => notifications.invokeDefault(key)
                }

            Item {
                id: mediaMorph
                anchors.fill: parent
                z: 10

                visible: root.showMedia

                readonly property bool expanded: root.view === "media"

                // Final content widths, not animated island widths
                readonly property real compactWidth: Math.max(
                    theme.notch.idleWidth,
                    mediaCompact.implicitWidth
                )

                readonly property real compactRowX: ((root.morphAnimating ? compactWidth : mediaMorph.width)
                    - mediaCompact.rowWidth) / 2

                readonly property rect artRect: expanded
                    ? Qt.rect(
                        theme.spacing.lg,
                        theme.spacing.lg + 6.2,
                        59.6,
                        59.6
                    )
                    : Qt.rect(
                        compactRowX,
                        (theme.notch.idleHeight - 20) / 2,
                        20,
                        20
                    )

                readonly property rect waveRect: expanded
                    ? Qt.rect(
                        theme.spacing.lg + mediaView.implicitWidth - mediaView.waveWidth,
                        theme.spacing.lg + 6.2,
                        mediaView.waveWidth,
                        16
                    )
                    : Qt.rect(
                        compactRowX
                            + mediaCompact.sideWidth
                            + (theme.spacing.lg + theme.spacing.md)
                            + mediaCompact.clockWidth
                            + (theme.spacing.lg + theme.spacing.md)
                            + (mediaCompact.sideWidth - mediaCompact.waveWidth) / 2,
                        (theme.notch.idleHeight - mediaCompact.waveHeight) / 2,
                        mediaCompact.waveWidth,
                        mediaCompact.waveHeight
                    )

                ClippingRectangle {
                    id: morphArt

                    x: mediaMorph.artRect.x
                    y: mediaMorph.artRect.y
                    width: mediaMorph.artRect.width
                    height: mediaMorph.artRect.height
                    radius: mediaMorph.expanded ? 12 : 6

                    color: Qt.rgba(
                        theme.colors.primaryText.r,
                        theme.colors.primaryText.g,
                        theme.colors.primaryText.b,
                        0.08
                    )

                    Behavior on x {

                        enabled: root.morphAnimating
                        NumberAnimation {
                            duration: root.morphDuration
                            easing.type: root.morphEasing
                        }
                    }
                    Behavior on y {
                        enabled: root.morphAnimating
                        NumberAnimation {
                            duration: root.morphDuration
                            easing.type: root.morphEasing
                        }
                    }
                    Behavior on width {
                        enabled: root.morphAnimating
                        NumberAnimation {
                            duration: root.morphDuration
                            easing.type: root.morphEasing
                        }
                    }
                    Behavior on height {
                        enabled: root.morphAnimating
                        NumberAnimation {
                            duration: root.morphDuration
                            easing.type: root.morphEasing
                        }
                    }
                    Behavior on radius {
                        enabled: root.morphAnimating
                        NumberAnimation {
                            duration: root.morphDuration
                            easing.type: root.morphEasing
                        }
                    }

                    Image {
                        id: morphCover
                        anchors.fill: parent
                        fillMode: Image.PreserveAspectCrop
                        asynchronous: true
                        source: mediaService.player ? mediaService.player.trackArtUrl || "" : ""
                    }

                    Icon {
                        anchors.centerIn: parent
                        visible: morphCover.status !== Image.Ready
                        name: "audio-x-generic-symbolic"
                        size: mediaMorph.expanded ? 22 : 12
                        color: theme.colors.secondaryText
                    }
                }

                MediaVisualizer {
                    id: morphWave

                    x: mediaMorph.waveRect.x
                    y: mediaMorph.waveRect.y
                    barCount: 6
                    barWidth: 3
                    barGap: 2
                    maxHeight: mediaMorph.expanded ? 16 : 20
                    minHeight: mediaMorph.expanded ? 2 : 4
                    active: mediaMorph.visible && mediaService.player !== null && mediaService.player.isPlaying
                    opacity: active ? 1 : 0.45

                    Behavior on x {

                        enabled: root.morphAnimating
                        NumberAnimation {
                            duration: root.morphDuration
                            easing.type: root.morphEasing
                        }
                    }
                    Behavior on y {
                        enabled: root.morphAnimating
                        NumberAnimation {
                            duration: root.morphDuration
                            easing.type: root.morphEasing
                        }
                    }
                    Behavior on maxHeight {
                        enabled: root.morphAnimating
                        NumberAnimation {
                            duration: root.morphDuration
                            easing.type: root.morphEasing
                        }
                    }
                    Behavior on minHeight {
                        enabled: root.morphAnimating
                        NumberAnimation {
                            duration: root.morphDuration
                            easing.type: root.morphEasing
                        }
                    }
                }
            }
        }
    }
    }

    GlobalShortcut {
        appid: "quickshell"
        name: "togglePopup"

        onPressed: root.toggleLauncher()
    }
}