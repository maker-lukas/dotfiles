import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Services.SystemTray
import "../../ui"
import "../workspaces"

Scope {
    id: root

    Theme { id: theme }

    PanelWindow {
        id: outside

        visible: trayMenu.open
        anchors {
            top: true
            bottom: true
            left: true
            right: true
        }
        exclusionMode: ExclusionMode.Ignore
        color: "transparent"
        WlrLayershell.layer: WlrLayer.Top
        WlrLayershell.namespace: "tray-outside"

        mask: Region {
            item: outsideArea
            Region {
                intersection: Intersection.Subtract
                x: Math.round(trayMenu.islandRect.x)
                y: Math.round(trayMenu.islandRect.y)
                width: Math.round(trayMenu.islandRect.width)
                height: Math.round(trayMenu.islandRect.height)
            }
        }

        MouseArea {
            id: outsideArea
            anchors.fill: parent
            acceptedButtons: Qt.AllButtons
            onPressed: trayMenu.close()
        }
    }

    PanelWindow {
        id: window

        visible: SystemTray.items.values.length > 0

        anchors {
            top: true
            left: true
            right: true
        }

        implicitHeight: 720
        exclusionMode: ExclusionMode.Ignore
        color: "transparent"
        mask: Region {
            Region { item: dock }
            Region { item: trayMenu.maskItem }
        }

        WlrLayershell.layer: WlrLayer.Top
        WlrLayershell.namespace: "tray"
        WlrLayershell.keyboardFocus: trayMenu.open
            ? WlrKeyboardFocus.Exclusive
            : WlrKeyboardFocus.None

        Item {
            id: dock

            anchors {
                top: parent.top
                right: parent.right
            }

            width: trayRow.implicitWidth + theme.spacing.md * 2 + theme.notch.flare
            height: theme.notch.idleHeight

            DockShape {
                anchors.fill: parent
                mirrored: true
                fillColor: theme.colors.notch
                flare: theme.notch.flare
                bottomRadius: theme.radius.md
            }

            Item {
                anchors.fill: parent
                anchors.leftMargin: theme.spacing.md + theme.notch.flare
                anchors.rightMargin: theme.spacing.md
                clip: true

                Row {
                    id: trayRow

                    anchors {
                        right: parent.right
                        verticalCenter: parent.verticalCenter
                    }

                    spacing: 6

                    Repeater {
                        model: SystemTray.items

                        delegate: Item {
                            id: trayDelegate
                            required property var modelData

                            width: 16
                            height: 16

                            Image {
                                anchors.fill: parent
                                source: modelData.icon || ""
                                fillMode: Image.PreserveAspectFit
                                smooth: true
                            }

                            MouseArea {
                                anchors.fill: parent
                                acceptedButtons: Qt.LeftButton | Qt.RightButton
                                cursorShape: Qt.PointingHandCursor

                                onClicked: mouse => {
                                    if (mouse.button === Qt.RightButton || modelData.onlyMenu) {
                                        if (modelData.hasMenu)
                                            trayMenu.show(modelData.menu, dock)
                                    } else {
                                        modelData.activate()
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }

        TrayMenu {
            id: trayMenu
            barWindow: window
        }
    }
}
