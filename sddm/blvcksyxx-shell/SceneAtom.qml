import QtQuick
import QtQuick.Shapes

// "Atom": the time is the nucleus, three electrons run round it on tilted orbits, in front of it and behind it. The outer ring fills
// up with the seconds. The password view: the atom shrinks round your picture, and every letter is one more electron (Scene.qml).
Item {
    id: a
    property Item s: null
    readonly property real rx: s.height * 0.36
    readonly property real ry: rx * 0.36
    readonly property real cx: s.mix(s.width / 2, s.ax, s.q)
    readonly property real cy: s.mix(s.height * 0.43, s.ay, s.q)
    SceneBack { s: a.s; dark: 0.44 }

    // a soft light in the middle
    Shape {
        id: glow
        x: a.cx - w / 2; y: a.cy - w / 2; width: w; height: w
        readonly property real w: s.height * s.mix(1.15, 0.62, s.q)
        opacity: s.part(0, 0.6) * (1 - s.gone) * (0.85 + 0.15 * Math.sin(s.tm * 1.4))
        ShapePath { strokeWidth: -1; strokeColor: "transparent"
            fillGradient: RadialGradient { centerX: s.height * 0.5; centerY: s.height * 0.5; focalX: centerX; focalY: centerY; centerRadius: s.height * 0.5
                GradientStop { position: 0; color: s.alpha(s.tone, 0.34) } GradientStop { position: 0.5; color: s.alpha(s.tone, 0.09) } GradientStop { position: 1; color: s.alpha(s.tone, 0) } }
            PathAngleArc { centerX: s.height * 0.5; centerY: s.height * 0.5; radiusX: s.height * 0.5; radiusY: s.height * 0.5; startAngle: 0; sweepAngle: 360 } }
        transform: Scale { xScale: glow.w / s.height; yScale: glow.w / s.height }
    }

    Item {
        id: at
        x: a.cx; y: a.cy; width: 0; height: 0
        readonly property real small: s.ar * 1.85 / a.rx
        // wrong: it trembles; out: it flies apart
        scale: s.mix(1, small, s.q) * (0.6 + 0.4 * s.part(0, 0.7)) * (1 + 1.9 * s.gone)
        opacity: 1 - s.gone
        rotation: s.phase === "wrong" ? 7 * Math.sin(s.tm * 40) : 0
        readonly property real lean: s.tm * 1.6
        // the seconds
        Repeater {
            model: s.mini ? 0 : 60
            delegate: Rectangle {
                required property int index
                readonly property real an: index * Math.PI / 30 - Math.PI / 2
                readonly property bool on: index <= s.sec
                readonly property real r: a.rx * 1.13
                width: s.px(index % 5 === 0 ? 7 : 4.5) * (index === s.sec ? 1.7 : 1); height: width; radius: s.sq ? 0 : width / 2
                x: Math.cos(an) * r - width / 2; y: Math.sin(an) * r - height / 2
                color: on ? s.tone : s.fg; opacity: (on ? 0.95 : 0.2) * s.part(0.2 + index * 0.006, 0.6 + index * 0.006) * (1 - s.q)
                Behavior on opacity { enabled: s.t >= 1; NumberAnimation { duration: 400 } }
                Behavior on width { NumberAnimation { duration: 260; easing.type: Easing.OutBack } }
            }
        }
        // the orbits: the back half under the time, the front half over it
        Repeater {
            model: 6
            delegate: Item {
                id: orb
                required property int index
                readonly property int n: index % 3
                readonly property bool front: index > 2
                z: front ? 6 : 1
                rotation: n * 60 + 90 + at.lean
                Shape {
                    preferredRendererType: Shape.CurveRenderer
                    ShapePath { strokeWidth: s.px(s.mini ? 9 : 5) * (1 + 1.5 * s.q); strokeColor: s.alpha(s.tone, orb.front ? 0.72 : 0.4); fillColor: "transparent"; capStyle: ShapePath.FlatCap
                        Behavior on strokeColor { ColorAnimation { duration: 220 } }
                        PathAngleArc { centerX: 0; centerY: 0; radiusX: a.rx; radiusY: a.ry; startAngle: orb.front ? 0 : 180; sweepAngle: 180 * s.part(0.1 + orb.n * 0.1, 0.7 + orb.n * 0.1) } }
                }
            }
        }
        // the electrons and their tails; then one more for every letter
        Repeater {
            model: 3 * 12
            delegate: Rectangle {
                required property int index
                readonly property int n: Math.floor(index / 12)
                readonly property int i: index % 12
                readonly property real an: s.tm * (1.35 + n * 0.17) + n * 2.1 - i * 0.06
                readonly property real tilt: (n * 60 + 90 + at.lean) * Math.PI / 180
                readonly property real ex: Math.cos(an) * a.rx
                readonly property real ey: Math.sin(an) * a.ry
                width: s.px(s.mini ? 46 : 30) * (0.85 + 0.25 * Math.sin(an)) * (i === 0 ? 1 : 0.78 - i * 0.055); height: width; radius: s.sq ? 0 : width / 2
                x: Math.cos(tilt) * ex - Math.sin(tilt) * ey - width / 2; y: Math.sin(tilt) * ex + Math.cos(tilt) * ey - height / 2
                z: Math.sin(an) > 0 ? 7 : 2
                color: i === 0 ? "#ffffff" : s.tone
                opacity: (i === 0 ? 1 : 0.46 * (1 - i / 12)) * s.part(0.45, 0.9)
            }
        }
        Repeater {
            model: Math.min(27, s.typed)
            delegate: Rectangle {
                id: more
                required property int index
                property real p: 0
                Component.onCompleted: p = 1
                Behavior on p { NumberAnimation { duration: 620; easing.type: Easing.OutBack; easing.overshoot: 2.4 } }
                readonly property int n: index % 3
                readonly property real an: s.tm * (1.35 + n * 0.17) + n * 2.1 + 0.62 * (1 + Math.floor(index / 3))
                readonly property real tilt: (n * 60 + 90 + at.lean) * Math.PI / 180
                readonly property real ex: Math.cos(an) * a.rx * (2.2 - 1.2 * p)
                readonly property real ey: Math.sin(an) * a.ry * (2.2 - 1.2 * p)
                width: s.px(38) * p; height: width; radius: s.sq ? 0 : width / 2
                x: Math.cos(tilt) * ex - Math.sin(tilt) * ey - width / 2; y: Math.sin(tilt) * ex + Math.cos(tilt) * ey - height / 2
                z: Math.sin(an) > 0 ? 7 : 2
                color: index % 2 === 0 ? s.tone : "#ffffff"; opacity: Math.min(1, p)
            }
        }
    }
    // the time
    Item {
        x: a.cx; y: a.cy; z: 4; width: 0; height: 0
        opacity: s.part(0.15, 0.7) * Math.max(0, 1 - s.q * 1.8) * (1 - s.gone)
        scale: (0.8 + 0.2 * s.part(0.15, 0.8)) * (1 - 0.5 * s.q)
        Column {
            anchors.centerIn: parent; spacing: -s.px(18)
            Row {
                anchors.horizontalCenter: parent.horizontalCenter; spacing: s.px(16)
                SRoll { text: s.hh; size: s.height * (s.mini ? 0.24 : 0.2); color: s.fg; family: s.num; weight: Font.Black }
                Column { anchors.verticalCenter: parent.verticalCenter; spacing: s.px(26)
                    Repeater { model: 2; Rectangle { width: s.px(17); height: width; radius: s.sq ? 0 : width / 2; color: s.tone; opacity: s.sec % 2 === 0 || !s.live ? 1 : 0.35; Behavior on opacity { NumberAnimation { duration: 300 } } } } }
                SRoll { text: s.mm; size: s.height * (s.mini ? 0.24 : 0.2); color: s.fg; family: s.num; weight: Font.Black }
            }
            Text { visible: !s.mini; anchors.horizontalCenter: parent.horizontalCenter; text: s.dateText; color: s.fg; opacity: 0.85; font.family: s.font; font.pixelSize: s.px(25); font.weight: Font.DemiBold }
        }
    }
}
