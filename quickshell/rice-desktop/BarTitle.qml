import Quickshell
import Quickshell.Wayland
import QtQuick

Item {
    id: tt
    property var host: null
    readonly property var tl: ToplevelManager.activeToplevel
    readonly property string title: tl ? (tl.title || "") : ""
    // the app's icon name, worked out a moment after the window changes (never inside that change)
    property string appId: ""
    Timer { id: idT; interval: 120; onTriggered: tt.appId = tt.tl ? Icons.appKey(tt.tl.appId, tt.tl.title) : "" }
    onTlChanged: idT.restart()
    Connections { target: tt.tl; ignoreUnknownSignals: true; function onAppIdChanged() { idT.restart() } function onTitleChanged() { idT.restart() } }
    Component.onCompleted: idT.restart()
    readonly property string iconName: {
        if (appId === "") return ""
        const e = DesktopEntries.heuristicLookup(appId)
        return e && e.icon ? e.icon : appId.toLowerCase()
    }
    readonly property string appIcon: Icons.get(iconName)
    readonly property bool shown: title !== ""
    // Settings > blvcksyxx bar > App icon by the title: left, right (default) or off
    readonly property string side: host.bc.title_icon === "left" || host.bc.title_icon === "off" ? host.bc.title_icon : "right"
    height: host.barH
    width: Math.min(tTxt.implicitWidth, Math.max(120, host.width * 0.2)) + (ic.visible ? 24 : 0)
    Text { id: tTxt; anchors.verticalCenter: parent.verticalCenter
        x: ic.visible && tt.side === "left" ? 24 : 0
        width: Math.min(implicitWidth, Math.max(120, host.width * 0.2)); elide: Text.ElideRight
        text: tt.title; color: host.dim; font.family: Fonts.main; font.pixelSize: 12 }
    Image { id: ic; visible: tt.appIcon !== "" && tt.side !== "off" && status === Image.Ready
        anchors.verticalCenter: parent.verticalCenter
        x: tt.side === "left" ? 0 : tTxt.width + 8; width: 16; height: 16
        sourceSize.width: 32; sourceSize.height: 32
        asynchronous: true; cache: true; smooth: true; mipmap: true; fillMode: Image.PreserveAspectFit
        source: tt.appIcon
        opacity: visible ? 1 : 0; Behavior on opacity { NumberAnimation { duration: 200 } } }
}
