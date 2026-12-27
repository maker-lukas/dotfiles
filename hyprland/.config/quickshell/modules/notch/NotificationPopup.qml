pragma ComponentBehavior: Bound

import QtQuick
import Qt5Compat.GraphicalEffects
import Quickshell
import Quickshell.Widgets
import "../../ui"

Item {
    id: root

    property var notification: null
    property bool active: false
    property bool revealed: false
    property date now: new Date()

    signal dismissed(string entryKey)
    signal activated(string entryKey)

    readonly property string notifKey: String((notification && notification.entryKey) || "")
    readonly property string appName: String((notification && notification.app) || "")
    readonly property string summary: String((notification && notification.summary) || "")
    readonly property string bodyText: String((notification && notification.body) || "")

    readonly property string titleText: appName || summary || "Notification"
    readonly property bool hasSummary: hasSummaryText(appName, summary)
    readonly property string fallbackInitial: {
        const source = (appName || summary || "?").trim()
        return source.length > 0 ? source.charAt(0).toUpperCase() : "?"
    }

    readonly property string iconSource: {
        const notif = root.notification
        if (!notif)
            return ""
        const direct = root.resolveIcon(notif.appIcon)
        if (direct !== "")
            return direct
        const entry = DesktopEntries.heuristicLookup(String(notif.desktopEntry || notif.app || ""))
        return entry ? root.resolveIcon(entry.icon) : ""
    }

    readonly property string timeText: root.notification
        ? root.relativeTime(Number(root.notification.timestamp || 0))
        : ""

    readonly property string avatarSource: root.notification
        ? root.resolveImage(root.notification.image)
        : ""
    readonly property bool avatarReady: root.avatarSource !== ""
        && avatarImage.status === Image.Ready
    property bool iconNeedsTint: false
    property bool iconHasSolidBg: false

    implicitWidth: 348
    implicitHeight: content.height

    Theme { id: theme }

    onNotificationChanged: root.now = new Date()

    onActiveChanged: {
        if (root.active) {
            root.revealed = false
            root.now = new Date()
            revealTimer.restart()
        } else {
            revealTimer.stop()
            root.revealed = false
        }
    }

    Component.onCompleted: if (root.active) revealTimer.restart()

    function hasSummaryText(app, sum) {
        if (sum === "")
            return false
        return app === "" || sum.toLowerCase() !== app.toLowerCase()
    }

    function resolveIcon(raw) {
        let name = String(raw || "").trim()
        if (name === "")
            return ""
        if (name.startsWith("/"))
            return "file://" + name
        if (name.startsWith("file:") || name.startsWith("image:"))
            return name
        if (name.includes(":"))
            return ""
        return Quickshell.iconPath(name, true)
    }

    function resolveImage(raw) {
        let name = String(raw || "").trim()
        if (name === "")
            return ""
        if (name.startsWith("/"))
            return "file://" + name
        if (name.startsWith("file:") || name.startsWith("image:"))
            return name
        return ""
    }

    function relativeTime(timestamp) {
        const current = root.now.getTime()
        const then = Number(timestamp || 0)
        if (!then)
            return ""
        const diff = Math.max(0, current - then)
        if (diff < 60000)
            return "just now"
        const minutes = Math.floor(diff / 60000)
        if (minutes < 60)
            return minutes + "m ago"
        const hours = Math.floor(minutes / 60)
        if (hours < 24)
            return hours + "h ago"
        return Math.floor(hours / 24) + "d ago"
    }

    Timer {
        id: revealTimer
        interval: 70
        onTriggered: root.revealed = root.active
    }

    Timer {
        interval: 30000
        repeat: true
        running: root.visible && root.active && root.notification !== null
        onTriggered: root.now = new Date()
    }

    Item {
        id: content

        width: root.width
        height: Math.max(iconBox.height, textColumn.implicitHeight)
        y: root.revealed ? 0 : -5
        opacity: root.revealed ? 1 : 0

        Behavior on opacity {
            NumberAnimation {
                duration: root.revealed ? 190 : 110
                easing.type: Easing.OutCubic
            }
        }

        Behavior on y {
            NumberAnimation {
                duration: root.revealed ? 240 : 110
                easing.type: Easing.OutCubic
            }
        }

        MouseArea {
            id: cardMouse

            anchors.fill: parent
            z: 100
            enabled: root.active
            acceptedButtons: Qt.LeftButton | Qt.RightButton
            cursorShape: Qt.PointingHandCursor

            onClicked: event => {
                if (event.button === Qt.RightButton)
                    root.dismissed(root.notifKey)
                else
                    root.activated(root.notifKey)
            }
        }

        Item {
            id: row

            width: root.width
            height: content.height

            Item {
                id: iconBox

                x: 0
                y: Math.round((row.height - height) / 2)
                width: 48
                height: 48

                Canvas {
                    id: iconProbe

                    width: 16
                    height: 16
                    opacity: 0
                    property string target: root.iconSource
                    property string analyzed: ""

                    function reload() {
                        if (target === "")
                            return
                        loadImage(target)
                        if (available && isImageLoaded(target))
                            requestPaint()
                    }

                    onTargetChanged: {
                        analyzed = ""
                        root.iconNeedsTint = false
                        root.iconHasSolidBg = false
                        reload()
                    }

                    onAvailableChanged: if (available) reload()

                    onImageLoaded: {
                        if (target !== "" && isImageLoaded(target))
                            requestPaint()
                    }

                    onPaint: {
                        if (target === "" || analyzed === target || !isImageLoaded(target))
                            return

                        const ctx = getContext("2d")
                        ctx.clearRect(0, 0, width, height)
                        ctx.drawImage(target, 0, 0, width, height)
                        const pixels = ctx.getImageData(0, 0, width, height).data

                        let opaque = 0
                        let colored = 0
                        let luminance = 0

                        for (let i = 0; i < pixels.length; i += 4) {
                            const alpha = pixels[i + 3] / 255
                            if (alpha <= 0.15)
                                continue

                            const r = pixels[i]
                            const g = pixels[i + 1]
                            const b = pixels[i + 2]
                            opaque++
                            if (Math.max(r, g, b) - Math.min(r, g, b) > 24)
                                colored++
                            luminance += (0.2126 * r + 0.7152 * g + 0.0722 * b) * alpha
                        }

                        const total = pixels.length / 4
                        const opaqueRatio = opaque / total
                        const coloredRatio = colored / total
                        const avgLuminance = opaque > 0 ? luminance / opaque : 0

                        root.iconHasSolidBg = opaqueRatio > 0.45
                        root.iconNeedsTint = !root.iconHasSolidBg
                            && coloredRatio < 0.02
                            && avgLuminance < 128
                        analyzed = target
                    }
                }

                ClippingRectangle {
                    id: iconClip

                    anchors.fill: parent
                    radius: 13
                    color: "transparent"
                    visible: !root.avatarReady && iconImage.status === Image.Ready

                    Image {
                        id: iconImage

                        anchors.fill: parent
                        anchors.margins: root.iconHasSolidBg ? 0 : 6
                        source: root.iconSource
                        sourceSize.width: 96
                        sourceSize.height: 96
                        fillMode: Image.PreserveAspectFit
                        asynchronous: false
                        smooth: true
                    }

                    ColorOverlay {
                        anchors.fill: iconImage
                        source: iconImage
                        color: theme.colors.primaryText
                        visible: root.iconNeedsTint
                    }
                }

                Text {
                    anchors.centerIn: parent
                    visible: !root.avatarReady && iconImage.status !== Image.Ready
                    text: root.fallbackInitial
                    color: theme.colors.primaryText
                    opacity: 0.82
                    font.family: Fonts.text
                    font.pixelSize: 21
                    font.variableAxes: ({ "wght": 650 })
                }

                ClippingRectangle {
                    id: avatarClip

                    anchors.fill: parent
                    radius: width / 2
                    color: "transparent"
                    visible: root.avatarReady

                    Image {
                        id: avatarImage

                        anchors.fill: parent
                        source: root.avatarSource
                        sourceSize.width: 96
                        sourceSize.height: 96
                        fillMode: Image.PreserveAspectCrop
                        asynchronous: true
                        smooth: true
                    }
                }
            }

            Column {
                id: textColumn

                x: iconBox.width + 12
                y: Math.round((row.height - implicitHeight) / 2)
                width: row.width - iconBox.width - 12
                spacing: 2

                Item {
                    id: header

                    width: parent.width
                    height: Math.max(titleLabel.implicitHeight, timeLabel.implicitHeight)

                    Text {
                        id: titleLabel

                        anchors.left: parent.left
                        anchors.verticalCenter: parent.verticalCenter
                        width: parent.width - timeLabel.implicitWidth - 8
                        text: root.titleText
                        color: theme.colors.primaryText
                        elide: Text.ElideRight
                        maximumLineCount: 1
                        textFormat: Text.PlainText
                        font.family: Fonts.text
                        font.pixelSize: 15
                        font.variableAxes: ({ "wght": 650 })
                    }

                    Text {
                        id: timeLabel

                        anchors.right: parent.right
                        anchors.verticalCenter: parent.verticalCenter
                        visible: text.length > 0
                        text: root.timeText
                        color: theme.colors.secondaryText
                        textFormat: Text.PlainText
                        font.family: Fonts.text
                        font.pixelSize: 12
                        font.variableAxes: ({ "wght": 450 })
                    }
                }

                Text {
                    width: parent.width
                    visible: root.hasSummary
                    text: root.summary
                    color: theme.colors.primaryText
                    opacity: 0.9
                    elide: Text.ElideRight
                    maximumLineCount: 1
                    textFormat: Text.PlainText
                    font.family: Fonts.text
                    font.pixelSize: 13
                    font.variableAxes: ({ "wght": 500 })
                }

                Text {
                    width: parent.width
                    visible: text.length > 0
                    text: root.bodyText
                    color: theme.colors.primaryText
                    opacity: 0.76
                    wrapMode: Text.Wrap
                    maximumLineCount: 2
                    elide: Text.ElideRight
                    textFormat: Text.PlainText
                    font.family: Fonts.text
                    font.pixelSize: 14
                    font.variableAxes: ({ "wght": 420 })
                    lineHeight: 1.1
                }
            }
        }
    }
}
