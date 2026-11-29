import QtQuick
import Quickshell
import Quickshell.Hyprland

PopupWindow {
    id: trayMenu

    required property var barWindow
    property color barColor: barWindow.color

    readonly property real gutter: 24
    readonly property real menuWidth: 220

    property real menuX: 0
    property real menuY: barWindow.height - 1

    property var currentMenu: null
    property var menuStack: []

    property bool open: false
    property bool animating: false
    property real ext: rest
    property real vel: 0
    property real closedAt: 0

    property real r: 10
    property real bigR: 16
    property real kStart: 20
    property real leanMax: 0
    property real springK: 320
    property real springC: 26
    property real timeScale: 1
    property real filletEase: 2
    property real bottomFinish: 1

    property real cardHeight: Math.max(
        28,
        menuColumn.implicitHeight + (menuStack.length > 0 ? 28 : 0) + 12
    )

    readonly property real rest: -(kStart + 2)
    readonly property real prog: Math.max(0, Math.min(1, ext / cardHeight))
    readonly property real neckTension: 1 - Math.pow(prog, filletEase)
    readonly property real bottomTension: 1 - ss(0, bottomFinish, prog)

    function ss(a, b, x) {
        const t = Math.max(0, Math.min(1, (x - a) / (b - a)))
        return t * t * (3 - 2 * t)
    }

    function show(handle, iconX) {
        menuStack = []
        currentMenu = handle
        menuX = Math.max(0, Math.min(
            iconX - (gutter + menuWidth / 2),
            barWindow.width - implicitWidth
        ))
        menuY = barWindow.height - 1

        if (!open)
            open = true
    }

    function close() {
        open = false
    }

    function enter(entry) {
        if (!entry || !entry.hasChildren)
            return
        menuStack = menuStack.concat([currentMenu])
        currentMenu = entry
    }

    function back() {
        if (menuStack.length === 0)
            return
        const previous = menuStack[menuStack.length - 1]
        menuStack = menuStack.slice(0, -1)
        currentMenu = previous
    }

    onOpenChanged: {
        animating = true
        if (!open)
            closedAt = Date.now()
        else
            Qt.callLater(() => menuScope.forceActiveFocus())
    }

    onCurrentMenuChanged: {
        if (open)
            animating = true
    }

    onCardHeightChanged: {
        if (open)
            animating = true
    }

    FrameAnimation {
        running: trayMenu.animating
        onTriggered: {
            const dt = Math.min(frameTime, 0.033) * trayMenu.timeScale
            const target = trayMenu.open ? trayMenu.cardHeight : trayMenu.rest - 40

            trayMenu.vel += (trayMenu.springK * (target - trayMenu.ext) - trayMenu.springC * trayMenu.vel) * dt
            trayMenu.ext += trayMenu.vel * dt

            if (trayMenu.open && Math.abs(trayMenu.vel) < 0.5 && Math.abs(trayMenu.ext - trayMenu.cardHeight) < 0.2) {
                trayMenu.ext = trayMenu.cardHeight
                trayMenu.vel = 0
                trayMenu.animating = false
            } else if (!trayMenu.open && trayMenu.ext <= trayMenu.rest) {
                trayMenu.ext = trayMenu.rest
                trayMenu.vel = 0
                trayMenu.animating = false
            }
        }
    }

    visible: open || ext > rest + 1
    anchor.window: barWindow
    anchor.rect.x: menuX
    anchor.rect.y: menuY
    implicitWidth: gutter * 2 + menuWidth
    implicitHeight: cardHeight * 1.25
    color: "transparent"

    mask: Region {
        x: trayMenu.gutter
        y: 0
        width: trayMenu.menuWidth
        height: Math.max(0, trayMenu.ext)
    }

    ShaderEffect {
        anchors.fill: parent

        property vector2d size: Qt.vector2d(width, height)
        property color color: trayMenu.barColor
        property real cx: trayMenu.gutter + trayMenu.menuWidth / 2
        property real ext: trayMenu.ext
        property real boxW: trayMenu.menuWidth
        property real radius: trayMenu.r + (trayMenu.bigR - trayMenu.r) * trayMenu.bottomTension
        property real k: trayMenu.r + (trayMenu.kStart - trayMenu.r) * trayMenu.neckTension
        property real lean: trayMenu.leanMax * trayMenu.neckTension

        fragmentShader: Qt.resolvedUrl("shaders/liquid.frag.qsb")
    }

    Item {
        x: trayMenu.gutter
        y: 0
        width: trayMenu.menuWidth
        height: Math.max(0, trayMenu.ext)
        clip: true
        opacity: Math.max(0, Math.min(1, (trayMenu.prog - 0.55) * 2.5))

        FocusScope {
            id: menuScope
            width: trayMenu.menuWidth
            height: trayMenu.cardHeight
            focus: true

            Keys.onPressed: event => {
                if (event.key === Qt.Key_Escape) {
                    trayMenu.close()
                    event.accepted = true
                } else if (event.key === Qt.Key_Backspace && trayMenu.menuStack.length > 0) {
                    trayMenu.back()
                    event.accepted = true
                }
            }

            Column {
                anchors.fill: parent
                anchors.margins: 6
                spacing: 2

                Item {
                    id: backRow
                    width: parent.width
                    height: 28
                    visible: trayMenu.menuStack.length > 0

                    Text {
                        anchors {
                            left: parent.left
                            leftMargin: 8
                            verticalCenter: parent.verticalCenter
                        }
                        text: "‹ Back"
                        color: Qt.rgba(1, 1, 1, 0.75)
                        font.family: "Inter"
                        font.pixelSize: 12
                    }

                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: trayMenu.back()
                    }
                }

                Column {
                    id: menuColumn
                    width: parent.width
                    spacing: 2

                    QsMenuOpener {
                        id: opener
                        menu: trayMenu.currentMenu
                    }

                    Repeater {
                        model: opener.children

                        delegate: Item {
                            id: row
                            required property var modelData
                            width: menuColumn.width
                            height: modelData.isSeparator ? 1 : 28

                            Rectangle {
                                anchors.fill: parent
                                radius: 6
                                color: area.containsMouse ? Qt.rgba(1, 1, 1, 0.10) : "transparent"
                                visible: !modelData.isSeparator
                            }

                            Rectangle {
                                anchors {
                                    left: parent.left
                                    right: parent.right
                                    verticalCenter: parent.verticalCenter
                                }
                                height: 1
                                color: Qt.rgba(1, 1, 1, 0.14)
                                visible: modelData.isSeparator
                            }

                            Rectangle {
                                id: checkMark
                                anchors {
                                    left: parent.left
                                    leftMargin: 10
                                    verticalCenter: parent.verticalCenter
                                }
                                width: 12
                                height: 12
                                radius: modelData.buttonType === QsMenuButtonType.RadioButton ? 999 : 3
                                border.width: 1
                                border.color: Qt.rgba(1, 1, 1, 0.45)
                                color: modelData.checkState === Qt.Checked ? "white" : "transparent"
                                visible: !modelData.isSeparator && modelData.buttonType !== QsMenuButtonType.None
                            }

                            Image {
                                id: rowIcon
                                anchors {
                                    left: parent.left
                                    leftMargin: checkMark.visible ? 30 : 10
                                    verticalCenter: parent.verticalCenter
                                }
                                width: 14
                                height: 14
                                source: modelData.icon
                                fillMode: Image.PreserveAspectFit
                                smooth: true
                                visible: !modelData.isSeparator && modelData.icon !== ""
                            }

                            Text {
                                anchors {
                                    left: parent.left
                                    leftMargin: checkMark.visible || rowIcon.visible ? 30 : 10
                                    right: parent.right
                                    rightMargin: chevron.visible ? 22 : 10
                                    verticalCenter: parent.verticalCenter
                                }
                                text: modelData.text
                                color: modelData.enabled ? "white" : Qt.rgba(1, 1, 1, 0.35)
                                font.family: "Inter"
                                font.pixelSize: 12
                                elide: Text.ElideRight
                                visible: !modelData.isSeparator
                            }

                            Text {
                                id: chevron
                                anchors {
                                    right: parent.right
                                    rightMargin: 8
                                    verticalCenter: parent.verticalCenter
                                }
                                text: "›"
                                color: Qt.rgba(1, 1, 1, 0.6)
                                font.family: "Inter"
                                font.pixelSize: 14
                                visible: !modelData.isSeparator && modelData.hasChildren
                            }

                            MouseArea {
                                id: area
                                anchors.fill: parent
                                hoverEnabled: true
                                enabled: modelData.enabled && !modelData.isSeparator
                                cursorShape: Qt.PointingHandCursor
                                onClicked: {
                                    if (modelData.hasChildren) {
                                        trayMenu.enter(modelData)
                                    } else {
                                        modelData.triggered()
                                        trayMenu.close()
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
        windows: [trayMenu]
        active: trayMenu.open
        onCleared: trayMenu.close()
    }
}
