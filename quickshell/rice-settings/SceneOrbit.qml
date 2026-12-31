import QtQuick
import QtQuick.Shapes

// "Orbit": the time stands in a sun of your shape; round it three planets: one goes round in a minute, one in an hour, one in twelve
// hours. The password view: the sun is your picture, and the letters are moons close to it (Scene.qml).
Item {
    id: o
    property Item s: null
    readonly property real sunR: s.height * 0.118
    readonly property var radii: [0.2, 0.278, 0.362]
    readonly property var turn: [(s.day % 60) / 60, (s.day % 3600) / 3600, (s.day % 43200) / 43200]
    readonly property real cx: s.mix(s.width / 2, s.ax, s.q)
    readonly property real cy: s.mix(s.height * 0.465, s.ay, s.q)
    SceneBack { s: o.s; dark: 0.6 }
    // stars that turn very slowly
    Item {
        x: s.width / 2; y: s.height * 0.465; rotation: s.tm * 0.25; opacity: s.part(0, 0.5) * (1 - s.gone)
        Repeater {
            model: s.mini ? 40 : 130
            delegate: Rectangle {
                required property int index
                // (spread by the golden angle: even, and not in rows)
                readonly property real r: Math.sqrt((index + 0.5) / (s.mini ? 40 : 130)) * s.width * 0.58
                readonly property real an: index * 2.39996 + 0.4 * Math.sin(index * 7.3)
                width: Math.max(1, s.k * (1.6 + 2.6 * Math.abs(Math.sin(index * 12.9)))); height: width; radius: width / 2
                x: Math.cos(an) * r; y: Math.sin(an) * r; color: "white"; opacity: 0.2 + 0.55 * Math.abs(Math.sin(index * 78.2))
            }
        }
    }
    Item {
        id: sys
        x: o.cx; y: o.cy; width: 0; height: 0
        scale: s.mix(1, s.ar * 1.22 / o.sunR, s.q) * (0.55 + 0.45 * s.part(0, 0.75))
        opacity: 1 - s.gone
        // the light of the sun
        Shape {
            x: -s.height / 2; y: -s.height / 2; opacity: s.part(0, 0.5)
            ShapePath { strokeWidth: -1; strokeColor: "transparent"
                fillGradient: RadialGradient { centerX: s.height / 2; centerY: s.height / 2; focalX: centerX; focalY: centerY; centerRadius: s.height * 0.42
                    GradientStop { position: 0; color: s.alpha(s.tone, 0.5) } GradientStop { position: 0.42; color: s.alpha(s.tone, 0.14) } GradientStop { position: 1; color: s.alpha(s.tone, 0) } }
                PathAngleArc { centerX: s.height / 2; centerY: s.height / 2; radiusX: s.height * 0.42; radiusY: s.height * 0.42; startAngle: 0; sweepAngle: 360 } }
        }
        Repeater {
            model: 3
            delegate: Item {
                id: ring
                required property int index
                readonly property real r: o.radii[index] * s.height * (0.7 + 0.3 * s.part(0.1 + index * 0.1, 0.8 + index * 0.07)) * (1 + (0.35 + 0.3 * index) * s.gone) * s.mix(1, [0.84, 1.9, 1.95][index], s.q)
                readonly property real an: (o.turn[index] * s.part(0.1 + index * 0.1, 0.95)) * 2 * Math.PI - Math.PI / 2
                readonly property real d: s.px([26, 40, 62][index] * (s.mini ? 1.5 : 1))
                opacity: s.part(0.1 + index * 0.1, 0.6 + index * 0.1) * (index ? 1 - 0.55 * s.q : 1)      // (the password view: the outer two go round the words, not through them)
                Rectangle { x: -ring.r; y: -ring.r; width: 2 * ring.r; height: width; radius: s.sq ? 0 : ring.r; color: "transparent"; border.width: Math.max(1, 1.6 * s.k); border.color: s.alpha(s.fg, 0.2); antialiasing: true; visible: !s.sq }
                Shape {
                    preferredRendererType: Shape.CurveRenderer
                    ShapePath { strokeWidth: s.px(s.mini ? 9 : 5); strokeColor: s.alpha(s.tone, 0.85); fillColor: "transparent"; capStyle: ShapePath.RoundCap
                        PathAngleArc { centerX: 0; centerY: 0; radiusX: ring.r; radiusY: ring.r; startAngle: -90; sweepAngle: (ring.an + Math.PI / 2) * 180 / Math.PI } }
                }
                Item {
                    x: Math.cos(ring.an) * ring.r; y: Math.sin(ring.an) * ring.r
                    // half a ring behind, half in front
                    component Half: Item { property bool front: false; readonly property real d: ring.d * 2.1; x: -d / 2; y: front ? 0 : -d * 0.17; width: d; height: d * 0.17; clip: true
                        Rectangle { y: (parent.front ? 0 : parent.height) - parent.d / 2; width: parent.d; height: parent.d; radius: parent.d / 2; color: "transparent"; border.width: parent.d * 0.1; border.color: s.dim; antialiasing: true
                            transform: Scale { origin.y: width / 2; yScale: 0.33 } } }
                    Item { rotation: -18; visible: ring.index === 2; Half { } }
                    Rectangle { x: -ring.d / 2; y: -ring.d / 2; width: ring.d; height: width; radius: width / 2; antialiasing: true; rotation: ring.an * 180 / Math.PI + 180
                        gradient: Gradient { orientation: Gradient.Horizontal
                            GradientStop { position: 0.1; color: ["#30343c", Qt.darker(s.tone, 4), Qt.darker(s.container, 1.9)][ring.index] }
                            GradientStop { position: 0.68; color: ["#ffffff", s.tone, s.inkContainer][ring.index] } } }
                    Item { rotation: -18; visible: ring.index === 2; Half { front: true } }
                    // a moon for the minutes
                    Rectangle { visible: ring.index === 1; readonly property real m: s.tm * 0.9; width: ring.d * 0.32; height: width; radius: width / 2; color: "#e6e8ee"; x: Math.cos(m) * ring.d * 0.95 - width / 2; y: Math.sin(m) * ring.d * 0.95 - height / 2 }
                }
            }
        }
        // the letters: moons
        Repeater {
            model: Math.min(24, s.typed)
            delegate: Rectangle {
                required property int index
                property real p: 0
                Component.onCompleted: p = 1
                Behavior on p { NumberAnimation { duration: 700; easing.type: Easing.OutBack; easing.overshoot: 1.8 } }
                property real an: index * 2 * Math.PI / Math.max(6, s.typed)
                Behavior on an { NumberAnimation { duration: 420; easing.type: Easing.OutCubic } }
                readonly property real w: an + s.tm * 0.9
                readonly property real r: o.sunR * (2.6 - 1.24 * p)
                width: s.px(17) * p; height: width; radius: s.sq ? 0 : width / 2; color: index % 2 ? "#ffffff" : s.tone
                x: Math.cos(w) * r - width / 2; y: Math.sin(w) * r - height / 2
            }
        }
        Item {
            scale: 0.5 + 0.5 * s.part(0, 0.6)
            Blob { x: -o.sunR; y: -o.sunR; width: 2 * o.sunR; height: width; kind: s.shape; color: s.tone; rotation: s.tm * 5; Behavior on color { ColorAnimation { duration: 220 } } }
            Column {
                anchors.centerIn: parent; spacing: -s.height * 0.028; opacity: Math.max(0, 1 - s.q * 2)
                SRoll { anchors.horizontalCenter: parent.horizontalCenter; text: s.hh; size: s.height * 0.094; tight: 1.06; color: s.inkPrimary; family: s.num; weight: Font.Black }
                SRoll { anchors.horizontalCenter: parent.horizontalCenter; text: s.mm; size: s.height * 0.094; tight: 1.06; color: s.alpha(s.inkPrimary, 0.72); family: s.num; weight: Font.Black }
            }
        }
    }
    Text {
        visible: !s.mini; x: (s.width - width) / 2; y: s.px(36); text: s.dateText; color: s.fg; opacity: 0.9 * s.part(0.4, 0.95) * (1 - s.q) * (1 - s.gone)
        font.family: s.font; font.pixelSize: s.px(25); font.weight: Font.DemiBold
    }
}
