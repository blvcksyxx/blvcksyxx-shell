import QtQuick

// "Shapes": big Material 3 shapes that drift past each other in the dark; now and then one turns into another (Scene.qml).
Item {
    id: h
    property Item s: null
    readonly property var kinds: ["cookie", "clover", "flower", "puffy", "verysunny", "cookie6", "pentagon", "clover8", "heart", "arch", "gem", "cookie12", "softburst", "bun"]
    Rectangle { anchors.fill: parent; color: s.tint(Qt.color("#000000"), s.surface, 0.55); opacity: 1 - s.gone }
    Repeater {
        id: rep
        model: 7
        delegate: Item {
            id: b
            required property int index
            property int at: index * 2
            property real pop: 1
            readonly property real d: s.height * [0.62, 0.34, 0.46, 0.22, 0.4, 0.17, 0.28][index]
            readonly property real u: s.tm * [0.043, 0.071, 0.052, 0.094, 0.061, 0.11, 0.083][index] + index * 1.7
            width: d; height: d
            x: s.width * (0.5 + 0.47 * Math.sin(u)) - d / 2; y: s.height * (0.5 + 0.44 * Math.cos(u * 1.37 + index)) - d / 2
            rotation: s.tm * (index % 2 ? -5 : 4); scale: pop * (0.3 + 0.7 * s.part(index * 0.05, 0.7 + index * 0.04)); opacity: s.part(0, 0.4) * (1 - s.gone)
            Blob { anchors.fill: parent; kind: h.kinds[b.at % h.kinds.length]; color: [s.container, s.primary, s.tint(s.container, s.surface, 0.45), s.inkContainer, s.tint(s.container, s.primary, 0.35), s.primary, s.tint(s.primary, s.surface, 0.5)][b.index] }
            function turn() { chg.restart() }
            SequentialAnimation { id: chg
                NumberAnimation { target: b; property: "pop"; to: 0.7; duration: 300; easing.type: Easing.InBack }
                ScriptAction { script: b.at += 3 }
                NumberAnimation { target: b; property: "pop"; to: 1; duration: 800; easing.type: Easing.OutBack; easing.overshoot: 2 } }
        }
    }
    property int next: 0
    Timer { interval: 3200; repeat: true; running: s.live && s.visible; onTriggered: { const it = rep.itemAt(h.next % 7); if (it) it.turn(); h.next += 3 } }
    Row {
        anchors.centerIn: parent; spacing: s.px(20); opacity: s.part(0.2, 0.9) * (1 - s.gone)
        SRoll { text: s.hh; size: s.height * (s.mini ? 0.3 : 0.24); color: "#ffffff"; family: s.num; weight: Font.Black }
        SRoll { text: s.mm; size: s.height * (s.mini ? 0.3 : 0.24); color: "#ffffff"; family: s.num; weight: Font.Black }
    }
    Text { visible: !s.mini; anchors.horizontalCenter: parent.horizontalCenter; y: s.height * 0.64; text: s.dateText; color: "#ffffff"; opacity: 0.9 * s.part(0.4, 1) * (1 - s.gone); font.family: s.font; font.pixelSize: s.px(28); font.weight: Font.DemiBold }
}
