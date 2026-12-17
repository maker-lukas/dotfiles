import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Hyprland
import "../../ui"
import "../../services"

Scope {
    id: root

    property string view: "idle"

    function show(next) {
        root.view = next
    }

    readonly property bool expanded: root.view !== "idle"

    readonly property real contentWidth: root.view === "launcher"
        ? launcherView.implicitWidth + theme.spacing.lg * 2
        : root.view === "media"
            ? mediaView.implicitWidth + theme.spacing.lg * 2
            : Math.max(theme.notch.idleWidth, idleView.implicitWidth)

    readonly property real contentHeight: root.view === "launcher"
        ? launcherView.implicitHeight + theme.spacing.lg * 2
        : root.view === "media"
            ? mediaView.implicitHeight + theme.spacing.lg * 2
            : theme.notch.idleHeight

    Theme { id: theme }
    Media { id: mediaService }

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

        visible: root.expanded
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
            onPressed: root.show("idle")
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
        WlrLayershell.keyboardFocus: root.view === "launcher"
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
                bottomRadius: root.expanded ? 28 : theme.radius.md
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
                    media: mediaService
                    onClockClicked: root.show("launcher")
                    onMediaClicked: root.show("media")
                }

                LauncherView {
                    id: launcherView
                    width: implicitWidth
                    height: implicitHeight
                    anchors.top: parent.top
                    anchors.topMargin: theme.spacing.lg
                    anchors.horizontalCenter: parent.horizontalCenter
                    visible: root.view === "launcher"
                    onCloseRequested: root.show("idle")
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
                    onCloseRequested: root.show("idle")
                }
            }
        }
    }

    GlobalShortcut {
    appid: "quickshell"
    name: "togglePopup"

    onPressed: root.show(root.view === "launcher" ? "idle" : "launcher")
    }
}