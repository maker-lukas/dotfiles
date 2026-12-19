import Quickshell
import Quickshell.Services.Mpris

Scope {
    id: root

    property var musicApps: [
        "spotify"
    ]

    readonly property bool playing: player !== null && player.isPlaying

    function isMusicPlayer(p) {
        if (!p)
            return false
        const names = [p.identity, p.desktopEntry, p.dbusName]
            .map(v => String(v || "").toLowerCase())
        return root.musicApps.some(app => names.some(n => n.includes(app)))
    }

    readonly property var players: Mpris.players.values.filter(p => root.isMusicPlayer(p))
    readonly property var playingPlayer: players.find(p => p.isPlaying) ?? null

    property var lastPlayer: null
    onPlayingPlayerChanged: if (playingPlayer) lastPlayer = playingPlayer

    readonly property var player: playingPlayer
        ?? (players.includes(lastPlayer) ? lastPlayer : players[0] ?? null)

    readonly property bool active: player !== null
}