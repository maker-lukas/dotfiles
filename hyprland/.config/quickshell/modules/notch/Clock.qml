import QtQuick
import "../../ui"

Item {
    id: root

    property date now: new Date()

    implicitWidth: label.implicitWidth
    implicitHeight: label.implicitHeight

    Theme { id: theme }

    Timer {
        interval: 1000
        running: true
        repeat: true
        onTriggered: root.now = new Date()
    }

    Text {
        id: label
        anchors.centerIn: parent
        text: Qt.formatTime(root.now, "HH:mm AP")
        color: theme.colors.primaryText
        font.family: Fonts.text
        font.pixelSize: theme.typography.body
        font.weight: Font.Bold
        font.features: { "tnum" : 1 }
    }
}