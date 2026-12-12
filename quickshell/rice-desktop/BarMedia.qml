import Quickshell
import QtQuick

Text {
    id: media
    property var host: null
    readonly property bool shown: host.track !== ""
    property string keep: ""
    height: host.barH
    width: Math.min(implicitWidth, 220)
    elide: Text.ElideRight
    verticalAlignment: Text.AlignVCenter
    text: "\u266a  " + keep
    color: host.dim
    font.family: Fonts.main
    font.pixelSize: 12
    Component.onCompleted: keep = host.track
    Connections { target: media.host; function onTrackChanged() { if (media.host.track !== "") media.keep = media.host.track } }
}
