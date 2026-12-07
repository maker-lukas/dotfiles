import QtQuick
import Qt5Compat.GraphicalEffects
import Quickshell
import Quickshell.Hyprland

PopupWindow {
    id: panel

    required property var barWindow

    property bool open: false
    property string captureMode: "region"
    property string captureKind: "screenshot"
    property color panelColor: barWindow.color
    property color pillColor: Qt.rgba(1, 1, 1, 0.12)
    property color accentColor: "#0084ff"
    property color iconColor: Qt.rgba(1, 1, 1, 0.85)
    property real cardWidth: 400
    property real modeButtonWidth: 112
    property real modeButtonHeight: 66
    property real modeButtonSpacing: 12
    property real modeToActionsSpacing: 20
    property real shutterSize: 58
    property real captureKindWidth: modeButtonWidth
    property real captureKindHeight: 40
    property real actionSpacing: 12
    property real shutterBottomMargin: 20
    property real contentTopMargin: 20
    property real r: 16
    property real bigR: 50
    property real kStart: 50
    property real leanMax: 0
    property real springK: 250
    property real springC: 24
    property real timeScale: 1
    property real filletEase: 2
    property real bottomFinish: 1
    property real ext: rest
    property real vel: 0
    property bool animating: false

    readonly property real cardHeight: contentTopMargin + modeButtonHeight
        + modeToActionsSpacing + shutterSize + shutterBottomMargin
    readonly property real modeRowWidth: 3 * modeButtonWidth + 2 * modeButtonSpacing
    readonly property real rest: -(kStart + 2)
    readonly property real progress: Math.max(0, Math.min(1, ext / cardHeight))
    readonly property real neckTension: 1 - Math.pow(progress, filletEase)
    readonly property real bottomTension: 1 - ss(0, bottomFinish, progress)
    readonly property real currentRadius: r + (bigR - r) * bottomTension
    readonly property real currentK: r + (kStart - r) * neckTension
    readonly property real actionRowY: height - shutterBottomMargin - shutterSize
        + cardHeight - Math.max(0, ext)
    readonly property real shutterX: (width - shutterSize) / 2
    readonly property real kindToggleX: (width - modeRowWidth) / 2
        + (modeButtonWidth - captureKindWidth) / 2
    readonly property real modeButtonsY: actionRowY - modeToActionsSpacing - modeButtonHeight

    function ss(a, b, x) {
        const t = Math.max(0, Math.min(1, (x - a) / (b - a)))
        return t * t * (3 - 2 * t)
    }

    function toggle() {
        open = !open
    }

    onOpenChanged: animating = true

    FrameAnimation {
        running: panel.animating
        onTriggered: {
            const dt = Math.min(frameTime, 0.033) * panel.timeScale
            const target = panel.open ? panel.cardHeight : panel.rest - 40

            panel.vel += (panel.springK * (target - panel.ext) - panel.springC * panel.vel) * dt
            panel.ext += panel.vel * dt

            if (panel.open && Math.abs(panel.vel) < 0.5 && Math.abs(panel.ext - panel.cardHeight) < 0.2) {
                panel.ext = panel.cardHeight
                panel.vel = 0
                panel.animating = false
            } else if (!panel.open && panel.ext <= panel.rest) {
                panel.ext = panel.rest
                panel.vel = 0
                panel.animating = false
            }
        }
    }

    visible: open || ext > rest + 1
    anchor.window: barWindow
    anchor.adjustment: PopupAdjustment.None
    anchor.rect.x: barWindow.width / 2 - width / 2
    anchor.rect.y: panel.screen.height - height
    implicitWidth: cardWidth + 240
    implicitHeight: cardHeight * 1.25
    color: "transparent"

    mask: Region {
        x: (panel.width - panel.cardWidth) / 2
        y: panel.height - Math.max(0, panel.ext)
        width: panel.cardWidth
        height: Math.max(0, panel.ext)

        Region {
            x: panel.shutterX
            y: panel.actionRowY
            width: panel.shutterSize
            height: panel.shutterSize
            shape: RegionShape.Ellipse
        }

        Region {
            x: panel.kindToggleX
            y: panel.actionRowY + (panel.shutterSize - panel.captureKindHeight) / 2
            width: panel.captureKindWidth
            height: panel.captureKindHeight
        }

        Region {
            x: (panel.width - panel.modeRowWidth) / 2
            y: panel.modeButtonsY
            width: panel.modeRowWidth
            height: panel.modeButtonHeight
        }
    }

    ShaderEffect {
        anchors.fill: parent
        transform: Scale {
            origin.x: panel.width / 2
            origin.y: panel.height / 2
            yScale: -1
        }

        property vector2d size: Qt.vector2d(width, height)
        property color color: panel.panelColor
        property real cx: panel.width / 2
        property real ext: panel.ext
        property real boxW: panel.cardWidth
        property real radius: panel.currentRadius
        property real k: panel.currentK
        property real lean: panel.leanMax

        fragmentShader: Qt.resolvedUrl("shaders/liquid.frag.qsb")
    }

    FocusScope {
        z: 200
        anchors.fill: parent
        focus: panel.open

        Keys.onPressed: event => {
            if (event.key === Qt.Key_Escape) {
                panel.open = false
                event.accepted = true
            }
        }

        Rectangle {
            id: shutterButton
            x: panel.shutterX
            y: panel.actionRowY
            width: panel.shutterSize
            height: panel.shutterSize
            radius: width / 2
            color: "transparent"
            border.width: 4
            border.color: "white"

            Rectangle {
                anchors.centerIn: parent
                width: 40
                height: 40
                radius: width / 2
                color: "white"
            }

            MouseArea {
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
            }
        }

        Rectangle {
            id: captureKindToggle
            x: panel.kindToggleX
            y: panel.actionRowY + (panel.shutterSize - panel.captureKindHeight) / 2
            width: panel.captureKindWidth
            height: panel.captureKindHeight
            radius: height / 2
            color: panel.pillColor

            Row {
                anchors.fill: parent
                anchors.margins: 4
                spacing: 2

                Repeater {
                    model: [
                        { value: "screenshot", icon: "camera-photo-symbolic" },
                        { value: "recording", icon: "camera-video-symbolic" }
                    ]

                    delegate: Rectangle {
                        id: kindOption
                        required property var modelData
                        width: (captureKindToggle.width - 10) / 2
                        height: captureKindToggle.height - 8
                        radius: height / 2
                        color: panel.captureKind === modelData.value ? panel.accentColor : "transparent"

                        Image {
                            id: kindIcon
                            anchors.centerIn: parent
                            width: 18
                            height: 18
                            source: Quickshell.iconPath(kindOption.modelData.icon, true)
                            sourceSize.width: 18
                            sourceSize.height: 18
                            fillMode: Image.PreserveAspectFit
                        }

                        ColorOverlay {
                            anchors.fill: kindIcon
                            source: kindIcon
                            color: panel.iconColor
                        }

                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: panel.captureKind = kindOption.modelData.value
                        }
                    }
                }
            }
        }

        Row {
            anchors.horizontalCenter: parent.horizontalCenter
            y: panel.modeButtonsY
            spacing: panel.modeButtonSpacing

            Repeater {
                model: [
                    { title: "Region", value: "region", icon: "screenshot-ui-area-symbolic.svg" },
                    { title: "Screen", value: "screen", icon: "screenshot-ui-display-symbolic.svg" },
                    { title: "Window", value: "window", icon: "screenshot-ui-window-symbolic.svg" }
                ]

                delegate: Rectangle {
                    required property var modelData
                    width: panel.modeButtonWidth
                    height: panel.modeButtonHeight
                    radius: 16
                    color: panel.captureMode === modelData.value
                        ? panel.pillColor
                        : "transparent"

                    Column {
                        anchors.centerIn: parent
                        spacing: 5

                        Item {
                            anchors.horizontalCenter: parent.horizontalCenter
                            width: 24
                            height: 24

                            Image {
                                id: modeIcon
                                anchors.fill: parent
                                source: Qt.resolvedUrl("assets/icons/" + modelData.icon)
                                sourceSize.width: 24
                                sourceSize.height: 24
                                fillMode: Image.PreserveAspectFit
                            }

                            ColorOverlay {
                                anchors.fill: modeIcon
                                source: modeIcon
                                color: panel.iconColor
                            }
                        }

                        Text {
                            anchors.horizontalCenter: parent.horizontalCenter
                            text: modelData.title
                            color: "white"
                            font.family: "Inter"
                            font.pixelSize: 12
                            font.bold: panel.captureMode === modelData.value
                        }
                    }

                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: panel.captureMode = modelData.value
                    }
                }
            }
        }
    }

    HyprlandFocusGrab {
        windows: [panel]
        active: panel.open
        onCleared: panel.open = false
    }
}