import Quickshell
import Quickshell.Services.Mpris

Scope {
    id: root

    readonly property var players: Mpris.players.values
    readonly property var playingPlayer: players.find(p => p.isPlaying) ?? null

    property var lastPlayer: null
    onPlayingPlayerChanged: if (playingPlayer) lastPlayer = playingPlayer

    readonly property var player: playingPlayer
        ?? (players.includes(lastPlayer) ? lastPlayer : players[0] ?? null)

    readonly property bool active: player !== null
}