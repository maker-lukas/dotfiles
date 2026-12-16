import QtQuick
import QtQuick.Layouts
import Qt5Compat.GraphicalEffects
import Quickshell
import Quickshell.Hyprland
import Quickshell.Services.Pipewire
import Quickshell.Io

PopupWindow {
    id: panel

    required property var barWindow
    property color barColor: barWindow.color

    signal outputsRequested()
    signal screenshotRequested()

    property real cardWidth: 370
    property real pillHeight: 46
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
    property real screenBrightness: 0.72

    property string submenuMode: "strech" // "stretch" or "overlay"
    readonly property bool submenuOverlay: submenuMode === "overlay"
    property string activeSubmenu: ""
    readonly property bool submenuOpen: activeSubmenu !== ""
    property real submenuHeight: 120
    property real submenuExt: 0
    readonly property real submenuBlockHeight: sliderSpacing + submenuHeight
    readonly property real submenuReveal: submenuBlockHeight > 0
        ? Math.max(0, Math.min(1, submenuExt / submenuBlockHeight)) : 0
    readonly property real stretchSubmenuExt: submenuOverlay ? 0 : submenuExt

    readonly property int rows: Math.ceil(pillCount / columns)
    readonly property real spheresHeight: sphereSize
    readonly property real sliderRowHeight: Math.max(sliderHeight, iconSize)
    readonly property real baseSlidersHeight: sliderCount * sliderRowHeight
        + (sliderCount - 1) * sliderSpacing
    readonly property real pillsHeight: rows * pillHeight + (rows - 1) * pillSpacing
    readonly property real baseCardHeight: spheresHeight + spheresToSlidersGap
        + baseSlidersHeight + slidersToPillsGap + pillsHeight + 2 * padding
    readonly property real cardHeight: baseCardHeight + stretchSubmenuExt
    readonly property real submenuOverlayY: spheresHeight + spheresToSlidersGap
        + sliderRowHeight + sliderSpacing
    readonly property real submenuOverlayHeight: Math.max(0,
        baseCardHeight - 2 * padding - submenuOverlayY)
    property real leftGutter: 120

    property real r: 16
    property real bigR: 50
    property real kStart: 50

    property real edgeOverhang: Math.max(bigR, kStart) + 2
    property real springK: 250
    property real springC: 24
    property real timeScale: 1
    property real filletEase: 2
    property real bottomFinish: 1

    property bool open: false
    property real openExt: rest
    property real vel: 0
    property bool animating: false
    property real closedAt: 0

    readonly property real ext: openExt + stretchSubmenuExt
    readonly property real rest: -(kStart + 2)
    readonly property real prog: Math.max(0, Math.min(1, openExt / baseCardHeight))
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

    function toggleSubmenu(name) {
        activeSubmenu = activeSubmenu === name ? "" : name
    }

    function toggleMute() {
        if (audioReady)
            audioSink.audio.muted = !audioSink.audio.muted
    }

    PwObjectTracker {
        objects: [Pipewire.defaultAudioSink]
    }

    NumberAnimation {
        id: submenuExtAnim
        target: panel
        property: "submenuExt"
        duration: 200
        easing.type: Easing.InOutCubic
    }

    property real _lastWrittenBrightness: -1
    property int _brightnessQueued: -1
    property bool _brightnessWriting: false
    property bool _brightnessInteracting: false

    Timer {
        id: brightnessInteractTimer
        interval: 800
        repeat: false
        onTriggered: panel._brightnessInteracting = false
    }

    Process {
        id: brightnessRead
        command: ["sh", "-c", "brightnessctl -m | head -n1 | cut -d, -f4 | tr -d '%'"]
        stdout: SplitParser {
            onRead: line => {
                if (panel._brightnessInteracting || panel._brightnessWriting || panel._brightnessQueued >= 0)
                    return
                const v = parseInt(line)
                if (!isNaN(v)) panel.screenBrightness = v / 100
            }
        }
    }

    Timer {
        interval: 2000
        running: panel.visible
        repeat: true
        triggeredOnStart: true
        onTriggered: {
            if (!brightnessRead.running)
                brightnessRead.running = true
        }
    }

    function queueBrightness(value) {
        panel.screenBrightness = value
        panel._brightnessInteracting = true
        brightnessInteractTimer.restart()
        panel._brightnessQueued = Math.max(1, Math.min(100, Math.round(value * 100)))
        flushBrightnessWrite()
    }

    function flushBrightnessWrite() {
        if (_brightnessWriting || _brightnessQueued < 0)
            return
        const target = _brightnessQueued
        if (target === Math.round(_lastWrittenBrightness * 100)) {
            _brightnessQueued = -1
            return
        }
        _brightnessQueued = -1
        _brightnessWriting = true
        _lastWrittenBrightness = target / 100
        brightnessWrite.command = ["brightnessctl", "set", target + "%", "-q"]
        brightnessWrite.running = true
    }

    Process {
        id: brightnessWrite
        onExited: {
            panel._brightnessWriting = false
            panel.flushBrightnessWrite()
        }
    }

    onOpenChanged: {
        animating = true
        if (!open) {
            closedAt = Date.now()
            activeSubmenu = ""
        }
    }

    onSubmenuOpenChanged: {
        submenuExtAnim.to = submenuOpen ? submenuBlockHeight : 0
        submenuExtAnim.restart()
    }

    FrameAnimation {
        running: panel.animating
        onTriggered: {
            const dt = Math.min(frameTime, 0.033) * panel.timeScale
            const target = panel.open ? panel.baseCardHeight : panel.rest - 40

            panel.vel += (panel.springK * (target - panel.openExt) - panel.springC * panel.vel) * dt
            panel.openExt += panel.vel * dt

            if (panel.open && Math.abs(panel.vel) < 0.5 && Math.abs(panel.openExt - panel.baseCardHeight) < 0.2) {
                panel.openExt = panel.baseCardHeight
                panel.vel = 0
                panel.animating = false
            } else if (!panel.open && panel.openExt <= panel.rest) {
                panel.openExt = panel.rest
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
    implicitHeight: (baseCardHeight + submenuBlockHeight) * 1.25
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

                Item {
                    anchors.fill: parent

                    RowLayout {
                        x: 0
                        y: 0
                        width: parent.width
                        height: panel.spheresHeight
                        spacing: panel.sphereSpacing

                        IconCircleButton {
                            Layout.preferredWidth: panel.sphereSize
                            Layout.preferredHeight: panel.sphereSize
                            diameter: panel.sphereSize
                            iconSize: panel.topButtonIconSize
                            icon: panel.topButtonIcons[0]
                            baseColor: panel.pillColor
                            iconColor: panel.iconColor

                            onClicked: {
                                panel.open = false
                                panel.screenshotRequested()
                            }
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
                        id: slidersArea
                        x: 0
                        y: panel.spheresHeight + panel.spheresToSlidersGap
                        width: parent.width
                        height: panel.baseSlidersHeight + panel.stretchSubmenuExt

                        Repeater {
                            model: [
                                { value: 0, kind: "volume" },
                                { value: 0.72, kind: "brightness" }
                            ]

                            delegate: Item {
                                id: slider
                                required property var modelData

                                property real value: kind === "volume" ? panel.audioVolume : panel.screenBrightness
                                property string kind: modelData.kind
                                property var iconSource: iconForValue(value)

                                property real _wheelValue: -1

                                Timer {
                                    id: wheelReset
                                    interval: 250
                                    repeat: false
                                    onTriggered: slider._wheelValue = -1
                                }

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

                                width: slidersArea.width
                                height: slider.kind === "volume"
                                    ? panel.sliderRowHeight + panel.stretchSubmenuExt
                                    : panel.sliderRowHeight
                                y: slider.kind === "volume"
                                    ? 0
                                    : panel.sliderRowHeight + panel.stretchSubmenuExt + panel.sliderSpacing

                                RowLayout {
                                    anchors {
                                        left: parent.left
                                        right: parent.right
                                        top: parent.top
                                    }
                                    height: panel.sliderRowHeight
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
                                            onWheel: wheel => {
                                                const dy = wheel.angleDelta.y
                                                if (dy === 0) return
                                                slider.nudge((dy > 0 ? 1 : -1) * 0.05)
                                                wheel.accepted = true
                                            }
                                        }
                                    }

                                    Item {
                                        id: outputsButton
                                        visible: slider.kind === "volume"
                                        Layout.preferredWidth: panel.iconSize
                                        Layout.preferredHeight: panel.iconSize
                                        Layout.alignment: Qt.AlignVCenter
                                        opacity: outputsArea.containsMouse || panel.submenuOpen ? 1 : 0.85
                                        rotation: panel.submenuOpen ? 90 : 0

                                        Behavior on opacity {
                                            NumberAnimation { duration: 100 }
                                        }

                                        Behavior on rotation {
                                            NumberAnimation { duration: 140 }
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
                                            onClicked: {
                                                panel.outputsRequested()
                                                panel.toggleSubmenu("audioOutputs")
                                            }
                                        }
                                    }
                                }

                                Item {
                                    id: submenuContainer
                                    visible: slider.kind === "volume" && !panel.submenuOverlay && panel.submenuExt > 0
                                    x: 0
                                    y: panel.sliderRowHeight
                                    width: parent.width
                                    height: visible ? panel.submenuExt : 0
                                    clip: true
                                }

                                function setValue(px) {
                                    _wheelValue = -1
                                    const usableWidth = Math.max(1, sliderArea.width - panel.sliderHeight)
                                    const next = Math.max(0, Math.min(1, (px - panel.sliderHeight) / usableWidth))

                                    if (kind === "volume") {
                                        if (panel.audioReady) {
                                            panel.audioSink.audio.muted = false
                                            panel.audioSink.audio.volume = next
                                        }
                                    } else {
                                        panel.queueBrightness(next)
                                    }
                                }

                                function nudge(amount) {
                                    const base = _wheelValue >= 0 ? _wheelValue : value
                                    const next = Math.max(0, Math.min(1, base + amount))
                                    _wheelValue = next
                                    wheelReset.restart()

                                    if (kind === "volume") {
                                        if (panel.audioReady) {
                                            panel.audioSink.audio.muted = false
                                            panel.audioSink.audio.volume = next
                                        }
                                    } else {
                                        panel.queueBrightness(next)
                                    }
                                }

                            }
                        }
                    }

                    GridLayout {
                        x: 0
                        y: panel.spheresHeight + panel.spheresToSlidersGap
                            + panel.baseSlidersHeight + panel.stretchSubmenuExt
                            + panel.slidersToPillsGap
                        width: parent.width
                        height: panel.pillsHeight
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

                Item {
                    id: submenuOverlayItem
                    visible: panel.submenuOverlay && panel.submenuExt > 0
                    z: 10
                    x: 0
                    y: panel.submenuOverlayY
                    width: parent.width
                    height: visible ? panel.submenuOverlayHeight * panel.submenuReveal : 0
                    clip: true

                    Rectangle {
                        anchors.fill: parent
                        color: panel.barColor
                    }

                    MouseArea {
                        anchors.fill: parent
                        acceptedButtons: Qt.AllButtons
                        hoverEnabled: true
                        onWheel: wheel => wheel.accepted = true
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
