import QtQuick
import Quickshell
import Quickshell.Io
import "../../ui"

Item {
    id: root

    property bool active: false
    property int barCount: 6
    property int barWidth: 3
    property int barGap: 2
    property int maxHeight: 20
    property int minHeight: 4
    property var values: new Array(barCount).fill(0)

    Theme { id: theme }

    implicitWidth: barsRow.implicitWidth
    implicitHeight: maxHeight

    onActiveChanged: if (!active) values = new Array(barCount).fill(0)

    Process {
        id: cava
        command: ["cava", "-p", Quickshell.shellPath("assets/cava.conf")]
        running: root.active

        stdout: SplitParser {
            onRead: line => {
                const parts = line.trim().split(";")
                if (parts.length < root.barCount)
                    return

                const next = []
                for (let i = 0; i < root.barCount; i++)
                    next.push(Math.min(1, (parseInt(parts[i], 10) || 0) / 100))
                root.values = next
            }
        }
    }

    Row {
        id: barsRow
        anchors.centerIn: parent
        height: root.maxHeight
        spacing: root.barGap

        Repeater {
            model: root.barCount

            Rectangle {
                required property int index
                anchors.verticalCenter: parent.verticalCenter
                width: root.barWidth

                height: Math.max(
                    root.minHeight,
                    Math.round((root.values[index] || 0) * root.maxHeight / 2) * 2
                )

                radius: width / 2
                // color: "#E877C2"

                gradient: Gradient {
                    GradientStop { position: 0.0; color: "#E877C2" }
                    GradientStop { position: 1.0; color: "#470a45" }
                }

                Behavior on height {
                    NumberAnimation {
                        duration: 35
                        easing.type: Easing.OutCubic
                    }
                }
            }
        }
    }
}