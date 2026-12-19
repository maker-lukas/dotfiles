import QtQuick
import "../../ui"

Item {
    id: root

    signal clockClicked()

    implicitWidth: clock.implicitWidth + theme.spacing.lg * 2
    implicitHeight: theme.notch.idleHeight

    Theme { id: theme }

    Clock {
        id: clock
        anchors.centerIn: parent
        onClicked: root.clockClicked()
    }
}