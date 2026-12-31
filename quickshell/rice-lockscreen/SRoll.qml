import QtQuick

// A number that rolls: when a digit changes, the old one leaves upward and the new one rises in its place (Scene.qml).
Row {
    id: r
    property string text: "00"
    property real size: 100
    property color color: "white"
    property string family: "sans-serif"
    property int weight: Font.Bold
    property real gap: 0
    property real tight: 1                    // the height of a line : the size
    spacing: gap
    Repeater {
        model: r.text.length
        delegate: Item {
            id: d
            required property int index
            readonly property string ch: r.text.charAt(index)
            property string now: ""
            property string old: ""
            property real p: 1
            width: Math.max(a.implicitWidth, p < 1 ? b.implicitWidth : 0); height: r.size * r.tight
            onChChanged: { if (ch === now || ch === "") return; if (now === "") { now = ch; return } old = now; now = ch; p = 0; roll.restart() }
            Component.onCompleted: now = ch
            NumberAnimation { id: roll; target: d; property: "p"; from: 0; to: 1; duration: 720; easing.type: Easing.BezierSpline; easing.bezierCurve: [0.2, 0, 0, 1, 1, 1] }
            Text { id: a; anchors.horizontalCenter: parent.horizontalCenter; anchors.verticalCenter: parent.verticalCenter; anchors.verticalCenterOffset: (1 - d.p) * r.size * 0.62
                text: d.now; color: r.color; opacity: d.p; font.family: r.family; font.pixelSize: Math.max(1, Math.round(r.size)); font.weight: r.weight }
            Text { id: b; visible: d.p < 1; anchors.horizontalCenter: parent.horizontalCenter; anchors.verticalCenter: parent.verticalCenter; anchors.verticalCenterOffset: -d.p * r.size * 0.62
                text: d.old; color: r.color; opacity: Math.max(0, 1 - d.p * 1.7); font.family: r.family; font.pixelSize: Math.max(1, Math.round(r.size)); font.weight: r.weight }
        }
    }
}
