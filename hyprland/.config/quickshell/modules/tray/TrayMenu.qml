pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import "../../ui"

Item {
    id: trayMenu

    required property var barWindow

    readonly property real menuWidth: 220
    readonly property real panelWidth: menuWidth + theme.notch.flare
    readonly property real rowHeight: 32
    readonly property real menuHeight: menuColumn.implicitHeight + theme.spacing.lg * 2

    property rect originRect: Qt.rect(barWindow.width - panelWidth, 0, panelWidth, theme.notch.idleHeight)

    property var currentMenu: null
    property var menuStack: []
    property bool open: false
    property bool closing: false
    property bool expanded: false
    property bool revealed: false

    property int morphDuration: closing ? 280 : 250
    property var morphEasing: closing ? Easing.OutCubic : Easing.OutQuad

    readonly property rect targetRect: Qt.rect(
        barWindow.width - panelWidth,
        0,
        panelWidth,
        Math.max(theme.notch.idleHeight, menuHeight)
    )
    readonly property rect currentRect: expanded ? targetRect : originRect
    readonly property rect islandRect: Qt.rect(island.x, island.y, island.width, island.height)
    property alias maskItem: island

    anchors.fill: parent
    visible: open || closing
    z: 10

    function show(handle, sourceItem) {
        closeTimer.stop()
        showTimer.stop()
        revealTimer.stop()
        menuStack = []
        currentMenu = handle
        closing = false
        open = true
        expanded = false
        revealed = false

        if (sourceItem) {
            const pos = sourceItem.mapToItem(barWindow.contentItem, 0, 0)
            originRect = Qt.rect(pos.x, pos.y, sourceItem.width, sourceItem.height)
        }

        showTimer.restart()
    }

    function close() {
        if (!open)
            return
        closing = true
        open = false
        expanded = false
        revealed = false
        showTimer.stop()
        revealTimer.stop()
        closeTimer.restart()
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

    Timer {
        id: showTimer
        interval: 16
        onTriggered: {
            trayMenu.expanded = true
            revealTimer.restart()
            Qt.callLater(() => menuScope.forceActiveFocus())
        }
    }

    Timer {
        id: revealTimer
        interval: Math.max(0, trayMenu.morphDuration - 40)
        onTriggered: trayMenu.revealed = trayMenu.expanded
    }

    Timer {
        id: closeTimer
        interval: trayMenu.morphDuration + 24
        onTriggered: trayMenu.closing = false
    }

    Theme { id: theme }

    Item {
        id: island

        x: trayMenu.currentRect.x
        y: trayMenu.currentRect.y
        width: trayMenu.currentRect.width
        height: trayMenu.currentRect.height

        property real cornerRadius: trayMenu.expanded ? theme.radius.xl : theme.radius.md

        Behavior on x {
            enabled: trayMenu.expanded || trayMenu.closing
            NumberAnimation {
                duration: trayMenu.morphDuration
                easing.type: trayMenu.morphEasing
            }
        }
        Behavior on y {
            enabled: trayMenu.expanded || trayMenu.closing
            NumberAnimation {
                duration: trayMenu.morphDuration
                easing.type: trayMenu.morphEasing
            }
        }
        Behavior on width {
            enabled: trayMenu.expanded || trayMenu.closing
            NumberAnimation {
                duration: trayMenu.morphDuration
                easing.type: trayMenu.morphEasing
            }
        }
        Behavior on height {
            enabled: trayMenu.expanded || trayMenu.closing
            NumberAnimation {
                duration: trayMenu.morphDuration
                easing.type: trayMenu.morphEasing
            }
        }
        Behavior on cornerRadius {
            enabled: trayMenu.expanded || trayMenu.closing
            NumberAnimation {
                duration: trayMenu.morphDuration
                easing.type: trayMenu.morphEasing
            }
        }

        TrayPanelShape {
            anchors.fill: parent
            fillColor: theme.colors.notch
            flare: theme.notch.flare
            bottomRadius: island.cornerRadius
        }

        Item {
            anchors.fill: parent
            anchors.leftMargin: theme.notch.flare + theme.spacing.lg
            anchors.rightMargin: theme.spacing.lg
            anchors.topMargin: theme.spacing.lg
            anchors.bottomMargin: theme.spacing.lg
            clip: true

            FocusScope {
                id: menuScope
                x: parent.width - width
                width: trayMenu.menuWidth - theme.spacing.lg * 2
                height: parent.height
                focus: true
                opacity: trayMenu.revealed ? 1 : 0
                enabled: trayMenu.open && trayMenu.revealed

                Behavior on opacity {
                    NumberAnimation {
                        duration: trayMenu.revealed ? 120 : 80
                        easing.type: Easing.OutCubic
                    }
                }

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
                    id: menuColumn
                    width: parent.width
                    spacing: 2

                    Item {
                        width: parent.width
                        height: 30
                        visible: trayMenu.menuStack.length > 0

                        Rectangle {
                            anchors.fill: parent
                            radius: theme.radius.sm
                            color: backArea.containsMouse ? theme.colors.notchHover : "transparent"
                        }

                        Text {
                            anchors {
                                left: parent.left
                                leftMargin: theme.spacing.sm
                                verticalCenter: parent.verticalCenter
                            }
                            text: "‹ Back"
                            color: theme.colors.secondaryText
                            font.family: Fonts.text
                            font.pixelSize: theme.typography.caption
                            font.variableAxes: ({ "wght": 600 })
                        }

                        MouseArea {
                            id: backArea
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: trayMenu.back()
                        }
                    }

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
                            height: modelData.isSeparator ? 9 : trayMenu.rowHeight

                            readonly property bool hasIcon: String(modelData.icon || "") !== ""
                            readonly property real labelX: {
                                if (checkMark.visible)
                                    return checkMark.x + checkMark.width + theme.spacing.sm
                                if (rowIcon.visible)
                                    return rowIcon.x + rowIcon.width + theme.spacing.sm
                                return theme.spacing.sm
                            }

                            Rectangle {
                                visible: row.modelData.isSeparator
                                anchors.centerIn: parent
                                width: parent.width - theme.spacing.md * 2
                                height: 1
                                color: theme.colors.outlineVariant
                                opacity: 0.6
                            }

                            Rectangle {
                                visible: !row.modelData.isSeparator
                                anchors.fill: parent
                                radius: theme.radius.sm
                                color: rowArea.containsMouse ? theme.colors.notchHover : "transparent"

                                Behavior on color {
                                    ColorAnimation { duration: theme.animation.hover }
                                }
                            }

                            Rectangle {
                                id: checkMark
                                visible: !row.modelData.isSeparator
                                    && row.modelData.buttonType !== QsMenuButtonType.None
                                anchors {
                                    left: parent.left
                                    leftMargin: theme.spacing.sm
                                    verticalCenter: parent.verticalCenter
                                }
                                width: 14
                                height: 14
                                radius: row.modelData.buttonType === QsMenuButtonType.RadioButton
                                    ? theme.radius.pill
                                    : 4
                                color: row.modelData.checkState === Qt.Checked
                                    ? theme.colors.accent
                                    : "transparent"
                                border.width: row.modelData.checkState === Qt.Checked ? 0 : 1
                                border.color: theme.colors.secondaryText

                                Text {
                                    anchors.centerIn: parent
                                    visible: row.modelData.checkState === Qt.Checked
                                    text: "✓"
                                    color: "#000000"
                                    font.family: Fonts.text
                                    font.pixelSize: 9
                                    font.bold: true
                                }
                            }

                            Image {
                                id: rowIcon
                                visible: !row.modelData.isSeparator && row.hasIcon
                                anchors {
                                    left: parent.left
                                    leftMargin: checkMark.visible
                                        ? theme.spacing.sm * 2 + checkMark.width
                                        : theme.spacing.sm
                                    verticalCenter: parent.verticalCenter
                                }
                                width: 14
                                height: 14
                                source: row.hasIcon ? row.modelData.icon : ""
                                fillMode: Image.PreserveAspectFit
                                smooth: true
                            }

                            Text {
                                visible: !row.modelData.isSeparator
                                anchors {
                                    left: parent.left
                                    leftMargin: row.labelX
                                    right: chevron.visible ? chevron.left : parent.right
                                    rightMargin: theme.spacing.sm
                                    verticalCenter: parent.verticalCenter
                                }
                                text: row.modelData.text
                                color: row.modelData.enabled
                                    ? theme.colors.primaryText
                                    : theme.colors.secondaryText
                                font.family: Fonts.text
                                font.pixelSize: theme.typography.status
                                elide: Text.ElideRight
                            }

                            Text {
                                id: chevron
                                visible: !row.modelData.isSeparator && row.modelData.hasChildren
                                anchors {
                                    right: parent.right
                                    rightMargin: theme.spacing.sm
                                    verticalCenter: parent.verticalCenter
                                }
                                text: "›"
                                color: theme.colors.secondaryText
                                font.family: Fonts.text
                                font.pixelSize: theme.typography.body
                            }

                            MouseArea {
                                id: rowArea
                                anchors.fill: parent
                                hoverEnabled: true
                                enabled: row.modelData.enabled && !row.modelData.isSeparator
                                cursorShape: Qt.PointingHandCursor
                                onClicked: {
                                    if (row.modelData.hasChildren) {
                                        trayMenu.enter(row.modelData)
                                    } else {
                                        row.modelData.triggered()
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

}
