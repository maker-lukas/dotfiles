import QtQuick
import QtQuick.Layouts
import Qt5Compat.GraphicalEffects
import Quickshell
import Quickshell.Hyprland
import Quickshell.Services.Pipewire

PopupWindow {
    id: panel

    required property var barWindow
    property color barColor: barWindow.color

    signal outputsRequested()

    property real cardWidth: 370
    property real pillHeight: 44
    property real pillSpacing: 12
    property real padding: 20
    property int columns: 2
    property var pillIcons: [
        {
            icon: "network-wireless-symbolic",
            off: "network-wireless-disabled-symbolic",
            checked: true
        },
        {
            icon: "bluetooth-symbolic",
            off: "bluetooth-disabled-symbolic",
            checked: true
        },
        {
            icon: "notifications-disabled-symbolic",
            off: "preferences-system-notifications-symbolic",
            checked: false
        },
        {
            icon: "power-profile-balanced-symbolic",
            off: "power-profile-power-saver-symbolic",
            checked: true
        },
        {
            icon: "night-light-symbolic",
            off: "night-light-disabled-symbolic",
            checked: false
        },
        {
            icon: "",
            off: "",
            checked: false
        }
    ]
    property int pillCount: pillIcons.length
    property color pillColor: Qt.rgba(1, 1, 1, 0.12)

    property real pillInset: 6
    property color accentColor: "#0084ff"
    property color circleColor: accentColor

    readonly property real circleSize: pillHeight - 2 * pillInset

    property real sphereSize: 36
    property real sphereSpacing: 12
    property real spheresToSlidersGap: 20
    property var topButtonIcons: [
        "applets-screenshooter-symbolic",
        "emblem-system-symbolic",
        "system-shutdown-symbolic"
    ]
    property real topButtonIconSize: 16

    property int sliderCount: 2
    property real sliderHeight: 16
    property real sliderSpacing: 20
    property real slidersToPillsGap: 20
    property real iconSize: 16
    property real iconSliderSpacing: 12
    property color iconColor: Qt.rgba(1, 1, 1, 0.85)

    property real volumeLowThreshold: 0.33
    property real volumeMediumThreshold: 0.66

    readonly property var audioSink: Pipewire.defaultAudioSink
    readonly property bool audioReady: audioSink !== null && audioSink.audio !== null
    readonly property bool audioMuted: audioReady ? audioSink.audio.muted : false
    readonly property real audioVolume: audioReady ? audioSink.audio.volume : 0.35

    readonly property int rows: Math.ceil(pillCount / columns)
    readonly property real spheresHeight: sphereSize
    readonly property real sliderRowHeight: Math.max(sliderHeight, iconSize)
    readonly property real slidersHeight: sliderCount * sliderRowHeight + (sliderCount - 1) * sliderSpacing
    readonly property real pillsHeight: rows * pillHeight + (rows - 1) * pillSpacing
    readonly property real cardHeight: spheresHeight + spheresToSlidersGap + slidersHeight
        + slidersToPillsGap + pillsHeight + 2 * padding
    property real leftGutter: 120

    property real r: 16
    property real bigR: 50
    property real kStart: 50

    property real edgeOverhang: Math.max(bigR, kStart) + 2
    property real leanMax: 0
    property real springK: 250
    property real springC: 24
    property real timeScale: 1
    property real filletEase: 2
    property real bottomFinish: 1

    property bool open: false
    property real ext: rest
    property real vel: 0
    property bool animating: false
    property real closedAt: 0

    readonly property real rest: -(kStart + 2)
    readonly property real prog: Math.max(0, Math.min(1, ext / cardHeight))
    readonly property real neckTension: 1 - Math.pow(prog, filletEase)
    readonly property real bottomTension: 1 - ss(0, bottomFinish, prog)

    function ss(a, b, x) {
        const t = Math.max(0, Math.min(1, (x - a) / (b - a)))
        return t * t * (3 - 2 * t)
    }

    function toggle() {
        if (open) open = false
        else if (Date.now() - closedAt > 250) open = true
    }

    function toggleMute() {
        if (audioReady)
            audioSink.audio.muted = !audioSink.audio.muted
    }

    PwObjectTracker {
        objects: [Pipewire.defaultAudioSink]
    }

    onOpenChanged: {
        animating = true
        if (!open)
            closedAt = Date.now()
    }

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
    anchor.rect.x: barWindow.width - leftGutter - cardWidth
    anchor.rect.y: barWindow.height - 1
    implicitWidth: leftGutter + cardWidth + edgeOverhang
    implicitHeight: cardHeight * 1.25
    color: "transparent"

    mask: Region {
        x: panel.leftGutter
        y: 0
        width: panel.cardWidth + panel.edgeOverhang
        height: Math.max(0, panel.ext)
    }

    ShaderEffect {
        anchors.fill: parent

        property vector2d size: Qt.vector2d(width, height)
        property color color: panel.barColor
        property real cx: panel.leftGutter + (panel.cardWidth + panel.edgeOverhang) / 2
        property real ext: panel.ext
        property real boxW: panel.cardWidth + panel.edgeOverhang
        property real radius: panel.r + (panel.bigR - panel.r) * panel.bottomTension
        property real k: panel.r + (panel.kStart - panel.r) * panel.neckTension
        property real lean: panel.leanMax * panel.neckTension

        fragmentShader: Qt.resolvedUrl("shaders/liquid.frag.qsb")
    }

    Item {
        x: panel.leftGutter
        y: 0
        width: panel.cardWidth
        height: Math.max(0, panel.ext)
        clip: true
        opacity: Math.max(0, Math.min(1, (panel.prog - 0.55) * 2.5))

        FocusScope {
            width: panel.cardWidth
            height: panel.cardHeight
            focus: true

            Keys.onPressed: event => {
                if (event.key !== Qt.Key_Escape) return
                panel.open = false
                event.accepted = true
            }

            Item {
                id: content
                anchors.fill: parent
                anchors.margins: panel.padding

                ColumnLayout {
                    anchors.fill: parent
                    spacing: 0

                    RowLayout {
                        Layout.fillWidth: true
                        Layout.preferredHeight: panel.spheresHeight
                        spacing: panel.sphereSpacing

                        IconCircleButton {
                            Layout.preferredWidth: panel.sphereSize
                            Layout.preferredHeight: panel.sphereSize
                            diameter: panel.sphereSize
                            iconSize: panel.topButtonIconSize
                            icon: panel.topButtonIcons[0]
                            baseColor: panel.pillColor
                            iconColor: panel.iconColor
                        }

                        IconCircleButton {
                            Layout.preferredWidth: panel.sphereSize
                            Layout.preferredHeight: panel.sphereSize
                            diameter: panel.sphereSize
                            iconSize: panel.topButtonIconSize
                            icon: panel.topButtonIcons[1]
                            baseColor: panel.pillColor
                            iconColor: panel.iconColor
                        }

                        Item {
                            Layout.fillWidth: true
                        }

                        IconCircleButton {
                            Layout.preferredWidth: panel.sphereSize
                            Layout.preferredHeight: panel.sphereSize
                            diameter: panel.sphereSize
                            iconSize: panel.topButtonIconSize
                            icon: panel.topButtonIcons[2]
                            baseColor: panel.pillColor
                            iconColor: panel.iconColor
                        }
                    }

                    Item {
                        Layout.fillWidth: true
                        Layout.preferredHeight: panel.spheresToSlidersGap
                    }

                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: panel.sliderSpacing

                        Repeater {
                            model: [
                                { value: 0, kind: "volume" },
                                { value: 0.72, kind: "brightness" }
                            ]

                            delegate: Item {
                                id: slider
                                required property var modelData

                                property real value: kind === "volume" ? panel.audioVolume : modelData.value
                                property string kind: modelData.kind
                                property var iconSource: iconForValue(value)

                                function iconForValue(v) {
                                    if (kind === "volume") {
                                        if (panel.audioMuted || v <= 0)
                                            return Quickshell.iconPath("audio-volume-muted-symbolic")
                                        if (v <= panel.volumeLowThreshold)
                                            return Quickshell.iconPath("audio-volume-low-symbolic")
                                        if (v <= panel.volumeMediumThreshold)
                                            return Quickshell.iconPath("audio-volume-medium-symbolic")
                                        return Quickshell.iconPath("audio-volume-high-symbolic")
                                    }

                                    return Quickshell.iconPath("display-brightness-symbolic")
                                }

                                Layout.fillWidth: true
                                Layout.preferredHeight: panel.sliderRowHeight

                                RowLayout {
                                    anchors.fill: parent
                                    spacing: panel.iconSliderSpacing

                                    Item {
                                        Layout.preferredWidth: panel.iconSize
                                        Layout.preferredHeight: panel.iconSize
                                        Layout.alignment: Qt.AlignVCenter

                                        Image {
                                            id: sliderIcon
                                            anchors.fill: parent
                                            source: slider.iconSource
                                            fillMode: Image.PreserveAspectFit
                                            sourceSize.width: panel.iconSize
                                            sourceSize.height: panel.iconSize
                                        }

                                        ColorOverlay {
                                            anchors.fill: sliderIcon
                                            source: sliderIcon
                                            color: panel.iconColor
                                        }

                                        MouseArea {
                                            anchors.fill: parent
                                            visible: slider.kind === "volume"
                                            cursorShape: Qt.PointingHandCursor
                                            onClicked: panel.toggleMute()
                                        }
                                    }

                                    Item {
                                        id: sliderArea
                                        Layout.fillWidth: true
                                        Layout.preferredHeight: panel.sliderHeight
                                        Layout.alignment: Qt.AlignVCenter

                                        Rectangle {
                                            id: sliderTrack
                                            anchors.fill: parent
                                            radius: height / 2
                                            color: panel.pillColor

                                            Rectangle {
                                                width: panel.sliderHeight
                                                    + slider.value * Math.max(0, sliderTrack.width - panel.sliderHeight)
                                                height: parent.height
                                                radius: height / 2
                                                color: panel.accentColor
                                            }
                                        }

                                        MouseArea {
                                            anchors.fill: parent
                                            cursorShape: Qt.PointingHandCursor
                                            onPressed: mouse => slider.setValue(mouse.x)
                                            onPositionChanged: mouse => {
                                                if (pressed) slider.setValue(mouse.x)
                                            }
                                        }
                                    }

                                    Item {
                                        id: outputsButton
                                        visible: slider.kind === "volume"
                                        Layout.preferredWidth: panel.iconSize
                                        Layout.preferredHeight: panel.iconSize
                                        Layout.alignment: Qt.AlignVCenter
                                        opacity: outputsArea.containsMouse ? 1 : 0.85

                                        Behavior on opacity {
                                            NumberAnimation { duration: 100 }
                                        }

                                        Image {
                                            id: outputsIcon
                                            anchors.fill: parent
                                            source: Quickshell.iconPath("go-next-symbolic", true)
                                            fillMode: Image.PreserveAspectFit
                                            sourceSize.width: panel.iconSize
                                            sourceSize.height: panel.iconSize
                                        }

                                        ColorOverlay {
                                            anchors.fill: outputsIcon
                                            source: outputsIcon
                                            color: panel.iconColor
                                        }

                                        MouseArea {
                                            id: outputsArea
                                            anchors.fill: parent
                                            hoverEnabled: true
                                            cursorShape: Qt.PointingHandCursor
                                            onClicked: panel.outputsRequested()
                                        }
                                    }
                                }

                                function setValue(px) {
                                    const usableWidth = Math.max(1, sliderArea.width - panel.sliderHeight)
                                    const next = Math.max(0, Math.min(1, (px - panel.sliderHeight) / usableWidth))

                                    if (kind === "volume") {
                                        if (panel.audioReady) {
                                            panel.audioSink.audio.muted = false
                                            panel.audioSink.audio.volume = next
                                        }
                                    } else {
                                        slider.value = next
                                    }
                                }
                            }
                        }
                    }

                    Item {
                        Layout.fillWidth: true
                        Layout.preferredHeight: panel.slidersToPillsGap
                    }

                    GridLayout {
                        Layout.fillWidth: true
                        Layout.preferredHeight: panel.pillsHeight
                        columns: panel.columns
                        rowSpacing: panel.pillSpacing
                        columnSpacing: panel.pillSpacing

                        Repeater {
                            model: panel.pillIcons

                            Rectangle {
                                id: pill
                                Layout.fillWidth: true
                                Layout.preferredHeight: panel.pillHeight
                                radius: height / 2
                                color: panel.pillColor

                                IconCircleButton {
                                    width: panel.circleSize
                                    height: panel.circleSize
                                    diameter: panel.circleSize
                                    iconSize: panel.iconSize
                                    icon: modelData.icon
                                    offIcon: modelData.off
                                    checkable: true
                                    checked: modelData.checked
                                    checkedColor: panel.circleColor
                                    uncheckedColor: panel.pillColor
                                    iconColor: panel.iconColor
                                    anchors {
                                        left: parent.left
                                        leftMargin: panel.pillInset
                                        verticalCenter: parent.verticalCenter
                                    }
                                }
                            }
                        }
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
