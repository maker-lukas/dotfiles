import QtQuick
import Quickshell
import "../Fuzzy.js" as Fuzzy

Scope {
    id: root
    property var items: []

    function iconUrl(name) {
        name = String(name || "")
        return name.startsWith("/") ? "file://" + name
            : Quickshell.iconPath(name, "application-x-executable")
    }

    function update(text) {
        const out = []
        for (const app of DesktopEntries.applications.values) {
            if (app.noDisplay) continue
            let s = Fuzzy.score(text, app.name)
            if (s < 0) {
                const other = [app.genericName, app.comment, ...(app.keywords || [])].join(" ")
                s = Fuzzy.score(text, other)
                if (s < 0) continue
                s = s * 0.3
            }
            out.push({
                key: "app:" + app.id,
                title: app.name,
                subtitle: app.comment || app.genericName || "",
                icon: iconUrl(app.icon),
                score: s,
                run: () => app.execute()
            })
        }
        root.items = out
    }
}
