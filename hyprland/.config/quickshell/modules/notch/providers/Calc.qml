import QtQuick
import Quickshell
import Quickshell.Io

Scope {
    id: root
    property var items: []
    property string expr: ""
    property string asked: ""

    function looksLikeMath(t) {
        return /\d/.test(t) && /[-+*\/^%()]|\bto\b|\bin\b/i.test(t)
    }

    function update(text) {
        root.expr = text.trim()
        root.items = []
        if (looksLikeMath(root.expr)) debounce.restart()
        else debounce.stop()
    }

    Timer {
        id: debounce
        interval: 250
        onTriggered: {
            if (proc.running) return
            root.asked = root.expr
            proc.running = true
        }
    }

    Process {
        id: proc
        command: ["qalc", "-t", root.asked]
        stdout: StdioCollector {
            onStreamFinished: {
                if (root.asked !== root.expr) { debounce.restart(); return }
                const out = text.trim()
                if (!out || out.toLowerCase().includes("error")) return
                root.items = [{
                    key: "calc",
                    title: out,
                    subtitle: root.expr + "   (Enter to copy)",
                    icon: Quickshell.iconPath("accessories-calculator-symbolic", "application-x-executable"),
                    iconColor: "#FFFFFF",
                    score: 1000,
                    run: () => Quickshell.execDetached(["wl-copy", out])
                }]
            }
        }
    }
}
