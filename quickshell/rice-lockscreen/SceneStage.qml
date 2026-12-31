import QtQuick

// "Stage": what plays, big: the cover in a shape that turns, a wavy ring for how far the song is, its words, the buttons. Without
// music your wallpaper takes the place of the cover (Scene.qml).
Item {
    id: g
    property Item s: null
    readonly property string cover: s.hasMusic && s.art !== "" ? s.art : s.wall
    SceneBack { s: g.s; dark: 0.5; src: g.cover }
    // the sound, along the bottom
    Row {
        id: viz
        visible: s.bands.length > 0; anchors.bottom: parent.bottom; anchors.horizontalCenter: parent.horizontalCenter; spacing: s.width / 48 * 0.32; opacity: 0.6 * (1 - s.q) * (1 - s.gone)
        Repeater { model: viz.visible ? 48 : 0
            delegate: Rectangle { required property int index; readonly property real v: (s.bands[Math.floor((index < 24 ? 23 - index : index - 24) * s.bands.length / 24)] || 0) / 100
                width: s.width / 48 * 0.68; height: s.px(6) + v * s.height * 0.2; anchors.bottom: parent.bottom; radius: s.sq ? 0 : width / 2; color: s.primary; opacity: 0.35 + 0.65 * v
                Behavior on height { NumberAnimation { duration: 70 } } } }
    }
    Item {
        id: disc
        readonly property real w: s.height * (s.mini ? 0.66 : 0.52)
        x: s.width * 0.28 - w / 2; y: s.height * 0.47 - w / 2; width: w; height: w
        scale: (0.6 + 0.4 * s.part(0, 0.8)) * (1 + 0.05 * s.gone); opacity: s.part(0, 0.5) * (1 - s.gone)
        // how far the song is: a wave that goes round, and the rest as a line
        Canvas {
            id: ring
            anchors.centerIn: parent; width: parent.w * 1.24; height: width
            readonly property real f: s.hasMusic ? Math.round(s.frac * 400) / 400 : 1
            onFChanged: requestPaint()
            onWidthChanged: requestPaint()
            Connections { target: s; function onPrimaryChanged() { ring.requestPaint() } }
            onPaint: {
                const c = getContext("2d"), R = width / 2 - s.px(12), m = width / 2, end = f * Math.PI * 2, amp = s.px(6)
                c.reset(); c.lineCap = "round"; c.lineWidth = Math.max(1.2, 7 * s.k)
                if (f < 0.995) { c.strokeStyle = s.alpha(s.fg, 0.2); c.beginPath(); c.arc(m, m, R, end - Math.PI / 2 + 0.05, Math.PI * 1.5 - 0.05); c.stroke() }
                c.strokeStyle = s.primary; c.beginPath()
                for (let i = 0, n = Math.max(2, Math.round(360 * f)); i <= n; i++) { const a = end * i / n, r = R + amp * Math.sin(a * 36) * Math.min(1, a * 8, (end - a) * 8 + 0.0); const x = m + Math.cos(a - Math.PI / 2) * r, y = m + Math.sin(a - Math.PI / 2) * r; if (i) c.lineTo(x, y); else c.moveTo(x, y) }
                c.stroke()
            }
        }
        SPic { id: cov; anchors.fill: parent; kind: s.shape; src: g.cover; empty: s.container
            property real an: 0
            rotation: s.playing ? s.tm * 5 : 0 }
        Behavior on scale { enabled: s.t >= 1 && s.gone === 0; NumberAnimation { duration: 600; easing.type: Easing.OutBack } }
    }
    Column {
        id: info
        x: s.width * (s.mini ? 0.56 : 0.52) + (1 - s.part(0.15, 0.95)) * 90 * s.k + 120 * s.k * s.q; width: s.width * 0.42; spacing: s.px(8)
        y: s.height * 0.47 - height / 2
        opacity: s.part(0.15, 0.8) * Math.max(0, 1 - s.q * 1.7) * (1 - s.gone); visible: opacity > 0
        Row { spacing: s.px(8)
            SRoll { text: s.hh; size: s.height * (s.mini ? 0.26 : 0.17); color: s.primary; family: s.num; weight: Font.Black; tight: 1.05 }
            SRoll { text: s.mm; size: s.height * (s.mini ? 0.26 : 0.17); color: s.fg; family: s.num; weight: Font.Black; tight: 1.05 } }
        Text { visible: !s.mini; text: s.dateText; color: s.dim; font.family: s.font; font.pixelSize: s.px(24); font.weight: Font.Medium }
        Rectangle { visible: s.mini; width: s.width * 0.3; height: s.px(34); radius: height / 2; color: s.fg; opacity: 0.8 }
        Rectangle { visible: s.mini; width: s.width * 0.2; height: s.px(26); radius: height / 2; color: s.fg; opacity: 0.4 }
        Item { width: 1; height: s.px(18); visible: !s.mini }
        Text { visible: s.hasMusic && !s.mini; width: parent.width; elide: Text.ElideRight; text: s.title; color: s.fg; font.family: s.font; font.pixelSize: s.px(46); font.weight: Font.Bold }
        Text { visible: s.hasMusic && !s.mini; width: parent.width; elide: Text.ElideRight; text: s.artist; color: s.dim; font.family: s.font; font.pixelSize: s.px(26) }
        Row {
            visible: s.hasMusic && !s.mini && s.mode !== "away"; topPadding: s.px(20); spacing: s.px(12)
            Repeater { model: ["prev", "toggle", "next"]
                delegate: Rectangle {
                    id: b
                    required property string modelData
                    readonly property bool main: modelData === "toggle"
                    height: s.px(72); width: s.px(main ? 124 : 72); color: main ? s.primary : s.alpha(s.surface, bm.containsMouse ? 0.8 : 0.55)
                    radius: s.sq ? 0 : (bm.pressed ? s.px(16) : main && s.playing ? s.px(24) : height / 2)
                    Behavior on radius { NumberAnimation { duration: 320; easing.type: Easing.OutBack } }
                    Behavior on color { ColorAnimation { duration: 160 } }
                    SGlyph { anchors.centerIn: parent; width: s.px(34); height: width; kind: b.main ? (s.playing ? "pause" : "play") : b.modelData; color: b.main ? s.inkPrimary : s.fg }
                    MouseArea { id: bm; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: s.act(b.modelData) }
                } }
        }
        // the words of the song: the line that is sung, and the next one
        Item {
            visible: !s.mini && s.hasMusic && (s.words !== "" || s.words2 !== ""); width: parent.width; height: s.px(150)
            property real p: 1
            id: ly
            Connections { target: s; function onWordsChanged() { ly.p = 0; lyA.restart() } }
            NumberAnimation { id: lyA; target: ly; property: "p"; from: 0; to: 1; duration: 460; easing.type: Easing.OutCubic }
            Text { y: s.px(30) + (1 - ly.p) * 26 * s.k; width: parent.width; wrapMode: Text.WordWrap; maximumLineCount: 2; elide: Text.ElideRight; text: s.words; opacity: ly.p; color: s.primary; font.family: s.font; font.pixelSize: s.px(30); font.weight: Font.DemiBold }
            Text { y: s.px(112) + (1 - ly.p) * 26 * s.k; width: parent.width; elide: Text.ElideRight; text: s.words2; opacity: 0.5 * ly.p; color: s.fg; font.family: s.font; font.pixelSize: s.px(24) }
        }
    }
}
