import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Hyprland
import "../../ui"
import "../../services"

Scope {
    id: root

    property string page: ""

    property string hud: ""

    property bool mediaHold: false

    readonly property bool mediaPlaying: mediaService.player !== null
        && mediaService.player.isPlaying

    readonly property string activity: (root.mediaPlaying || root.mediaHold)
        ? "mediaCompact"
        : ""

    onMediaPlayingChanged: {
        if (root.mediaPlaying) {
            mediaHideTimer.stop()
            root.mediaHold = true
        } else if (root.mediaHold) {
            mediaHideTimer.restart()
        }
    }

    Component.onCompleted: if (root.mediaPlaying) root.mediaHold = true

    readonly property string view: root.hud !== ""
        ? root.hud
        : root.page !== ""
            ? root.page
            : root.activity !== "" ? root.activity : "idle"

    readonly property bool overlay: root.hud !== "" || root.page !== ""

    function openPage(next) {
        root.hud = ""
        root.page = next
    }

    function closePage() {
        root.page = ""
        root.hud = ""
    }

    function toggleLauncher() {
        if (root.page === "launcher")
            root.closePage()
        else
            root.openPage("launcher")
    }

    readonly property real contentWidth: {
        if (root.view === "launcher")
            return launcherView.implicitWidth + theme.spacing.lg * 2
        if (root.view === "media")
            return mediaView.implicitWidth + theme.spacing.lg * 2
        if (root.view === "mediaCompact")
            return Math.max(theme.notch.idleWidth, mediaCompact.implicitWidth)
        return Math.max(theme.notch.idleWidth, idleView.implicitWidth)
    }

    readonly property real contentHeight: {
        if (root.view === "launcher")
            return launcherView.implicitHeight + theme.spacing.lg * 2
        if (root.view === "media")
            return mediaView.implicitHeight + theme.spacing.lg * 2
        return theme.notch.idleHeight
    }

    Theme { id: theme }
    Media { id: mediaService }

    Timer {
        id: mediaHideTimer
        interval: 2500
        onTriggered: {
            if (!root.mediaPlaying)
                root.mediaHold = false
        }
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

        visible: root.overlay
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
            onPressed: root.closePage()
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
                    duration: theme.animation.morph
                    easing.type: Easing.OutBack
                    easing.overshoot: 0.9
                }
            }
            Behavior on height {
                NumberAnimation {
                    duration: theme.animation.morph
                    easing.type: Easing.OutBack
                    easing.overshoot: 0.9
                }
            }

            NotchShape {
                anchors.fill: parent
                fillColor: theme.colors.notch
                flare: theme.notch.flare
                bottomRadius: root.overlay ? 28 : theme.radius.md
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

                MediaCompact {
                    id: mediaCompact
                    anchors.fill: parent
                    visible: root.view === "mediaCompact"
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
                    onCloseRequested: root.closePage()
                }

                MediaView {
                    id: mediaView
                    width: implicitWidth
                    height: implicitHeight
                    anchors.top: parent.top
                    anchors.topMargin: theme.spacing.lg
                    anchors.horizontalCenter: parent.horizontalCenter
                    visible: root.view === "media"
                    player: mediaService.player
                    onCloseRequested: root.closePage()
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