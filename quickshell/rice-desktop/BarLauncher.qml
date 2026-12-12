import QtQuick

Item {
    property var host: null
    property var palette: null
    property bool shown: true
    width: host.goo ? host.barH - 8 : (host.logoKey === "blackhole" ? 34 : host.logoKey === "moon" ? 28 : 22)
    height: host.barH
    // Google: the launcher sits in a circle of your key color
    Rectangle { visible: host.goo; anchors.centerIn: parent; width: parent.width; height: width; radius: Look.sq ? 0 : (lm.pressed ? width * 0.3 : width / 2)
        // grey colors (a black or white wallpaper): a dark circle with a light icon, it fits the bar
        color: palette.mono ? palette.container : palette.primary; scale: lm.containsMouse ? 1.06 : 1
        Behavior on radius { NumberAnimation { duration: 220; easing.type: Easing.OutBack } }
        Behavior on scale { NumberAnimation { duration: 180; easing.type: Easing.OutBack } } }
    MIcon { visible: host.logoKey === "apps"; anchors.centerIn: parent; name: "apps"; glyph: String.fromCodePoint(0xF003B); size: 18; color: host.goo ? (palette.mono ? palette.inkContainer : palette.inkPrimary) : (lm.containsMouse ? host.fg : host.dim)
        scale: lm.containsMouse ? 1.12 : 1; Behavior on scale { NumberAnimation { duration: 140; easing.type: Easing.OutBack } } }
    // blvcksyxx's own logos: the black hole (its disk turns) or the moon
    BlackHoleMark { visible: host.logoKey === "blackhole"; anchors.centerIn: parent; size: host.goo ? host.barH - 2 : 36; extras: false
        readonly property var pl: host.logoPal("blackhole"); hot: pl[0]; warm: pl[1]; cool: pl[2]; glowColor: pl[3]
        running: visible && !Look.lite && (lm.containsMouse || host.logoMove); scale: lm.containsMouse ? 1.15 : 1; Behavior on scale { NumberAnimation { duration: 160; easing.type: Easing.OutBack } } }
    MoonMark { visible: host.logoKey === "moon"; anchors.centerIn: parent; size: host.goo ? host.barH - 8 : 28; extras: false
        readonly property var pl: host.logoPal("moon"); moonTop: pl[0]; moonBottom: pl[1]; glowColor: pl[3]
        running: visible && !Look.lite && (lm.containsMouse || host.logoMove); scale: lm.containsMouse ? 1.15 : 1; Behavior on scale { NumberAnimation { duration: 160; easing.type: Easing.OutBack } } }
    Text { visible: host.logoKey !== "apps" && host.logoKey !== "blackhole" && host.logoKey !== "moon"; anchors.centerIn: parent; anchors.horizontalCenterOffset: 1
        text: host.logos[host.logoKey] !== undefined ? String.fromCodePoint(host.logos[host.logoKey]) : ""
        font.family: Fonts.icons; font.pixelSize: host.goo ? 17 : 18; color: host.goo ? (palette.mono ? palette.inkContainer : palette.inkPrimary) : host.fg
        scale: lm.containsMouse ? 1.15 : 1; Behavior on scale { NumberAnimation { duration: 160; easing.type: Easing.OutBack } } }
    MouseArea { id: lm; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: { Sfx.play("click"); host.run("\"$HOME/.local/bin/rice-launch\"") } }
}
