pragma Singleton
import Quickshell
import Quickshell.Io
import QtQuick

// What the bar asks the system: the Wi-Fi / Bluetooth / Do not disturb switches (rice-services) and the weather, for
// every bar at once. With "Bar on every screen" there is a bar for each screen, and each copy used to start its
// own rice-services every 8 s and its own rice-weather.
Singleton {
    id: svc
    property bool shown: false          // the top bar is on screen
    property bool sideShown: false      // the side bar (VBar) is on screen; only while one of them is, anything is asked
    property bool dockShown: false      // the dock shows Wi-Fi, Bluetooth or notifications (its modules)
    property var state: ({})            // rice-services state
    property var wx: null               // rice-weather json
    property var osIds: []
    property string osName: "Linux"
    property bool recOn: false          // screen recording (shared: every bar shows the same island)
    property real recStart: 0
    property bool micMuted: false
    function refresh() { if (!svcProc.running) svcProc.running = true }
    // after a click: rice-cc writes the new state first (it used to be a 700 ms timer in each bar)
    function refreshSoon() { soon.restart() }
    function refreshWx() { if (!wxProc.running) wxProc.running = true }
    Process {
        id: svcProc
        // only what the bars and the dock show (Wi-Fi, Bluetooth, Do not disturb): 2 small asks instead of ~18 programs
        command: [Quickshell.env("HOME") + "/.local/bin/rice-services", "bar"]
        stdout: StdioCollector { onStreamFinished: { try { svc.state = JSON.parse(text) } catch (e) { } } }
    }
    Process {
        running: true
        command: ["bash", "-c", ". /etc/os-release 2>/dev/null; printf '%s\\n%s\\n' \"$ID $ID_LIKE\" \"${PRETTY_NAME:-${NAME:-Linux}}\""]
        stdout: StdioCollector {
            onStreamFinished: {
                const lines = text.trim().split("\n")
                svc.osIds = (lines[0] || "").toLowerCase().split(/\s+/).filter(function(id) { return id !== "" })
                if (lines[1]) svc.osName = lines[1]
            }
        }
    }
    Timer { interval: 10000; running: svc.shown || svc.sideShown || svc.dockShown; repeat: true; triggeredOnStart: true; onTriggered: svc.refresh() }
    Timer { id: soon; interval: 700; onTriggered: svc.refresh() }
    Process {
        id: wxProc
        command: [Quickshell.env("HOME") + "/.local/bin/rice-weather", "json"]
        stdout: StdioCollector { onStreamFinished: { try { const j = JSON.parse(text.trim().split("\n").pop()); if (j && j.temp !== undefined) svc.wx = j } catch (e) { } } }
    }
}
