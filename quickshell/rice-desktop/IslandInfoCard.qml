import Quickshell
import QtQuick

Item {
    id: card
    property var host: null
    property bool active: false
    readonly property var pp: host ? host.pal : null
    anchors.fill: parent

    // tabs: a pill of your key color slides under the one that is open
    Item {
        id: tabs
        anchors.horizontalCenter: parent.horizontalCenter; y: card.host.down ? 14 : 14
        width: tabRow.width + 8; height: 38
        Rectangle { anchors.fill: parent; radius: Look.sq ? 0 : (height / 2); color: card.pp ? card.pp.card : "#222" }
        Rectangle {
            id: tabPill
            readonly property var cur: card.host.infoTab === "system" ? tSys : (card.host.infoTab === "about" ? tAbout : tToday)
            x: 4 + cur.x; y: 4; width: cur.width; height: parent.height - 8; radius: Look.sq ? 0 : (height / 2)
            color: card.pp ? card.pp.primary : "white"
            Behavior on x { SpringAnimation { spring: 4; damping: 0.4; epsilon: 0.3 } }
            Behavior on width { SpringAnimation { spring: 4; damping: 0.4; epsilon: 0.3 } }
        }
        Row {
            id: tabRow
            x: 4; y: 4; height: parent.height - 8
            IslandTab { palette: card.pp; id: tToday; label: Tr.t("Today"); icon: "calendar_today"; selected: card.host.infoTab === "today"; onHit: card.host.infoTab = "today" }
            IslandTab { palette: card.pp; id: tSys; label: Tr.t("System"); icon: "memory"; selected: card.host.infoTab === "system"; onHit: card.host.infoTab = "system" }
            IslandTab { palette: card.pp; id: tAbout; label: Tr.t("About"); icon: "info"; selected: card.host.infoTab === "about"; onHit: card.host.infoTab = "about" }
            IslandTab { palette: card.pp; visible: Player.has; label: Tr.t("Music"); icon: "music_note"; selected: false
                onHit: card.host.pinMusic() }
        }
    }

    // ---------- today ----------
    Item {
        id: today
        x: 0; y: 62; width: parent.width; height: parent.height - 62
        opacity: card.host.infoTab === "today" ? 1 : 0
        visible: opacity > 0.01
        Behavior on opacity { NumberAnimation { duration: 220 } }
        transform: Translate { x: card.host.infoTab === "today" ? 0 : -24; Behavior on x { NumberAnimation { duration: 320; easing.type: Easing.BezierSpline; easing.bezierCurve: Look.decel } } }
        property var now: new Date()
        Timer { interval: 30000; running: card.active; repeat: true; triggeredOnStart: true; onTriggered: today.now = new Date() }
        // left: the day and the weather
        Column {
            x: 22; y: 4; width: 228; spacing: 2
            Text { text: Tr.day(today.now.getDay()); color: card.pp ? card.pp.primary : "#aaa"; font.family: Fonts.main; font.pixelSize: 13; font.weight: Font.DemiBold }
            Text { text: today.now.getDate() + " " + Tr.month(today.now.getMonth(), true); color: card.pp ? card.pp.fg : "white"; font.family: Fonts.main; font.pixelSize: 26; font.weight: Font.DemiBold }
        }
        Item {
            x: 22; y: 74; width: 228; height: 72
            Item { id: wIc; width: 66; height: 66; anchors.verticalCenter: parent.verticalCenter
                Blob { anchors.fill: parent; kind: Look.shape; color: card.pp ? card.pp.container : "#333"
                    SlowSpin { turn: 360; period: 40000; running: card.active && !Look.lite } }
                Text { anchors.centerIn: parent; text: card.host.wGlyph(card.host.wCond); font.family: Fonts.icons; font.pixelSize: 30; color: card.pp ? card.pp.inkContainer : "white" } }
            Column {
                anchors.left: wIc.right; anchors.leftMargin: 14; anchors.verticalCenter: parent.verticalCenter; spacing: 1
                width: parent.width - 80
                Text { text: card.host.wTemp !== "" ? card.host.wTemp : "--"; color: card.pp ? card.pp.fg : "white"; font.family: Fonts.main; font.pixelSize: 26; font.weight: Font.DemiBold }
                Text { width: parent.width; elide: Text.ElideRight; text: card.host.wCond !== "" ? card.host.wCond : Tr.t("No weather yet"); color: card.pp ? card.pp.fg : "white"; font.family: Fonts.main; font.pixelSize: 13 }
                Text { width: parent.width; elide: Text.ElideRight; visible: text !== ""; text: card.host.wPlace; color: card.pp ? card.pp.dim : "#aaa"; font.family: Fonts.main; font.pixelSize: 11 }
            }
        }
        // how much of the day has gone, as a wave
        readonly property real dayFrac: (now.getHours() * 60 + now.getMinutes()) / 1440
        Text { x: 22; y: 170; text: Tr.t("Day"); color: card.pp ? card.pp.dim : "#aaa"; font.family: Fonts.main; font.pixelSize: 12 }
        Text { x: 250 - width; y: 170; text: Math.round(today.dayFrac * 100) + "%"; color: card.pp ? card.pp.dim : "#aaa"; font.family: Fonts.numbers; font.pixelSize: 12 }
        WavyLine { x: 22; y: 190; width: 228; height: 20; value: today.dayFrac; moving: card.active
            color: card.pp ? card.pp.primary : "white"; track: card.pp ? card.pp.track : "#444" }

        // right: the month
        Item {
            id: cal
            x: 270; y: 0; width: 230; height: parent.height - 10
            property int off: 0
            Connections { target: card.host; function onInfoOpenChanged() { if (card.host.infoOpen) cal.off = 0 } }
            readonly property var first: new Date(today.now.getFullYear(), today.now.getMonth() + off, 1)
            readonly property int lead: (first.getDay() + 6) % 7          // Monday first
            readonly property int count: new Date(first.getFullYear(), first.getMonth() + 1, 0).getDate()
            Text { x: 4; y: 4; text: Tr.month(cal.first.getMonth()) + " " + cal.first.getFullYear()
                color: card.pp ? card.pp.fg : "white"; font.family: Fonts.main; font.pixelSize: 14; font.weight: Font.DemiBold }
            Row {
                anchors.right: parent.right; y: 0; spacing: 2
                IslandButton { palette: card.pp; width: 28; height: 28; icon: "chevron_left"; onHit: cal.off-- }
                IslandButton { palette: card.pp; width: 28; height: 28; icon: "chevron_right"; onHit: cal.off++ }
            }
            Grid {
                id: grid
                y: 34; columns: 7; columnSpacing: 0; rowSpacing: 0
                readonly property real cw: cal.width / 7
                Repeater {
                    model: Tr.week(true)
                    delegate: Text { width: grid.cw; height: 22; horizontalAlignment: Text.AlignHCenter; text: modelData
                        color: card.pp ? card.pp.dim : "#aaa"; font.family: Fonts.main; font.pixelSize: 11; font.weight: Font.Medium }
                }
                Repeater {
                    model: 42
                    delegate: Item {
                        readonly property int d: index - cal.lead + 1
                        readonly property bool inMonth: d >= 1 && d <= cal.count
                        readonly property bool isToday: inMonth && cal.off === 0 && d === today.now.getDate()
                        width: grid.cw; height: 27
                        visible: index < 35 || cal.lead + cal.count > 35
                        Blob { anchors.centerIn: parent; width: 26; height: 26; visible: parent.isToday; kind: Look.shape
                            color: card.pp ? card.pp.primary : "white" }
                        Text { anchors.centerIn: parent; visible: parent.inMonth; text: parent.d
                            color: parent.isToday ? (card.pp ? card.pp.inkPrimary : "black") : (card.pp ? card.pp.fg : "white")
                            font.family: Fonts.main; font.pixelSize: 12; font.weight: parent.isToday ? Font.Bold : Font.Normal }
                    }
                }
            }
        }
    }


    // ---------- about: your system and blvcksyxx shell (with updates) ----------
    Item {
        id: ab
        x: 0; y: 62; width: parent.width; height: parent.height - 62
        opacity: card.host.infoTab === "about" ? 1 : 0
        visible: opacity > 0.01
        Behavior on opacity { NumberAnimation { duration: 220 } }
        transform: Translate { x: card.host.infoTab === "about" ? 0 : 24; Behavior on x { NumberAnimation { duration: 320; easing.type: Easing.BezierSpline; easing.bezierCurve: Look.decel } } }
        // the system: its logo in your shape, its name
        Item {
            id: osIc
            x: 28; y: 8; width: 96; height: 96
            Blob { anchors.fill: parent; kind: Look.shape; color: card.pp ? card.pp.primary : "white"
                SlowSpin { turn: 360; period: 36000; running: ab.visible && !Look.lite } }
            Text { anchors.centerIn: parent; anchors.horizontalCenterOffset: 2
                text: card.host.bar && card.host.bar.logos[card.host.bar.logoKey] !== undefined ? String.fromCodePoint(card.host.bar.logos[card.host.bar.logoKey]) : String.fromCodePoint(0xF17C)
                font.family: Fonts.icons; font.pixelSize: 44; color: card.pp ? card.pp.inkPrimary : "black" }
        }
        Column {
            x: 142; y: 18; width: parent.width - 142 - 24; spacing: 3
            Text { text: Tr.t("Your system"); color: card.pp ? card.pp.primary : "#aaa"; font.family: Fonts.main; font.pixelSize: 12; font.weight: Font.DemiBold }
            Text { width: parent.width; elide: Text.ElideRight; text: card.host.osName; color: card.pp ? card.pp.fg : "white"; font.family: Fonts.main; font.pixelSize: 24; font.weight: Font.DemiBold }
            Text { width: parent.width; elide: Text.ElideRight; text: Tr.t("blvcksyxx shell") + (card.host.up.installed ? "  V" + card.host.up.installed : "")
                color: card.pp ? card.pp.dim : "#aaa"; font.family: Fonts.main; font.pixelSize: 13 }
        }
        // updates
        Rectangle {
            x: 24; y: 124; width: parent.width - 48; height: 104; radius: Look.sq ? 0 : (24)
            color: card.host.up.update ? (card.pp ? card.pp.container : "#333") : (card.pp ? card.pp.card : "#222")
            Behavior on color { ColorAnimation { duration: 260 } }
            Item { id: upIc; x: 18; anchors.verticalCenter: parent.verticalCenter; width: 48; height: 48
                Blob { id: upBlob; anchors.fill: parent; kind: card.host.up.update ? Look.shape : "circle"; color: card.pp ? (card.host.up.update ? card.pp.primary : card.pp.cardHi) : "#444"
                    RotationAnimator on rotation { from: 0; to: 360; duration: 2400; loops: Animation.Infinite; running: card.host.checking && ab.visible
                        onRunningChanged: if (running) upBlobSettle.stop(); else Qt.callLater(upBlobSettle.go) }
                    NumberAnimation { id: upBlobSettle; target: upBlob; property: "rotation"; to: 360; duration: 600; easing.type: Easing.OutCubic
                        function go() { const r = ((upBlob.rotation % 360) + 360) % 360; upBlob.rotation = r; from = r; restart() }
                        onFinished: upBlob.rotation = 0 } }
                MIcon { anchors.centerIn: parent; size: 22; filled: true; glyph: ""
                    name: card.host.checking ? "sync" : (card.host.up.update ? "system_update_alt" : "check_circle")
                    color: card.pp ? (card.host.up.update ? card.pp.inkPrimary : card.pp.fg) : "white" } }
            Column {
                anchors.left: upIc.right; anchors.leftMargin: 14; anchors.right: upBtn.left; anchors.rightMargin: 10
                anchors.verticalCenter: parent.verticalCenter; spacing: 2
                Text { width: parent.width; elide: Text.ElideRight
                    text: card.host.checking && !card.host.up.installed ? Tr.t("Looking for updates") : (card.host.up.update ? Tr.t("Update V") + card.host.up.latest + Tr.t(" is ready") : Tr.t("You are up to date"))
                    color: card.host.up.update ? (card.pp ? card.pp.inkContainer : "white") : (card.pp ? card.pp.fg : "white")
                    font.family: Fonts.main; font.pixelSize: 15; font.weight: Font.DemiBold }
                Text { width: parent.width; elide: Text.ElideRight; maximumLineCount: 2; wrapMode: Text.WordWrap
                    text: card.host.up.update && card.host.up.news && card.host.up.news.length > 0 ? card.host.up.news[0] : (card.host.checking ? Tr.t("Asking GitHub ...") : Tr.t("Checked ") + card.host.ago(card.host.up.checked))
                    color: card.pp ? card.pp.dim : "#aaa"; font.family: Fonts.main; font.pixelSize: 12 }
                // a wave while it looks
                WavyLine { visible: card.host.checking; width: parent.width; height: 14; value: 1; handle: false; moving: true; thick: 3
                    color: card.pp ? card.pp.primary : "white"; track: "transparent" }
            }
            Rectangle {
                id: upBtn
                anchors.right: parent.right; anchors.rightMargin: 16; anchors.verticalCenter: parent.verticalCenter
                width: ubt.implicitWidth + 36; height: 42; radius: Look.sq ? 0 : (ubm.pressed ? 14 : 21)
                Behavior on radius { NumberAnimation { duration: 200 } }
                color: card.host.up.update ? (card.pp ? card.pp.primary : "white") : (card.pp ? card.pp.cardHi : "#444")
                Text { id: ubt; anchors.centerIn: parent; text: card.host.up.update ? Tr.t("Update now") : Tr.t("Check")
                    color: card.host.up.update ? (card.pp ? card.pp.inkPrimary : "black") : (card.pp ? card.pp.fg : "white")
                    font.family: Fonts.main; font.pixelSize: 13; font.weight: Font.DemiBold }
                MouseArea { id: ubm; anchors.fill: parent; cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        if (card.host.up.update) { card.host.infoOpen = false; Quickshell.execDetached([Quickshell.env("HOME") + "/.local/bin/rice-update", "center"]) }
                        else card.host.checkUpdates()
                    } }
            }
        }
    }

    // ---------- system ----------
    Item {
        id: sys
        x: 0; y: 62; width: parent.width; height: parent.height - 62
        opacity: card.host.infoTab === "system" ? 1 : 0
        visible: opacity > 0.01
        Behavior on opacity { NumberAnimation { duration: 220 } }
        transform: Translate { x: card.host.infoTab === "system" ? 0 : 24; Behavior on x { NumberAnimation { duration: 320; easing.type: Easing.BezierSpline; easing.bezierCurve: Look.decel } } }
        Row {
            anchors.horizontalCenter: parent.horizontalCenter; y: 6
            spacing: 26
            IslandRing { palette: card.pp; label: "CPU"; value: card.host.st.cpu ? card.host.st.cpu.usage / 100 : 0; temp: card.host.st.cpu ? card.host.st.cpu.temp : null }
            IslandRing { palette: card.pp; label: "GPU"; value: card.host.st.gpu && card.host.st.gpu.usage !== null ? card.host.st.gpu.usage / 100 : 0; temp: card.host.st.gpu ? card.host.st.gpu.temp : null
                none: !card.host.st.gpu || card.host.st.gpu.usage === null }
            IslandRing { palette: card.pp; label: "RAM"; value: card.host.st.mem ? card.host.st.mem.pct / 100 : 0
                sub: card.host.st.mem ? card.host.gb(card.host.st.mem.used) + " / " + card.host.gb(card.host.st.mem.total) : "" }
        }
        // the disk, as a wave
        readonly property var disk: card.host.disk0
        Text { x: 32; y: 166; text: Tr.t("Disk  ") + (sys.disk ? sys.disk.mount : "/"); color: card.pp ? card.pp.dim : "#aaa"; font.family: Fonts.main; font.pixelSize: 12 }
        Text { x: parent.width - 32 - width; y: 166; text: sys.disk ? card.host.gb(sys.disk.used) + " / " + card.host.gb(sys.disk.total) : ""
            color: card.pp ? card.pp.dim : "#aaa"; font.family: Fonts.numbers; font.pixelSize: 12 }
        WavyLine { x: 32; y: 186; width: parent.width - 64; height: 20; value: sys.disk ? sys.disk.pct / 100 : 0; moving: false
            color: card.pp ? card.pp.primary : "white"; track: card.pp ? card.pp.track : "#444" }
        Text { x: 32; y: 216; text: card.host.st.uptime ? Tr.t("Up ") + card.host.upText(card.host.st.uptime) : ""; color: card.pp ? card.pp.dim : "#aaa"; font.family: Fonts.main; font.pixelSize: 11 }
    }
}
