import QtQuick

// "Your pictures": your wallpapers one after another, each slowly coming closer (Scene.qml).
Item {
    id: v
    property Item s: null
    readonly property var list: s.pics.length > 0 ? s.pics : [s.wall]
    property int at: 0
    property bool two: false
    property int step: 15000
    function next() {
        if (list.length < 2) return
        at = (at + 1) % list.length
        const o = two ? a : b
        o.source = list[at]
    }
    component Pic: Image {
        id: p
        property bool on: false
        property real z0: 0
        anchors.fill: parent; fillMode: Image.PreserveAspectCrop; asynchronous: true; cache: false; sourceSize.width: s.mini ? 480 : Math.round(Math.min(3840, s.width * 1.15))
        opacity: on ? 1 : 0; Behavior on opacity { NumberAnimation { duration: 1900; easing.type: Easing.InOutSine } }
        scale: 1.02 + 0.1 * Math.min(1, z0); transformOrigin: v.at % 2 ? Item.TopRight : Item.BottomLeft
        NumberAnimation on z0 { id: near; running: false; from: 0; to: 1; duration: v.step + 3000 }
        function go() { near.restart() }
    }
    Pic { id: a; source: v.list[0] || ""; on: !v.two; Component.onCompleted: if (s.live) go() }
    Pic { id: b; on: v.two; onStatusChanged: if (status === Image.Ready && !v.two) { v.two = true; go(); wait.restart() } else if (status === Image.Error) v.next() }
    Connections { target: a; function onStatusChanged() { if (a.status === Image.Ready && v.two) { v.two = false; a.go(); wait.restart() } else if (a.status === Image.Error && v.two) v.next() } }
    Timer { id: wait; interval: v.step; running: s.live && s.visible; onTriggered: v.next() }
    Rectangle { anchors { left: parent.left; right: parent.right; bottom: parent.bottom } height: parent.height * 0.5; gradient: Gradient { GradientStop { position: 0; color: "transparent" } GradientStop { position: 1; color: Qt.rgba(0, 0, 0, 0.62) } } }
    Column {
        x: s.width * 0.055; y: s.height * 0.93 - height; opacity: s.part(0.2, 0.9) * (1 - s.gone); spacing: -s.px(6)
        Row { spacing: s.px(12)
            SRoll { text: s.hh; size: s.height * (s.mini ? 0.26 : 0.17); tight: 1.05; color: "#ffffff"; family: s.num; weight: Font.Black }
            SRoll { text: s.mm; size: s.height * (s.mini ? 0.26 : 0.17); tight: 1.05; color: s.primary; family: s.num; weight: Font.Black } }
        Text { visible: !s.mini; text: s.dateText; color: "#ffffff"; opacity: 0.9; font.family: s.font; font.pixelSize: s.px(28); font.weight: Font.DemiBold }
    }
}
