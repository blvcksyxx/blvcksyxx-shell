import QtQuick
import QtQuick.Effects

// A scene (Scene.qml) in Settings: with your colors, your wallpaper and something to tell, so the picture looks like the real thing.
Scene {
    id: sc
    property var page: null
    property real softness: mode === "mini" ? 0.55 : 1
    sq: M3.sq; font: Fonts.family("main"); num: Fonts.family("number"); shape: Prefs.accentShape
    hh: page ? page.hh() : "10"; mm: page ? page.mm() : "22"; dateText: { const d = page ? page.now.toLocaleDateString(I18n.loc, "dddd, d MMMM") : ""; return d.charAt(0).toUpperCase() + d.slice(1) }
    // the lock screen is dark, also when Settings is light
    readonly property color seed: M3.primary
    primary: M3.light ? Qt.hsla(M3.hue, M3.pSat, 0.78, 1) : M3.primary; inkPrimary: Qt.hsla(M3.hue, M3.sat * 0.8, 0.12, 1)
    container: Qt.hsla(M3.hue, M3.sat * 0.6, 0.25, 1); inkContainer: Qt.hsla(M3.hue, M3.sat, 0.9, 1); surface: Qt.hsla(M3.hue, M3.sat * 0.3, 0.08, 1)
    fps: 60
    hasMusic: style === "stage"; playing: true; frac: 0.37; title: I18n.t("Song"); artist: I18n.t("Artist"); art: wall
    head: I18n.t("Since you left"); note: I18n.t("Locked for %1 min", 12)
    items: [{ icon: "bell", title: "Discord", sub: I18n.t("Notifications"), n: "3" }, { icon: "cloud", title: "-2°C", sub: I18n.t("Weather") }, { icon: "battery", title: "76%", sub: I18n.t("Battery") }]
    soft: Component { Item {
        property string src: ""
        Image { id: im; anchors.fill: parent; visible: false; source: parent.src; fillMode: Image.PreserveAspectCrop; asynchronous: true; sourceSize.width: 320 }
        MultiEffect { anchors.fill: parent; source: im; visible: im.status === Image.Ready; autoPaddingEnabled: false; blurEnabled: true; blurMax: 64; blur: sc.softness }
    } }
}
