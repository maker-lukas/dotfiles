import QtQuick
import Quickshell.Hyprland
import "../../ui"

Item {
    id: switcher

    property int dotSize: 8
    property int activeWidth: 20
    property int dotSpacing: 6
    property int duration: 250
    property int scrollTimeout: 150
    property bool canScroll: true

    Theme { id: theme }

    implicitWidth: dotsRow.implicitWidth
    implicitHeight: theme.notch.idleHeight

    Timer {
        id: scrollCooldown
        interval: switcher.scrollTimeout
        repeat: false
        onTriggered: switcher.canScroll = true
    }

    property var occupiedIds: {
        const ids = []
        for (const toplevel of Hyprland.toplevels.values) {
            const ws = toplevel.workspace
            if (ws !== null && ws.id > 0 && !ids.includes(ws.id))
                ids.push(ws.id)
        }
        ids.sort((a, b) => a - b)
        return ids
    }

    property int lastOccupied: occupiedIds.length > 0
        ? occupiedIds[occupiedIds.length - 1]
        : 1

    property var workspaceIds: {
        const ids = occupiedIds.slice()
        const trailing = lastOccupied + 1
        if (!ids.includes(trailing))
            ids.push(trailing)
        const focused = Hyprland.focusedWorkspace !== null
            ? Hyprland.focusedWorkspace.id : 0
        if (focused > 0 && !ids.includes(focused))
            ids.push(focused)
        if (ids.length === 1)
            ids.push(ids[0] === 1 ? 2 : 1)
        ids.sort((a, b) => a - b)
        return ids
    }

    function focusWorkspace(id) {
        Hyprland.dispatch('hl.dsp.focus({ workspace = "' + id + '" })')
    }

    function adjacentWorkspaceId(current, step) {
        const ids = switcher.workspaceIds
        if (step > 0) {
            for (const id of ids)
                if (id > current)
                    return id
            return ids[ids.length - 1]
        }
        for (let i = ids.length - 1; i >= 0; i--)
            if (ids[i] < current)
                return ids[i]
        return ids[0]
    }

    Row {
        id: dotsRow
        anchors.verticalCenter: parent.verticalCenter
        spacing: switcher.dotSpacing

        Repeater {
            model: switcher.workspaceIds

            Rectangle {
                id: dot
                required property int modelData

                readonly property bool isActive: Hyprland.focusedWorkspace !== null
                    && Hyprland.focusedWorkspace.id === dot.modelData

                width: isActive ? switcher.activeWidth : switcher.dotSize
                height: switcher.dotSize
                radius: switcher.dotSize / 2

                color: isActive ? theme.colors.accent : theme.colors.primaryText
                opacity: isActive ? 1 : mouse.containsMouse ? 0.55 : 0.25

                Behavior on width {
                    NumberAnimation {
                        duration: switcher.duration
                        easing.type: Easing.OutCubic
                    }
                }
                Behavior on opacity {
                    NumberAnimation {
                        duration: switcher.duration
                        easing.type: Easing.OutCubic
                    }
                }

                MouseArea {
                    id: mouse
                    anchors.fill: parent
                    anchors.leftMargin: -3
                    anchors.rightMargin: -3
                    anchors.topMargin: -8
                    anchors.bottomMargin: -8
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: switcher.focusWorkspace(dot.modelData)
                }
            }
        }
    }

    WheelHandler {
        acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad

        onWheel: event => {
            if (event.angleDelta.y === 0)
                return

            if (!switcher.canScroll) {
                event.accepted = true
                return
            }

            const current = Hyprland.focusedWorkspace !== null
                ? Hyprland.focusedWorkspace.id : 1
            const step = event.angleDelta.y < 0 ? 1 : -1
            const target = switcher.adjacentWorkspaceId(current, step)

            switcher.focusWorkspace(target)
            event.accepted = true

            switcher.canScroll = false
            scrollCooldown.restart()
        }
    }
}