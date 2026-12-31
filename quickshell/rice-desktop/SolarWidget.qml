import QtQuick
import "solar.js" as Sol

// The planets where they are today, with the Sun in the current shape. Point
// at one: its name and how far it is. A click runs a year ahead and comes back. It is drawn anew twice an hour, else it stands still.
Item {
    id: so
    property var pal: null
    property real bg: 1
    property bool running: true
    property var now: new Date()
    Timer { interval: 1800000; running: so.running; repeat: true; onTriggered: so.now = new Date() }
    onRunningChanged: if (running) now = new Date(); else { yearA.stop(); ahead = 0 }
    property real ahead: 0                       // days
    readonly property real ms: now.getTime() + ahead * 86400000
    readonly property bool trip: yearA.running
    SequentialAnimation {
        id: yearA
        NumberAnimation { target: so; property: "ahead"; from: 0; to: 365.25; duration: 9000; easing.type: Easing.InOutSine }
        PauseAnimation { duration: 500 }
        NumberAnimation { target: so; property: "ahead"; to: 0; duration: 2200; easing.type: Easing.InOutCubic }
    }
    readonly property color ink: pal ? pal.fg : "white"
    readonly property color dim: pal ? pal.fg2 : "#ccc"
    // [size, light side, dark side]
    readonly property var looks: [[6.5, "#d9c7b0", "#6b5a4a"], [10, "#fbe3b0", "#a5722f"], [10.5, "#8fd0ff", "#1d4f9c"], [8, "#ff9d72", "#8c2f1a"], [21, "#f3d3a8", "#8f5a35"], [17, "#f6e0ae", "#94713a"], [13.5, "#c4f1f1", "#3f8f9f"], [13, "#8fb0ff", "#2742a8"]]
    readonly property var names: [Tr.t("Mercury"), Tr.t("Venus"), Tr.t("Earth"), Tr.t("Mars"), Tr.t("Jupiter"), Tr.t("Saturn"), Tr.t("Uranus"), Tr.t("Neptune")]
    readonly property real mid: width / 2
    // evenly spread, not to scale: to scale, the inner four would be one dot
    function orbit(i) { return [27, 41, 57, 73, 93, 114, 132, 149][i] * width / 320 }
    property int hot: -1
    // half a ring, seen from the side (a circle pressed flat)
    component Ring: Item {
        id: rg
        property bool front: false
        property real d: 40
        readonly property real h: d * 0.19
        width: 0; height: 0
        Item { x: -rg.d / 2; y: rg.front ? 0 : -rg.h; width: rg.d; height: rg.h; clip: true
            Rectangle { y: (rg.front ? 0 : rg.h) - rg.d / 2; width: rg.d; height: rg.d; radius: rg.d / 2; antialiasing: true; color: "transparent"; border.width: rg.d * 0.12; border.color: "#d8bf8c"
                transform: Scale { origin.y: rg.d / 2; yScale: 0.36 } } }
    }
    Card { anchors.fill: parent; k: so.bg; pal: so.pal }

    Item {
        id: sky
        width: parent.width; height: width
        Repeater { model: 8
            delegate: Rectangle { required property int index; readonly property real r: so.orbit(index); x: so.mid - r; y: so.mid - r; width: 2 * r; height: width; radius: r; antialiasing: true
                color: "transparent"; border.width: so.hot === index ? 1.6 : 1; border.color: Qt.alpha(so.hot === index && so.pal ? so.pal.primary : so.ink, so.hot === index ? 0.9 : 0.16) } }
        // the Sun
        Repeater { model: 4; delegate: Rectangle { required property int index; anchors.centerIn: parent; width: so.width * (0.105 + 0.030 * index); height: width; radius: width / 2; color: Qt.alpha(so.pal ? so.pal.primary : "#ffd27a", 0.11) } }
        Blob { anchors.centerIn: parent; width: so.width * 0.115; height: width; kind: Look.shape; color: so.pal ? so.pal.primary : "#ffd27a"
            SlowSpin { turn: 360; period: 90000; running: so.running && !Look.covered } }

        Repeater {
            model: 8
            delegate: Item {
                id: pl
                required property int index
                readonly property var where: Sol.at(index, so.ms)
                readonly property real a: where[0] * Math.PI / 180
                readonly property var look: so.looks[index]
                readonly property real s: look[0] * so.width / 320
                x: so.mid + Math.cos(a) * so.orbit(index); y: so.mid - Math.sin(a) * so.orbit(index)
                z: so.hot === index ? 3 : 1
                scale: so.hot === index ? 1.45 : 1; Behavior on scale { NumberAnimation { duration: 240; easing.type: Easing.OutBack } }
                // Saturn's rings, behind it and in front of it
                Loader { active: pl.index === 5; rotation: -20; sourceComponent: Ring { d: pl.s * 2.35 } }
                // the ball: its light side looks at the Sun
                Rectangle { x: -pl.s / 2; y: -pl.s / 2; width: pl.s; height: pl.s; radius: width / 2; antialiasing: true; rotation: 180 - pl.where[0]
                    gradient: Gradient { orientation: Gradient.Horizontal; GradientStop { position: 0.12; color: pl.look[2] } GradientStop { position: 0.62; color: pl.look[1] } } }
                Loader { active: pl.index === 5; rotation: -20; sourceComponent: Ring { d: pl.s * 2.35; front: true } }
                // the Moon
                Loader { active: pl.index === 2
                    sourceComponent: Rectangle { readonly property real m: Sol.moon(so.ms) * Math.PI / 180; readonly property real d: pl.s * 0.98; width: pl.s * 0.36; height: width; radius: width / 2; color: "#d5d8e0"; antialiasing: true
                        x: Math.cos(m) * d - width / 2; y: -Math.sin(m) * d - height / 2 } }
            }
        }
        MouseArea {
            anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
            // the planet under the pointer, or the one whose way it is on
            onPositionChanged: function(m) {
                let best = -1, d = 18
                for (let i = 0; i < 8; i++) { const a = Sol.at(i, so.ms)[0] * Math.PI / 180, x = so.mid + Math.cos(a) * so.orbit(i), y = so.mid - Math.sin(a) * so.orbit(i), k = Math.hypot(m.x - x, m.y - y); if (k < d) { d = k; best = i } }
                if (best < 0) { const r = Math.hypot(m.x - so.mid, m.y - so.mid); let e = 6; for (let i = 0; i < 8; i++) if (Math.abs(r - so.orbit(i)) < e) { e = Math.abs(r - so.orbit(i)); best = i } }
                so.hot = best
            }
            onExited: so.hot = -1
            onClicked: { if (so.trip) { yearA.stop(); backA.restart() } else yearA.restart(); Sfx.play("click") }
        }
        NumberAnimation { id: backA; target: so; property: "ahead"; to: 0; duration: 700; easing.type: Easing.InOutCubic }
    }
    // the day it shows, or the planet you point at
    Column {
        anchors.horizontalCenter: parent.horizontalCenter; y: so.width - 2; width: parent.width - 30; spacing: 0
        T { width: parent.width; horizontalAlignment: Text.AlignHCenter; elide: Text.ElideRight; font.pixelSize: 15; font.weight: Font.Bold; color: so.pal ? so.pal.fg : "white"
            text: so.hot >= 0 && !so.trip ? so.names[so.hot] : (function() { const d = new Date(so.ms); return d.getDate() + " " + Tr.month(d.getMonth(), true) + (so.ahead > 0.5 ? " " + d.getFullYear() : "") })() }
        T { width: parent.width; horizontalAlignment: Text.AlignHCenter; elide: Text.ElideRight; font.pixelSize: 12; color: so.dim
            text: so.hot >= 0 && !so.trip ? Tr.t("%1 million km from the Sun").replace("%1", Math.round(Sol.at(so.hot, so.ms)[1] * 149.5979)) : so.trip ? Tr.t("A year goes by") : Tr.t("The planets today") }
    }
}
