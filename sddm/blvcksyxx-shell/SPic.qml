import QtQuick

// A picture cut into one of the shapes (Blob.qml), drawn once on a canvas: no effects, so SDDM can do it too (Scene.qml).
Item {
    id: p
    property string kind: "cookie"
    property string src: ""                   // a file:// address
    property color empty: "#333"
    readonly property bool ok: probe.status === Image.Ready && got === src
    property string got: ""
    Blob { id: sh; anchors.fill: parent; kind: p.kind; color: p.empty; visible: !p.ok }
    // (how wide it is for its height, from a tiny copy)
    Image { id: probe; visible: false; asynchronous: true; cache: false; sourceSize.width: 64; source: p.src }
    Canvas {
        id: c
        anchors.fill: parent; visible: p.ok
        renderStrategy: Canvas.Cooperative
        property string held: ""
        function get() {
            if (!available) return
            if (held !== "" && held !== p.src) unloadImage(held)
            held = p.src; tries = 0
            if (p.src === "") return
            if (isImageLoaded(p.src)) { p.got = p.src; requestPaint() } else loadImage(p.src)
        }
        // (a picture that is asked for while another one is still on its way does not always say that it is there: look again)
        property int tries: 0
        Timer { interval: 200; repeat: true; running: p.visible && p.src !== "" && p.got !== p.src && c.available && c.tries < 60
            onTriggered: { c.tries++; if (c.isImageLoaded(p.src)) { p.got = p.src; c.requestPaint() } else if (c.tries % 5 === 0) c.loadImage(p.src) } }
        onAvailableChanged: get()
        onImageLoaded: if (p.src !== "" && isImageLoaded(p.src)) { p.got = p.src; requestPaint() }
        onWidthChanged: requestPaint()
        Component.onDestruction: if (held !== "") unloadImage(held)
        Connections { target: p; function onSrcChanged() { c.get() } function onKindChanged() { c.requestPaint() } function onOkChanged() { c.requestPaint() } }
        onPaint: {
            const x = getContext("2d"); x.reset()
            if (!p.ok || width < 2 || probe.implicitWidth < 1 || !isImageLoaded(p.src)) return
            sh.trace(x, width, height, 1); x.clip()
            const f = probe.implicitHeight / probe.implicitWidth, w = f > 1 ? width : width / f, h = f > 1 ? width * f : width
            x.drawImage(p.src, (width - w) / 2, (height - h) / 2, w, h)
        }
    }
}
