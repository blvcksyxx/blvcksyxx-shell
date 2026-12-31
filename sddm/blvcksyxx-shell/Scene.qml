import QtQuick

// the scenes: one drawing for the lock screen (LockDepth.qml), the picture while you are away (Away.qml), the login screen
// (the SDDM theme) and the little pictures in Settings. A scene draws the time and what is around it; the password field, your
// picture and the buttons belong to whoever shows it. It only knows what stands here, so it needs QtQuick and Blob.qml, nothing else:
// SDDM has no more than that. The same files stand in rice-settings and in the SDDM theme (tests/same.sh).
//   style   atom, orbit, horizon, poster, stage (music), recap (lock screen only), shapes and slides (away only)
//   mode    lock, login, away, mini (a small picture: no words that nobody could read)
Item {
    id: s
    property string style: "atom"
    property string mode: "lock"
    property bool live: true                  // it moves
    property int fps: 60
    property bool sq: false                   // Minimal mode: square corners

    // ---------- the time ----------
    property string hh: "10"
    property string mm: "22"
    property string dateText: ""
    property real day: 36000                  // seconds since midnight, with their parts (the planets move without steps)
    readonly property int sec: Math.floor(day) % 60
    // ---------- the look ----------
    property string font: "sans-serif"
    property string num: font
    property string wall: ""                  // a file:// address
    property Component soft: null             // the wallpaper, blurred: every host has its own way to do it (property string src)
    property string shape: "cookie"
    property color primary: "#b7c8e8"
    property color inkPrimary: "#20314c"
    property color container: "#374863"
    property color inkContainer: "#d6e3ff"
    property color surface: "#111318"
    property color fg: "#f2f2f5"
    property color dim: "#c4c6d0"
    property color bad: "#ff8a80"
    // ---------- in, the password, out ----------
    property real t: 1                        // in: 0 .. 1
    property real q: 0                        // the password view: 0 .. 1
    property real gone: 0                     // out: 0 .. 1
    property int typed: 0                     // how many letters
    property string phase: "idle"             // idle, checking, wrong, done
    property real ax: width * loginX          // your picture on the password view: its middle and half its size
    property real ay: height * 0.42
    property real ar: 66 * k
    // ---------- what else it can tell ----------
    property bool hasMusic: false
    property string title: ""
    property string artist: ""
    property string art: ""
    property bool playing: false
    property real frac: 0
    property string words: ""                 // the line of the song that is sung, and the next one
    property string words2: ""
    property var bands: []                    // the sound, 0 .. 100 each
    property var items: []                    // recap: [{icon, img, title, sub, n}]
    property string note: ""                  // recap: how long you were away
    property string head: ""                  // recap: the heading
    property string quiet: ""                 // recap: when nothing happened
    property var pics: []                     // slides
    signal act(string what)                   // prev, toggle, next

    readonly property bool mini: mode === "mini"
    readonly property real k: Math.max(0.05, height / 1000)
    // where the password view stands (part of the width), and if the big time stays beside it
    readonly property real loginX: style === "horizon" ? 0.29 : style === "poster" || style === "stage" ? 0.74 : style === "recap" ? 0.27 : 0.5
    readonly property bool keeps: style === "horizon" || style === "poster"
    // your picture stands in the middle of the scene (the scene draws what is around it)
    readonly property bool hugs: style === "atom" || style === "orbit"
    readonly property color tone: phase === "wrong" ? bad : primary
    function ease(x) { return 1 - Math.pow(1 - Math.max(0, Math.min(1, x)), 4) }
    function part(a, b) { return ease((t - a) / (b - a)) }
    function mix(a, b, x) { return a + (b - a) * x }
    function tint(a, b, x) { return Qt.rgba(a.r + (b.r - a.r) * x, a.g + (b.g - a.g) * x, a.b + (b.b - a.b) * x, 1) }
    function alpha(c, a) { return Qt.rgba(c.r, c.g, c.b, a) }
    function px(n) { return Math.max(1, Math.round(n * k)) }

    // ---------- the clock of everything that moves ----------
    property real tm: 0
    property real pace: phase === "checking" ? 4.5 : phase === "done" ? 3 : 1
    Behavior on pace { NumberAnimation { duration: 420; easing.type: Easing.InOutSine } }
    property double was: 0
    Timer {
        interval: Math.max(8, Math.round(1000 / s.fps)); repeat: true; running: s.live && s.visible
        onRunningChanged: s.was = 0
        onTriggered: {
            const n = Date.now()
            if (s.was > 0) s.tm += Math.min(0.1, (n - s.was) / 1000) * s.pace
            s.was = n
            const d = new Date(n)
            s.day = d.getHours() * 3600 + d.getMinutes() * 60 + d.getSeconds() + d.getMilliseconds() / 1000
        }
    }
    // standing still: the day is right all the same
    function look() { const d = new Date(); day = d.getHours() * 3600 + d.getMinutes() * 60 + d.getSeconds() }
    Component.onCompleted: { look(); pick() }

    clip: true
    readonly property var files: ({ atom: "SceneAtom.qml", orbit: "SceneOrbit.qml", horizon: "SceneHorizon.qml", poster: "ScenePoster.qml", stage: "SceneStage.qml", recap: "SceneRecap.qml",
                                    shapes: "SceneShapes.qml", slides: "SceneSlides.qml" })
    readonly property bool failed: ld.status === Loader.Error
    function pick() { const f = files[style]; if (f) ld.setSource(f, { s: s }) }
    onStyleChanged: pick()
    Rectangle { anchors.fill: parent; color: Qt.darker(s.container, 2.2) }
    Loader { id: ld; anchors.fill: parent }
}
