import QtQuick
import Quickshell.Services.Mpris
import "../../ui"
import "../../ui/components"

Item {
    id: root

    property var player: null

    signal closeRequested()

    implicitWidth: 408
    implicitHeight: 260

    Theme { id: theme }

    function cycleLoop() {
        if (!player)
            return
        const states = [MprisLoopState.None, MprisLoopState.Track, MprisLoopState.Playlist]
        const i = states.indexOf(player.loopState)
        player.loopState = states[(i + 1) % states.length]
    }
}