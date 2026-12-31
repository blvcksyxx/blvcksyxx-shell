import QtQuick

// "Poster": huge digits, flat color and shapes, your wallpaper cut into one of them. Every minute the digits roll and the picture takes
// another shape. The password view: the picture grows behind the field, and it turns with every letter (Scene.qml).
Item {
    id: p
    property Item s: null
    readonly property var kinds: ["cookie", "clover", "flower", "cookie6", "puffy", "arch", "verysunny", "pentagon", "clover8", "cookie12"]
    property string kind: kinds[parseInt(s.mm) % kinds.length] || "cookie"
    Rectangle { anchors.fill: parent; color: s.tint(s.surface, s.container, 0.62); opacity: 1 - s.gone }
    Image { anchors.fill: parent; source: s.gone > 0 ? s.wall : ""; asynchronous: false; fillMode: Image.PreserveAspectCrop; opacity: s.gone; visible: s.gone > 0 }
    Item {
        anchors.fill: parent; opacity: 1 - s.gone
        Blob { width: s.height * 1.15; height: width; x: s.width - width * 0.62 + (1 - s.part(0, 0.8)) * width * 0.4; y: -height * 0.46; kind: "cookie12"; color: s.tint(s.surface, s.container, 1); rotation: s.tm * 1.2 }
        Blob { width: s.height * 0.72; height: width; x: -width * 0.36 - (1 - s.part(0.05, 0.85)) * width * 0.4; y: s.height - height * 0.6; kind: "clover8"; color: s.tint(s.container, s.primary, 0.16); rotation: -s.tm * 1.6 }
        Blob { width: s.height * 0.2; height: width; x: s.width * 0.47; y: s.height * 0.08 - (1 - s.part(0.2, 0.9)) * s.height * 0.3; kind: "verysunny"; color: s.tint(s.container, s.primary, 0.55); rotation: s.tm * 7; opacity: 1 - 0.4 * s.q }
    }
    readonly property real dig: s.height * 0.56
    component Big: SRoll { size: p.dig; tight: 0.8; gap: -p.dig * 0.03; family: s.num; weight: Font.Black }
    Item {
        id: group
        width: s.width; height: s.height; transformOrigin: Item.Left
        scale: 1 - 0.2 * s.q + 0.12 * s.gone; opacity: (1 - 0.0 * s.q) * (1 - s.gone)
        x: -s.width * 0.015 * s.q
        Big { x: s.width * 0.055 - (1 - s.part(0, 0.75)) * s.width * 0.3; y: s.height * 0.045; text: s.hh; color: s.tone; opacity: s.part(0, 0.5) }
    }
    // your wallpaper
    Item {
        id: shot
        readonly property real w0: s.height * 0.7
        readonly property real w: s.mix(w0, s.height * 1.02, s.q)
        width: w0; height: w0
        x: s.mix(s.width * 0.7, s.ax, s.q) - w0 / 2; y: s.mix(s.height * 0.5, s.height * 0.5, s.q) - w0 / 2
        scale: (w / w0) * (0.4 + 0.6 * s.part(0.1, 0.85)) * pop; opacity: s.part(0.1, 0.5) * (1 - s.gone)
        property real pop: 1
        property real turn: s.typed === 0 ? 0 : s.typed % 2 ? 9 : -9
        Behavior on turn { NumberAnimation { duration: 700; easing.type: Easing.OutBack; easing.overshoot: 2 } }
        rotation: (1 - s.part(0.1, 1)) * -70 + turn + (s.phase === "checking" ? s.tm * 24 % 360 : 0)
        SPic { id: sp; anchors.fill: parent; src: s.wall; empty: s.primary }
        Blob { anchors.fill: parent; kind: sp.kind; color: s.surface; opacity: 0.6 * s.q; visible: opacity > 0 }
        Component.onCompleted: sp.kind = p.kind
        Connections { target: p; function onKindChanged() { if (sp.kind !== p.kind) change.restart() } }
        SequentialAnimation { id: change
            NumberAnimation { target: shot; property: "pop"; to: 0.72; duration: 260; easing.type: Easing.InBack }
            ScriptAction { script: sp.kind = p.kind }
            NumberAnimation { target: shot; property: "pop"; to: 1; duration: 720; easing.type: Easing.OutBack; easing.overshoot: 1.9 } }
    }
    Item {
        width: s.width; height: s.height; transformOrigin: Item.Left; scale: group.scale; x: group.x; opacity: group.opacity
        Big { x: s.width * 0.135 + (1 - s.part(0.12, 0.87)) * s.width * 0.3; y: s.height * 0.475; text: s.mm; color: s.fg; opacity: s.part(0.12, 0.6) }
    }
    Rectangle {
        visible: !s.mini
        x: s.width - width - s.px(48); y: s.px(44); height: s.px(58); width: dt.implicitWidth + s.px(52); radius: s.sq ? 0 : height / 2; color: s.primary
        opacity: s.part(0.4, 0.95) * (1 - s.gone); transform: Translate { y: -(1 - s.part(0.4, 1)) * 60 * s.k }
        Text { id: dt; anchors.centerIn: parent; text: s.dateText; color: s.inkPrimary; font.family: s.font; font.pixelSize: s.px(23); font.weight: Font.Bold }
    }
}
