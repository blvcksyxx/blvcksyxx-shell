import QtQuick

// Small icons drawn here: a scene cannot count on an icon font (Scene.qml).
Canvas {
    id: g
    property string kind: "bell"
    property color color: "white"
    onKindChanged: requestPaint()
    onColorChanged: requestPaint()
    onWidthChanged: requestPaint()
    onPaint: {
        const c = getContext("2d"), w = width, r = w * 0.34, cx = w / 2, cy = w / 2
        c.reset(); c.strokeStyle = color; c.fillStyle = color; c.lineWidth = Math.max(1, w * 0.085); c.lineCap = "round"; c.lineJoin = "round"
        c.beginPath()
        switch (kind) {
        case "play": c.moveTo(cx - r * 0.6, cy - r * 0.9); c.lineTo(cx + r * 0.95, cy); c.lineTo(cx - r * 0.6, cy + r * 0.9); c.closePath(); c.fill(); c.stroke(); return
        case "pause": c.lineWidth = w * 0.17; c.moveTo(cx - r * 0.5, cy - r * 0.75); c.lineTo(cx - r * 0.5, cy + r * 0.75); c.moveTo(cx + r * 0.5, cy - r * 0.75); c.lineTo(cx + r * 0.5, cy + r * 0.75); break
        case "next": case "prev": { const m = kind === "next" ? 1 : -1
            c.moveTo(cx - m * r * 0.8, cy - r * 0.75); c.lineTo(cx + m * r * 0.45, cy); c.lineTo(cx - m * r * 0.8, cy + r * 0.75); c.closePath(); c.fill(); c.stroke()
            c.beginPath(); c.moveTo(cx + m * r * 0.9, cy - r * 0.75); c.lineTo(cx + m * r * 0.9, cy + r * 0.75); break }
        case "bell": c.moveTo(cx - r, cy + r * 0.55); c.lineTo(cx + r, cy + r * 0.55); c.moveTo(cx - r * 0.72, cy + r * 0.5); c.lineTo(cx - r * 0.72, cy - r * 0.15); c.arc(cx, cy - r * 0.15, r * 0.72, Math.PI, 0); c.lineTo(cx + r * 0.72, cy + r * 0.5)
            c.moveTo(cx - r * 0.2, cy + r); c.lineTo(cx + r * 0.2, cy + r); break
        case "cloud": c.arc(cx - r * 0.5, cy + r * 0.2, r * 0.5, Math.PI * 0.5, Math.PI * 1.45); c.arc(cx + r * 0.02, cy - r * 0.2, r * 0.62, Math.PI * 1.15, Math.PI * 1.9); c.arc(cx + r * 0.62, cy + r * 0.25, r * 0.45, Math.PI * 1.5, Math.PI * 0.5); c.closePath(); break
        case "battery": c.rect(cx - r * 1.05, cy - r * 0.55, r * 1.85, r * 1.1); c.moveTo(cx + r * 1.1, cy - r * 0.15); c.lineTo(cx + r * 1.1, cy + r * 0.15); c.stroke(); c.beginPath(); c.rect(cx - r * 0.7, cy - r * 0.2, r * 0.75, r * 0.4); break
        case "music": c.arc(cx - r * 0.5, cy + r * 0.7, r * 0.3, 0, Math.PI * 2); c.fill(); c.stroke(); c.beginPath(); c.moveTo(cx - r * 0.18, cy + r * 0.7); c.lineTo(cx - r * 0.18, cy - r * 0.9); c.lineTo(cx + r * 0.8, cy - r * 0.65); break
        case "check": c.moveTo(cx - r * 0.85, cy + r * 0.05); c.lineTo(cx - r * 0.2, cy + r * 0.7); c.lineTo(cx + r * 0.9, cy - r * 0.6); break
        default: c.arc(cx, cy, r, 0, Math.PI * 2); c.moveTo(cx, cy - r * 0.55); c.lineTo(cx, cy); c.lineTo(cx + r * 0.4, cy + r * 0.25)
        }
        c.stroke()
    }
}
