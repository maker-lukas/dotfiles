import QtQuick
import "../../ui"

Item {
    id: root

    signal clicked()

    property date now: new Date()

    implicitWidth: label.implicitWidth
    implicitHeight: theme.notch.idleHeight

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
        text: Qt.formatTime(root.now, "h:mm AP")
        color: theme.colors.primaryText
        font.family: Fonts.text
        font.pixelSize: theme.typography.body
        font.variableAxes: ({ "wght": 800 })
        font.features: { "tnum": 1 }
    }

    MouseArea {
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }
}