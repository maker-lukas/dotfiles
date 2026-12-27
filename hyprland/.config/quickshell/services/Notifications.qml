pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Services.Notifications

Item {
    id: service
    visible: false

    readonly property int maxPopups: 1
    readonly property int maxHistory: 40

    property bool doNotDisturb: false
    property bool timersSuspended: false

    property int revision: 0

    ListModel { id: popupModel }
    ListModel { id: historyModel }

    property alias popups: popupModel
    property alias history: historyModel

    readonly property var currentPopup: {
        service.revision
        if (popupModel.count === 0)
            return null
        const row = popupModel.get(0)
        return {
            entryKey: row.entryKey,
            app: row.app,
            appIcon: row.appIcon,
            desktopEntry: row.desktopEntry,
            summary: row.summary,
            body: row.body,
            image: row.image,
            actionsJson: row.actionsJson,
            urgency: row.urgency,
            expireTimeout: row.expireTimeout,
            timestamp: row.timestamp
        }
    }

    property var liveRefs: ({})
    property var popupTimers: ({})
    property var timestamps: ({})

    component PopupTimer: Timer {
        required property string entryKey
        repeat: false
        running: !service.timersSuspended
        onTriggered: service.expirePopup(entryKey)
    }

    Component {
        id: timerComponent
        PopupTimer {}
    }

    function durationFor(urgency, expireTimeout) {
        if (urgency === NotificationUrgency.Critical)
            return 0

        const requested = Number(expireTimeout || 0)
        let milliseconds = 0
        if (isFinite(requested) && requested > 0)
            milliseconds = requested <= 300 ? requested * 1000 : requested

        const fallback = urgency === NotificationUrgency.Low ? 3000 : 3000
        if (milliseconds <= 0)
            return fallback

        return Math.min(15000, Math.max(3000, Math.round(milliseconds)))
    }

    function makeSnapshot(notification, entryKey, timestamp) {
        const actions = []
        const notifActions = notification.actions || []
        for (let i = 0; i < notifActions.length; i++) {
            const action = notifActions[i]
            actions.push({
                identifier: action ? action.identifier : "",
                text: action ? action.text : ""
            })
        }

        return {
            entryKey: entryKey,
            app: notification.appName || "",
            appIcon: notification.appIcon || "",
            desktopEntry: notification.desktopEntry || "",
            summary: notification.summary || "",
            body: notification.body || "",
            image: notification.image || "",
            actionsJson: JSON.stringify(actions),
            urgency: notification.urgency,
            expireTimeout: notification.expireTimeout,
            timestamp: timestamp
        }
    }

    function indexOfKey(model, entryKey) {
        for (let i = 0; i < model.count; i++) {
            if (model.get(i).entryKey === entryKey)
                return i
        }
        return -1
    }

    function insertSnapshot(model, snapshot) {
        const existing = indexOfKey(model, snapshot.entryKey)
        if (existing >= 0) {
            updateSnapshot(model, snapshot)
            return
        }
        model.insert(0, snapshot)
        service.revision++
    }

    function updateSnapshot(model, snapshot) {
        const index = indexOfKey(model, snapshot.entryKey)
        if (index < 0)
            return

        const roles = [
            "app", "appIcon", "desktopEntry", "summary", "body", "image",
            "actionsJson", "urgency", "expireTimeout", "timestamp"
        ]
        for (let i = 0; i < roles.length; i++)
            model.setProperty(index, roles[i], snapshot[roles[i]])
        service.revision++
    }

    function removeAt(model, index) {
        if (index < 0)
            return
        model.remove(index)
        service.revision++
    }

    function removeKey(model, entryKey) {
        removeAt(model, indexOfKey(model, entryKey))
    }

    function refreshNotification(entryKey) {
        const notification = service.liveRefs[entryKey]
        if (!notification)
            return

        const timestamp = service.timestamps[entryKey] || Date.now()
        const snapshot = makeSnapshot(notification, entryKey, timestamp)
        updateSnapshot(historyModel, snapshot)
        updateSnapshot(popupModel, snapshot)
    }

    function watchForUpdates(notification, entryKey) {
        const signals = [
            "summaryChanged", "bodyChanged", "appNameChanged", "appIconChanged",
            "desktopEntryChanged", "imageChanged", "urgencyChanged",
            "expireTimeoutChanged", "actionsChanged", "hintsChanged"
        ]

        for (let i = 0; i < signals.length; i++) {
            const signal = notification[signals[i]]
            if (signal && typeof signal.connect === "function")
                signal.connect(() => service.refreshNotification(entryKey))
        }
    }

    function destroyPopupTimer(entryKey) {
        const timer = service.popupTimers[entryKey]
        if (!timer)
            return
        timer.stop()
        timer.destroy()
        delete service.popupTimers[entryKey]
    }

    function schedulePopupTimer(snapshot) {
        const duration = durationFor(snapshot.urgency, snapshot.expireTimeout)
        if (duration <= 0)
            return

        destroyPopupTimer(snapshot.entryKey)
        service.popupTimers[snapshot.entryKey] = timerComponent.createObject(service, {
            entryKey: snapshot.entryKey,
            interval: duration
        })
    }

    function trimPopups() {
        while (popupModel.count > service.maxPopups) {
            const last = popupModel.get(popupModel.count - 1)
            service.destroyPopupTimer(last.entryKey)
            removeAt(popupModel, popupModel.count - 1)
        }
    }

    function trimHistory() {
        while (historyModel.count > service.maxHistory)
            removeAt(historyModel, historyModel.count - 1)
    }

    function handleNotification(notification) {
        notification.tracked = true

        const timestamp = Date.now()
        const entryKey = String(notification.id) + "-" + String(timestamp)
        const snapshot = makeSnapshot(notification, entryKey, timestamp)

        service.timestamps[entryKey] = timestamp
        service.liveRefs[entryKey] = notification
        service.watchForUpdates(notification, entryKey)

        notification.closed.connect(reason => {
            if (service.liveRefs[entryKey] === notification)
                delete service.liveRefs[entryKey]
            delete service.timestamps[entryKey]

            service.destroyPopupTimer(entryKey)
            if (reason === NotificationCloseReason.CloseRequested)
                service.removeFromHistory(entryKey)
        })

        if (!notification.transient) {
            insertSnapshot(historyModel, snapshot)
            trimHistory()
        }

        if (!service.doNotDisturb) {
            insertSnapshot(popupModel, snapshot)
            schedulePopupTimer(snapshot)
            trimPopups()
        }
    }

    function expirePopup(entryKey) {
        removeKey(popupModel, entryKey)
        service.destroyPopupTimer(entryKey)

        const notification = service.liveRefs[entryKey]
        if (notification && notification.tracked)
            notification.expire()
    }

    function dismissPopup(entryKey) {
        removeKey(popupModel, entryKey)
        service.destroyPopupTimer(entryKey)

        const notification = service.liveRefs[entryKey]
        if (notification && notification.tracked)
            notification.dismiss()
    }

    function dismissFromCenter(entryKey) {
        removeKey(historyModel, entryKey)
        service.dismissPopup(entryKey)
    }

    function removeFromHistory(entryKey) {
        removeKey(historyModel, entryKey)
        removeKey(popupModel, entryKey)
        service.destroyPopupTimer(entryKey)
    }

    function getDetails(entryKey, notification) {
        let appName = notification ? notification.appName || "" : ""
        let desktopEntry = notification ? notification.desktopEntry || "" : ""

        if (appName === "" || desktopEntry === "") {
            const index = indexOfKey(popupModel, entryKey)
            if (index >= 0) {
                const row = popupModel.get(index)
                if (appName === "")
                    appName = row.app || ""
                if (desktopEntry === "")
                    desktopEntry = row.desktopEntry || ""
            }
        }

        return {
            appName: appName,
            desktopEntry: desktopEntry
        }
    }

    function findEntry(appName, desktopEntry) {
        let entry = DesktopEntries.heuristicLookup(desktopEntry || appName)

        if (!entry && desktopEntry !== "")
            entry = DesktopEntries.byId(desktopEntry)

        if (!entry && appName !== "") {
            const needle = appName.toLowerCase()
            for (const app of DesktopEntries.applications.values) {
                if (app.noDisplay)
                    continue
                if (String(app.name).toLowerCase().includes(needle)
                    || String(app.id).toLowerCase().includes(needle)) {
                    entry = app
                    break
                }
            }
        }

        return entry
    }

    function focusAppWindow(appName, desktopEntry) {
        const candidates = []

        function add(value) {
            const text = String(value || "").trim().toLowerCase()
            if (/^[a-z0-9]{3,}$/.test(text) && !candidates.includes(text))
                candidates.push(text)
        }

        function addTokens(value) {
            const parts = String(value || "").toLowerCase().split(/[^a-z0-9]+/)
            for (let i = 0; i < parts.length; i++) {
                if (parts[i].length >= 4)
                    add(parts[i])
            }
        }

        add(appName)
        add(desktopEntry)
        addTokens(appName)
        addTokens(desktopEntry)

        const entry = service.findEntry(appName, desktopEntry)
        if (entry) {
            add(entry.id)
            add(entry.name)
            add(entry.startupClass)
            addTokens(entry.id)
            addTokens(entry.name)
            addTokens(entry.startupClass)
        }

        if (candidates.length === 0)
            return

        if (candidates.length === 0)
            return

        try {
            Hyprland.dispatch(
                'hl.dsp.focus({ window = "class:^(?i).*(' + candidates.join("|") + ').*$" })'
            )
        } catch (error) {
            // A failed focus dispatch must never block launching the app.
        }
    }

    function openAppFor(entryKey, notification) {
        const details = service.getDetails(entryKey, notification)
        service.focusAppWindow(details.appName, details.desktopEntry)

        let entry = null
        try {
            entry = service.findEntry(details.appName, details.desktopEntry)
        } catch (error) {
            entry = null
        }

        if (entry) {
            try {
                entry.execute()
                return
            } catch (error) {
                // Fall through to gtk-launch.
            }
        }

        if (details.desktopEntry !== "") {
            Quickshell.execDetached(["gtk-launch", details.desktopEntry])
            return
        }

        if (details.appName !== "")
            Quickshell.execDetached(["gtk-launch", details.appName.toLowerCase()])
    }

    function invokeDefault(entryKey) {
        const notification = service.liveRefs[entryKey]
        let invoked = false

        if (notification) {
            const actions = notification.actions || []
            for (let i = 0; i < actions.length; i++) {
                if (actions[i] && actions[i].identifier === "default") {
                    actions[i].invoke()
                    invoked = true
                    break
                }
            }
        }

        if (invoked) {
            const details = service.getDetails(entryKey, notification)
            service.focusAppWindow(details.appName, details.desktopEntry)
        } else {
            service.openAppFor(entryKey, notification)
        }

        service.dismissPopup(entryKey)
    }

    function invokeAction(entryKey, identifier) {
        const notification = service.liveRefs[entryKey]
        if (notification) {
            const actions = notification.actions || []
            for (let i = 0; i < actions.length; i++) {
                if (actions[i] && actions[i].identifier === identifier) {
                    actions[i].invoke()
                    break
                }
            }
        }
        service.dismissPopup(entryKey)
    }

    function clearHistory() {
        for (const entryKey in service.popupTimers)
            service.destroyPopupTimer(entryKey)

        const live = service.liveRefs
        service.liveRefs = ({})
        service.timestamps = ({})

        popupModel.clear()
        historyModel.clear()
        service.revision++

        for (const entryKey in live) {
            const notification = live[entryKey]
            if (notification && notification.tracked)
                notification.dismiss()
        }
    }

    NotificationServer {
        id: server
        keepOnReload: false
        imageSupported: true
        actionsSupported: true
        bodySupported: true
        bodyMarkupSupported: false
        bodyHyperlinksSupported: false
        bodyImagesSupported: false
        persistenceSupported: true
        inlineReplySupported: false

        onNotification: notification => service.handleNotification(notification)
    }
}
