import QtQuick
import Quickshell
import "../Fuzzy.js" as Fuzzy

Scope {
    id: root
    property var items: []

    readonly property var commands: [
        { id: "lock", title: "Lock screen", keywords: "lock", icon: "system-lock-screen-symbolic", cmd: ["loginctl", "lock-session"] },
        { id: "suspend", title: "Suspend", keywords: "sleep", icon: "system-suspend-symbolic", cmd: ["systemctl", "suspend"] },
        { id: "reboot", title: "Restart", keywords: "reboot", icon: "system-reboot-symbolic", cmd: ["systemctl", "reboot"] },
        { id: "poweroff", title: "Shut down", keywords: "power off turn off", icon: "system-shutdown-symbolic", cmd: ["systemctl", "poweroff"] }
    ]

    readonly property var withValue: ({
        brightness: { title: v => "Set brightness to " + v + "%", icon: "display-brightness-symbolic",
                      cmd: v => ["brightnessctl", "set", v + "%"] },
        volume:     { title: v => "Set volume to " + v + "%",     icon: "audio-volume-high-symbolic",
                      cmd: v => ["wpctl", "set-volume", "@DEFAULT_AUDIO_SINK@", (v / 100).toFixed(2)] }
    })

    function update(text) {
        const out = []

        const m = text.trim().toLowerCase().match(/^(brightness|volume)\s+(\d{1,3})%?$/)
        if (m) {
            const spec = root.withValue[m[1]]
            const v = Math.min(100, parseInt(m[2]))
            out.push({
                key: "cmd:" + m[1], title: spec.title(v), subtitle: "System",
                icon: Quickshell.iconPath(spec.icon, "application-x-executable"),
                iconColor: "#FFFFFF",
                score: 900,
                run: () => Quickshell.execDetached(spec.cmd(v))
            })
        }

        for (const c of root.commands) {
            const s = Fuzzy.score(text, c.title + " " + c.keywords)
            if (s < 0 || !text) continue
            out.push({
                key: "cmd:" + c.id, title: c.title, subtitle: "System",
                icon: Quickshell.iconPath(c.icon, "application-x-executable"),
                iconColor: "#FFFFFF",
                score: s,
                run: () => Quickshell.execDetached(c.cmd)
            })
        }
        root.items = out
    }
}
