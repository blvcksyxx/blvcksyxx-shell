import QtQuick

Column {
    id: picker
    property var host: null
    property var palette: null
    property bool open: false
    property string query: ""
    property alias field: searchField
    property alias box: searchBox
    readonly property var found: {
        if (!open || !host) return []
        const term = query.trim().toLowerCase()
        const apps = host.appCatalog || []
        const matches = []
        for (let i = 0; i < apps.length; i++) {
            const app = apps[i]
            if (term === "" || String(app.name || "").toLowerCase().indexOf(term) >= 0 || String(app.id || "").toLowerCase().indexOf(term) >= 0) matches.push(app)
        }
        return matches.slice(0, term === "" ? 8 : 14)
    }
    spacing: 2

    onOpenChanged: if (!open) { query = ""; searchField.text = "" }

    Rectangle {
        id: searchBox
        width: picker.width
        height: 42
        radius: Look.sq ? 0 : (picker.open ? 21 : 14)
        color: picker.open ? picker.palette.cardHi : (boxMouse.containsMouse ? picker.palette.cardHi : Qt.rgba(1, 1, 1, 0.05))
        border.width: searchField.activeFocus ? 2 : 0
        border.color: picker.palette.primary
        Behavior on radius { NumberAnimation { duration: 300; easing.type: Easing.OutBack; easing.overshoot: 1.5 } }
        MIcon {
            x: 13
            anchors.verticalCenter: parent.verticalCenter
            size: 17
            name: picker.open ? "search" : "add_circle"
            glyph: String.fromCodePoint(picker.open ? 0xF0349 : 0xF0415)
            color: picker.open ? picker.palette.fg : picker.palette.primary
        }
        Text {
            visible: !picker.open
            x: 40
            anchors.verticalCenter: parent.verticalCenter
            text: Tr.t("Add apps ...")
            color: picker.palette.primary
            font.family: Fonts.main
            font.pixelSize: 12
            font.weight: Font.Medium
        }
        MouseArea {
            id: boxMouse
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.IBeamCursor
            onClicked: { picker.open = true; searchField.forceActiveFocus() }
        }
        TextInput {
            id: searchField
            visible: picker.open
            x: 40
            width: parent.width - 52
            anchors.verticalCenter: parent.verticalCenter
            color: picker.palette.fg
            font.family: Fonts.main
            font.pixelSize: 13
            selectionColor: picker.palette.primary
            selectedTextColor: picker.palette.inkPrimary
            clip: true
            onTextChanged: picker.query = text
            Keys.onEscapePressed: {
                if (text !== "") text = ""
                else { picker.open = false; focus = false }
            }
            Keys.onReturnPressed: if (picker.found.length > 0) picker.host.pinEntry(picker.found[0])
            Text { visible: searchField.text === ""; text: Tr.t("Search apps"); color: picker.palette.dim; font: searchField.font }
        }
    }

    Column {
        visible: picker.open
        width: picker.width
        spacing: 2
        Repeater {
            model: picker.found
            delegate: Rectangle {
                id: result
                required property var modelData
                readonly property bool pinned: picker.host.pinnedId(modelData)
                width: parent.width
                height: 40
                radius: Look.sq ? 0 : 14
                color: resultMouse.containsMouse ? picker.palette.card : "transparent"
                AppIcon {
                    x: 8
                    anchors.verticalCenter: parent.verticalCenter
                    size: 26
                    name: result.modelData.icon || ""
                    keys: [result.modelData.id, result.modelData.name]
                    look: picker.host.dk ? picker.host.dk.look : "original"
                    shape: picker.host.dk ? picker.host.dk.shape : ""
                    colors: picker.palette
                }
                Text {
                    x: 42
                    width: parent.width - 84
                    anchors.verticalCenter: parent.verticalCenter
                    elide: Text.ElideRight
                    text: result.modelData.name
                    color: picker.palette.fg
                    font.family: Fonts.main
                    font.pixelSize: 12
                }
                Rectangle {
                    anchors.right: parent.right
                    anchors.rightMargin: 6
                    anchors.verticalCenter: parent.verticalCenter
                    width: 30
                    height: 30
                    radius: Look.sq ? 0 : 15
                    color: result.pinned ? picker.palette.primary : (resultMouse.containsMouse ? picker.palette.cardHi : picker.palette.card)
                    MIcon {
                        anchors.centerIn: parent
                        size: 15
                        name: result.pinned ? "check" : "add"
                        glyph: String.fromCodePoint(result.pinned ? 0xF012C : 0xF0415)
                        color: result.pinned ? picker.palette.inkPrimary : picker.palette.fg
                    }
                }
                MouseArea {
                    id: resultMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        if (result.pinned) picker.host.unpinApp(picker.host.entryId(result.modelData))
                        else picker.host.pinEntry(result.modelData)
                    }
                }
            }
        }
        Text {
            visible: picker.found.length === 0
            leftPadding: 8
            text: Tr.t("No app with that name")
            color: picker.palette.dim
            font.family: Fonts.main
            font.pixelSize: 11
        }
    }
}
