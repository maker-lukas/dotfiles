import QtQuick
import Quickshell
import "../Fuzzy.js" as Fuzzy

Scope {
    id: root

    property var notificationService: null
    property var items: []
    property string lastQuery: ""

    readonly property bool active: !!root.notificationService
        && root.notificationService.doNotDisturb

    onActiveChanged: root.update(root.lastQuery)

    function update(text) {
        root.lastQuery = text

        const query = String(text || "").trim()
        if (query === "") {
            root.items = []
            return
        }

        const haystack = "do not disturb dnd notifications silence mute focus enable disable turn on off"
        const score = Fuzzy.score(query, haystack)

        if (score < 0) {
            root.items = []
            return
        }

        root.items = [{
            key: "dnd:toggle",
            title: root.active
                ? "Turn off Do Not Disturb"
                : "Turn on Do Not Disturb",
            icon: Quickshell.iconPath(
                root.active
                    ? "notifications-disabled-symbolic"
                    : "preferences-system-notifications-symbolic",
                "preferences-system-notifications-symbolic"
            ),
            iconColor: "#FFFFFF",
            score: score,
            run: () => {
                const service = root.notificationService
                if (!service)
                    return
                
                service.doNotDisturb = !service.doNotDisturb
                root.update(root.lastQuery)
            }
        }]
    }
}