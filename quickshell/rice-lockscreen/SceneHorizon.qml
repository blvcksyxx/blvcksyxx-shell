import QtQuick

// "Horizon": a black hole over your wallpaper that bends its light (horizon.frag), the time under it. The password view: it moves
// aside, and every letter you type falls in (Scene.qml).
Item {
    id: h
    property Item s: null
    readonly property real mx: s.mix(0.5, 0.72, s.q)
    readonly property real my: s.mix(0.385, 0.43, s.q)
    property real pulse: 0
    SequentialAnimation { id: gulp; NumberAnimation { target: h; property: "pulse"; to: 1; duration: 90 } NumberAnimation { target: h; property: "pulse"; to: 0; duration: 700; easing.type: Easing.OutCubic } }
    Item { id: pic; anchors.fill: parent; visible: false; layer.enabled: true; layer.smooth: true
        Image { id: im; anchors.fill: parent; source: s.wall; fillMode: Image.PreserveAspectCrop; asynchronous: true; cache: s.mini; sourceSize.width: s.mini ? 480 : Math.round(Math.min(2560, s.width * 1.1)) } }
    // (no shader, for example a login screen without a graphics card: the wallpaper stays)
    Image { anchors.fill: parent; visible: fx.status === ShaderEffect.Error; source: visible ? s.wall : ""; fillMode: Image.PreserveAspectCrop; opacity: 0.6 }
    ShaderEffect {
        id: fx
        anchors.fill: parent
        fragmentShader: Qt.resolvedUrl("horizon.frag.qsb")
        property var source: pic
        property real t: s.tm
        property real asp: width / Math.max(1, height)
        // out: it closes, and the desktop is there again
        property real size: Math.max(0.001, s.part(0.05, 0.85) * (s.mini ? 1.25 : 1) * (1 + 0.1 * h.pulse) * (1 - s.gone))
        property real pulse: Math.max(h.pulse, s.phase === "checking" ? 0.5 + 0.5 * Math.sin(s.tm * 2) : 0)
        property real dim: s.mix(s.mix(1, 0.6, s.part(0, 0.7)), 1, s.gone)
        property real pic: im.status === Image.Ready ? 1 : 0
        property point mid: Qt.point(h.mx, h.my)
        property color glow: s.tone
        Behavior on glow { ColorAnimation { duration: 240 } }
        property color base: Qt.darker(s.container, 1.8)
    }
    Rectangle { anchors.fill: parent; opacity: 0.75 * s.q * (1 - s.gone); gradient: Gradient { orientation: Gradient.Horizontal; GradientStop { position: 0; color: Qt.rgba(0, 0, 0, 0.8) } GradientStop { position: 0.55; color: "transparent" } } }
    // the letters on their way in: from the field, round it, and gone
    Repeater {
        model: s.typed
        delegate: Blob {
            id: l
            required property int index
            property real p: 0
            NumberAnimation on p { running: true; from: 0; to: 1; duration: 1050; easing.type: Easing.InQuad; onFinished: gulp.restart() }
            visible: p < 1; kind: ["cookie6", "clover", "verysunny", "pentagon", "heart", "flower"][index % 6]; color: index % 2 ? "#ffffff" : s.tone
            readonly property real x0: s.ax - h.mx * s.width
            readonly property real y0: s.ay + s.ar * 2.3 - h.my * s.height
            readonly property real r: Math.hypot(x0, y0) * (1 - p)
            readonly property real an: Math.atan2(y0, x0) + 3.6 * p * p
            width: s.px(30) * (1 - 0.75 * p); height: width; rotation: p * 500
            x: h.mx * s.width + Math.cos(an) * r - width / 2; y: h.my * s.height + Math.sin(an) * r * (1 - 0.35 * p) - height / 2
            opacity: Math.min(1, p * 6)
        }
    }
    Column {
        x: h.mx * s.width - width / 2; y: s.height * (h.my + (s.mini ? 0.2 : 0.235)) + (1 - s.part(0.35, 1)) * 40 * s.k
        opacity: s.part(0.35, 1) * (1 - s.gone); spacing: s.px(4)
        Row {
            anchors.horizontalCenter: parent.horizontalCenter; spacing: s.px(22)
            SRoll { text: s.hh; size: s.height * (s.mini ? 0.22 : 0.155); gap: s.px(6); color: s.fg; family: s.num; weight: s.mini ? Font.Normal : Font.Light }
            Rectangle { width: s.px(5); height: s.height * 0.085; radius: width / 2; color: s.tone; anchors.verticalCenter: parent.verticalCenter }
            SRoll { text: s.mm; size: s.height * (s.mini ? 0.22 : 0.155); gap: s.px(6); color: s.fg; family: s.num; weight: s.mini ? Font.Normal : Font.Light }
        }
        Text { visible: !s.mini; anchors.horizontalCenter: parent.horizontalCenter; text: s.dateText; color: s.fg; opacity: 0.8; font.family: s.font; font.pixelSize: s.px(24); font.weight: Font.Medium }
    }
}
