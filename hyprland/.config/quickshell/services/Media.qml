import Quickshell
import Quickshell.Services.Mpris

Scope {
    id: root

    property var allowedSources: [
        "spotify",
        "radio.garden",
        "soundcloud.com"
    ]

    readonly property bool playing: player !== null && player.isPlaying

    function isMusicPlayer(p) {
        if (!p)
            return false
        const names = [p.identity, p.desktopEntry, p.dbusName].join(" ")
        let url = ""
        if (p.metadata && p.metadata["xesam:url"]) {
            const raw = p.metadata["xesam:url"]
            url = Array.isArray(raw) ? raw.join(" ") : String(raw)
        }
        const haystack = (names + " " + url).toLowerCase()
        return root.allowedSources.some(src => haystack.includes(src))
    }

    readonly property var players: Mpris.players.values.filter(p => root.isMusicPlayer(p))
    readonly property var playingPlayer: players.find(p => p.isPlaying) ?? null

    property var lastPlayer: null
    onPlayingPlayerChanged: if (playingPlayer) lastPlayer = playingPlayer

    readonly property var player: playingPlayer
        ?? (players.includes(lastPlayer) ? lastPlayer : players[0] ?? null)

    readonly property bool active: player !== null
}
