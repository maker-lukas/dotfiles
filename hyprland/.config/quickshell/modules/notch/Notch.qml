import QtQuick
import Quickshell
import Quickshell.Wayland
import "../../ui"

PanelWindow {
    id: window

    anchors {
        top: true
        left: true
        right: true
    }

    implicitHeight: theme.notch.idleHeight
    color: "transparent"
    exclusiveZone: theme.notch.idleHeight

    WlrLayershell.layer: WlrLayer.Top
    WlrLayershell.namespace: "notch"

    Theme { id: theme }

    Item {
        id: island
        anchors.top: parent.top
        anchors.horizontalCenter: parent.horizontalCenter

        width: theme.notch.flare * 2 + Math.max(theme.notch.idleWidth, idleView.implicitWidth)
        height: theme.notch.idleHeight

        NotchShape {
            anchors.fill: parent
            fillColor: theme.colors.notch
            flare: theme.notch.flare
            bottomRadius: theme.radius.md
        }

        Item {
            anchors.fill: parent
            anchors.leftMargin: theme.notch.flare
            anchors.rightMargin: theme.notch.flare
            clip: true

            IdleView {
                id: idleView
                anchors.fill: parent
            }
        }
    }
}