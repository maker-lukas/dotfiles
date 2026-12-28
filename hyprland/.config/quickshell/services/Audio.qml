import QtQuick
import Quickshell
import Quickshell.Services.Pipewire

Scope {
    id: root

    readonly property var sink: Pipewire.defaultAudioSink
    readonly property bool available: root.sink !== null && root.sink.audio !== null

    readonly property real volume: root.available
        ? Math.max(0, Math.min(1, root.sink.audio.volume))
        : 0
    readonly property bool muted: root.available ? root.sink.audio.muted : false
    readonly property int percent: Math.round(root.volume * 100)

    readonly property string outputName: {
        if (!root.sink)
            return "No output"
        return root.sink.description
            || root.sink.nickname
            || root.sink.name
            || "System output"
    }

    readonly property string iconName: {
        if (root.muted || root.percent <= 0)
            return "audio-volume-muted-symbolic"
        if (root.percent < 35)
            return "audio-volume-low-symbolic"
        if (root.percent < 70)
            return "audio-volume-medium-symbolic"
        return "audio-volume-high-symbolic"
    }

    signal changed()

    PwObjectTracker {
        objects: root.sink ? [root.sink] : []
    }

    Connections {
        target: root.available ? root.sink.audio : null

        function onVolumesChanged() {
            root.notifyChange()
        }

        function onMutedChanged() {
            root.notifyChange()
        }
    }

    onSinkChanged: {
        if (root.primed && root.available)
            root.changed()
    }

    property bool primed: false

    Timer {
        interval: 400
        running: true
        onTriggered: root.primed = true
    }

    function notifyChange() {
        if (!root.primed || !root.available)
            return
        root.changed()
    }


    function setVolume(value) {
        if (!root.available)
            return
        const next = Math.max(0, Math.min(1, value))
        if (root.sink.audio.muted)
            root.sink.audio.muted = false
        root.sink.audio.volume = next
    }

    function toggleMute() {
        if (!root.available)
            return
        root.sink.audio.muted = !root.sink.audio.muted
    }
}