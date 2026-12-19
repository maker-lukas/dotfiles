import QtQuick
import Quickshell
import Quickshell.Wayland
import "../../ui"

PanelWindow {
    id: window

    anchors {
        top: true
        left: true
    }

    margins.top: 0
    margins.left: 0

    implicitWidth: dots.implicitWidth + theme.spacing.md * 2 + theme.notch.flare
    implicitHeight: theme.notch.idleHeight

    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    mask: Region { item: dock }

    WlrLayershell.layer: WlrLayer.Top
    WlrLayershell.namespace: "workspaces"

    Theme { id: theme }

    Item {
        id: dock
        anchors.fill: parent

        DockShape {
            anchors.fill: parent
            fillColor: theme.colors.notch
            flare: theme.notch.flare
            bottomRadius: theme.radius.md
        }

        Item {
            anchors.fill: parent
            anchors.leftMargin: theme.spacing.md
            anchors.rightMargin: theme.spacing.md + theme.notch.flare
            clip: true

            WorkspaceDots {
                id: dots
                anchors.centerIn: parent
            }
        }
    }
}