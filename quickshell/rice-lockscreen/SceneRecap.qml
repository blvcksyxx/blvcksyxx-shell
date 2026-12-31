import QtQuick

// "Recap": the time, and beside it what happened since you left: which apps wrote and how often (never what), the battery, the weather,
// the music. The cards come in one after another (Scene.qml).
Item {
    id: r
    property Item s: null
    SceneBack { s: r.s; dark: 0.42 }
    Column {
        x: s.width * 0.075; y: s.height * (s.mini ? 0.3 : 0.28); spacing: s.px(6)
        opacity: s.part(0, 0.6) * Math.max(0, 1 - s.q * 1.7) * (1 - s.gone); transform: Translate { x: -(1 - s.part(0, 0.8)) * 80 * s.k - 60 * s.k * s.q }
        Row { spacing: s.px(14)
            SRoll { text: s.hh; size: s.height * 0.24; tight: 1; color: s.primary; family: s.num; weight: Font.Black }
            SRoll { text: s.mm; size: s.height * 0.24; tight: 1; color: s.fg; family: s.num; weight: Font.Black } }
        Text { visible: !s.mini; text: s.dateText; color: s.fg; font.family: s.font; font.pixelSize: s.px(30); font.weight: Font.DemiBold }
        Item { width: 1; height: s.px(14); visible: !s.mini }
        Rectangle { visible: !s.mini && s.note !== ""; height: s.px(52); width: nt.implicitWidth + s.px(76); radius: s.sq ? 0 : height / 2; color: s.alpha(s.surface, 0.6)
            SGlyph { x: s.px(18); anchors.verticalCenter: parent.verticalCenter; width: s.px(26); height: width; kind: "clock"; color: s.primary }
            Text { id: nt; x: s.px(54); anchors.verticalCenter: parent.verticalCenter; text: s.note; color: s.fg; font.family: s.font; font.pixelSize: s.px(20); font.weight: Font.Medium } }
    }
    readonly property var list: s.mini ? [{ icon: "bell" }, { icon: "cloud" }, { icon: "battery" }] : s.items
    Column {
        id: cards
        width: s.width * 0.36; x: s.width * 0.565 + 50 * s.k * s.q; y: s.height * 0.47 - height / 2; spacing: s.px(14)
        opacity: (1 - 0.25 * s.q) * (1 - s.gone)
        Text { visible: !s.mini; text: s.head; color: s.fg; opacity: s.part(0.1, 0.6); font.family: s.font; font.pixelSize: s.px(32); font.weight: Font.Bold; bottomPadding: s.px(8) }
        Repeater {
            model: r.list
            delegate: Rectangle {
                id: c
                required property var modelData
                required property int index
                readonly property real p: s.part(0.15 + index * 0.08, 0.75 + index * 0.05)
                width: cards.width; height: s.px(s.mini ? 170 : 96); color: s.alpha(s.surface, 0.62)
                // the first and the last are rounder: one group, as Material 3 does it
                topLeftRadius: s.sq ? 0 : s.px(index === 0 ? 34 : 12); topRightRadius: topLeftRadius
                bottomLeftRadius: s.sq ? 0 : s.px(index === r.list.length - 1 ? 34 : 12); bottomRightRadius: bottomLeftRadius
                opacity: Math.min(1, p * 1.3); transform: Translate { x: (1 - c.p) * 160 * s.k }
                Item { id: ic; x: s.px(22); anchors.verticalCenter: parent.verticalCenter; width: s.px(s.mini ? 104 : 58); height: width
                    Blob { anchors.fill: parent; kind: ["cookie", "clover", "flower", "cookie6", "puffy", "verysunny"][c.index % 6]; color: s.container; rotation: (1 - c.p) * -120 }
                    Image { id: im; anchors.centerIn: parent; width: parent.width * 0.56; height: width; sourceSize.width: 64; sourceSize.height: 64; asynchronous: true; source: c.modelData.img ? c.modelData.img : "" }
                    SGlyph { anchors.centerIn: parent; visible: im.status !== Image.Ready; width: parent.width * 0.5; height: width; kind: c.modelData.icon || "bell"; color: s.inkContainer } }
                Column { visible: !s.mini; anchors.left: ic.right; anchors.leftMargin: s.px(20); anchors.right: nn.visible ? nn.left : parent.right; anchors.rightMargin: s.px(20); anchors.verticalCenter: parent.verticalCenter
                    Text { width: parent.width; elide: Text.ElideRight; text: c.modelData.title || ""; color: s.fg; font.family: s.font; font.pixelSize: s.px(23); font.weight: Font.DemiBold }
                    Text { width: parent.width; elide: Text.ElideRight; visible: text !== ""; text: c.modelData.sub || ""; color: s.dim; font.family: s.font; font.pixelSize: s.px(18) } }
                Column { visible: s.mini; anchors.left: ic.right; anchors.leftMargin: s.px(26); anchors.verticalCenter: parent.verticalCenter; spacing: s.px(16)
                    Rectangle { width: cards.width * 0.4; height: s.px(26); radius: height / 2; color: s.fg; opacity: 0.85 } Rectangle { width: cards.width * 0.55; height: s.px(18); radius: height / 2; color: s.fg; opacity: 0.35 } }
                Rectangle { id: nn; visible: !!c.modelData.n; anchors.right: parent.right; anchors.rightMargin: s.px(24); anchors.verticalCenter: parent.verticalCenter; height: s.px(40); width: Math.max(height, nnt.implicitWidth + s.px(24)); radius: s.sq ? 0 : height / 2; color: s.primary
                    Text { id: nnt; anchors.centerIn: parent; text: c.modelData.n || ""; color: s.inkPrimary; font.family: s.num; font.pixelSize: s.px(20); font.weight: Font.Bold } }
            }
        }
        Row { visible: !s.mini && r.list.length === 0; spacing: s.px(20); opacity: s.part(0.2, 0.8)
            Item { width: s.px(72); height: width; Blob { anchors.fill: parent; kind: "cookie"; color: s.container } SGlyph { anchors.centerIn: parent; width: s.px(38); height: width; kind: "check"; color: s.inkContainer } }
            Text { anchors.verticalCenter: parent.verticalCenter; text: s.quiet; color: s.fg; font.family: s.font; font.pixelSize: s.px(26); font.weight: Font.Medium } }
    }
}
