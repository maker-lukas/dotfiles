import QtQuick
import Quickshell
import Quickshell.Widgets
import "../../ui"

Item {
    id: root

    signal closeRequested()

    property string query: ""

    readonly property var results: {
        const needle = root.query.trim().toLowerCase()
        const apps = DesktopEntries.applications.values.filter(a => !a.noDisplay)

        const matches = apps.filter(app => {
            if (!needle)
                return true
            const fields = [app.name, app.genericName, app.comment, app.id, ...(app.keywords || [])]
            return fields.some(f => String(f || "").toLowerCase().includes(needle))
        })

        matches.sort((a, b) => {
            const an = String(a.name).toLowerCase()
            const bn = String(b.name).toLowerCase()
            const ar = an.startsWith(needle) ? 0 : 1
            const br = bn.startsWith(needle) ? 0 : 1
            return ar - br || an.localeCompare(bn)
        })
        return matches
    }

    implicitWidth: 408
    implicitHeight: 360

    Theme { id: theme }

    function launch(app) {
        if (!app)
            return
        app.execute()
        root.closeRequested()
    }

    function move(delta) {
        const count = root.results.length
        if (count === 0)
            return
        list.currentIndex = (Math.max(0, list.currentIndex) + delta + count) % count
        list.positionViewAtIndex(list.currentIndex, ListView.Contain)
    }

    onVisibleChanged: {
        if (visible) {
            search.text = ""
            root.query = ""
            list.currentIndex = 0
            search.forceActiveFocus()
        }
    }

    // Search bar
    Item {
        id: searchBox
        anchors.top: parent.top
        width: parent.width
        height: 44

        Text {
            anchors.left: parent.left
            anchors.verticalCenter: parent.verticalCenter
            visible: search.text.length === 0
            text: "Search apps…"
            color: theme.colors.secondaryText
            font.family: Fonts.text
            font.pixelSize: theme.typography.bodyLarge
        }

        TextInput {
            id: search
            anchors.fill: parent
            verticalAlignment: TextInput.AlignVCenter
            color: theme.colors.primaryText
            selectionColor: theme.colors.accent
            selectedTextColor: "#000000"
            font.family: Fonts.text
            font.pixelSize: theme.typography.bodyLarge
            clip: true

            onTextEdited: {
                root.query = text
                list.currentIndex = 0
            }

            Keys.onDownPressed: root.move(1)
            Keys.onUpPressed: root.move(-1)
            Keys.onReturnPressed: root.launch(root.results[list.currentIndex])
            Keys.onEnterPressed: root.launch(root.results[list.currentIndex])
            Keys.onEscapePressed: root.closeRequested()
        }
    }

    Rectangle {
        id: divider
        anchors.top: searchBox.bottom
        width: parent.width
        height: 1
        color: theme.colors.notchHover
    }

    ListView {
        id: list
        anchors.top: divider.bottom
        anchors.topMargin: theme.spacing.xs
        width: parent.width
        height: parent.height - searchBox.height - divider.height - theme.spacing.xs
        clip: true
        spacing: 2
        model: root.results
        currentIndex: 0
        keyNavigationWraps: true
        highlightFollowsCurrentItem: true
        highlightMoveDuration: 50
        highlightResizeDuration: 0
        boundsBehavior: Flickable.StopAtBounds

        highlight: Rectangle {
            radius: theme.radius.sm
            color: theme.colors.notchHover
        }

        delegate: Item {
            id: row
            required property var modelData
            required property int index

            width: list.width
            height: 46

            readonly property string iconSource: {
                const name = String(modelData.icon || "")
                return name.startsWith("/")
                    ? "file://" + name
                    : Quickshell.iconPath(name, "application-x-executable")
            }

            Rectangle {
                id: iconBox
                anchors.left: parent.left
                anchors.leftMargin: theme.spacing.sm
                anchors.verticalCenter: parent.verticalCenter
                width: 30
                height: 30
                radius: theme.radius.xs
                color: Qt.rgba(
                    theme.colors.primaryText.r,
                    theme.colors.primaryText.g,
                    theme.colors.primaryText.b,
                    0.08
                )

                IconImage {
                    anchors.centerIn: parent
                    implicitSize: 20
                    source: row.iconSource
                }
            }

            Column {
                anchors.left: iconBox.right
                anchors.leftMargin: theme.spacing.sm
                anchors.right: parent.right
                anchors.rightMargin: theme.spacing.sm
                anchors.verticalCenter: parent.verticalCenter
                spacing: 1

                Text {
                    width: parent.width
                    text: row.modelData.name
                    color: theme.colors.primaryText
                    elide: Text.ElideRight
                    font.family: Fonts.text
                    font.pixelSize: theme.typography.body
                    font.weight: Font.Medium
                }

                Text {
                    width: parent.width
                    visible: text.length > 0
                    text: row.modelData.comment || row.modelData.genericName || ""
                    color: theme.colors.secondaryText
                    elide: Text.ElideRight
                    font.family: Fonts.text
                    font.pixelSize: theme.typography.caption
                }
            }

            MouseArea {
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onEntered: list.currentIndex = row.index
                onClicked: {
                    list.currentIndex = row.index
                    root.launch(row.modelData)
                }
            }
        }
    }

    Text {
        anchors.centerIn: parent
        anchors.verticalCenterOffset: 20
        visible: root.results.length === 0
        text: "No apps found"
        color: theme.colors.secondaryText
        font.family: Fonts.text
        font.pixelSize: theme.typography.body
    }
}