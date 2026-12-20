import QtQuick

Item {
    id: root

    property bool shown: false
    property int showDelay: 0
    property int showDuration: 180
    property int hideDelay: 0
    property int hideDuration: 120

    default property alias content: holder.data

    opacity: 0

    function play() {
        if (shown) {
            hideAnim.stop()
            showAnim.restart()
        } else {
            showAnim.stop()
            hideAnim.restart()
        }
    }

    Component.onCompleted: {
        if (shown)
            opacity = 1
    }

    onShownChanged: play()

    SequentialAnimation {
        id: showAnim

        PauseAnimation { duration: root.showDelay }
        NumberAnimation {
            target: root
            property: "opacity"
            to: 1
            duration: root.showDuration
            easing.type: Easing.OutCubic
        }
    }

    SequentialAnimation {
        id: hideAnim

        PauseAnimation { duration: root.hideDelay }
        NumberAnimation {
            target: root
            property: "opacity"
            to: 0
            duration: root.hideDuration
            easing.type: Easing.OutCubic
        }
    }

    Item {
        id: holder
        anchors.fill: parent
    }
}
