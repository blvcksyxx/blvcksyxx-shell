import QtQuick

// The wallpaper behind a scene: the soft one, darker toward the edges (Scene.qml).
Item {
    id: b
    property Item s: null
    property real dark: 0.4
    property string src: s ? s.wall : ""
    anchors.fill: parent
    Loader {
        anchors.fill: parent; sourceComponent: b.s ? b.s.soft : null
        onLoaded: if (item.src !== undefined) item.src = Qt.binding(function() { return b.src })
        // out: the picture is sharp and bright again, it is the desktop that comes
        opacity: b.s ? b.s.part(0, 0.5) * (1 - 0.6 * b.s.gone) : 1
        scale: b.s ? 1.08 - 0.05 * b.s.part(0, 1) + 0.06 * b.s.q : 1
    }
    Rectangle { anchors.fill: parent; color: "black"; opacity: b.dark * (b.s ? 1 - b.s.gone : 1) }
    Rectangle { anchors.fill: parent; opacity: 0.55 * (b.s ? 1 - b.s.gone : 1)
        gradient: Gradient { GradientStop { position: 0; color: Qt.rgba(0, 0, 0, 0.55) } GradientStop { position: 0.35; color: "transparent" } GradientStop { position: 0.6; color: "transparent" } GradientStop { position: 1; color: Qt.rgba(0, 0, 0, 0.8) } } }
}
