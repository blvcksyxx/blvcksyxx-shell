import QtQuick

Item {
    id: ring
    property var palette: null
    property string label: ""
    property real value: 0
    property var temp: null
    property string sub: ""
    property bool none: false
    width: 120
    height: 150
    Behavior on value { NumberAnimation { duration: 600; easing.type: Easing.BezierSpline; easing.bezierCurve: Look.emph } }
    Item {
        width: 104
        height: 104
        anchors.horizontalCenter: parent.horizontalCenter
        WavyArc {
            anchors.fill: parent
            value: ring.none ? 0 : ring.value
            moving: true
            thick: Math.max(4, Look.waveThick)
            color: ring.value > 0.85 ? "#ffb4ab" : (ring.palette ? ring.palette.primary : "white")
            track: ring.palette ? ring.palette.track : "#444"
        }
        Column {
            anchors.centerIn: parent
            spacing: 0
            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                text: ring.none ? "--" : Math.round(ring.value * 100) + "%"
                color: ring.palette ? ring.palette.fg : "white"
                font.family: Fonts.main
                font.pixelSize: 20
                font.weight: Font.DemiBold
            }
            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                text: ring.temp !== null && ring.temp !== undefined ? ring.temp + "°" : ""
                visible: text !== ""
                color: ring.palette ? ring.palette.dim : "#aaa"
                font.family: Fonts.numbers
                font.pixelSize: 11
            }
        }
    }
    Column {
        y: 110
        anchors.horizontalCenter: parent.horizontalCenter
        spacing: 1
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: ring.label
            color: ring.palette ? ring.palette.fg : "white"
            font.family: Fonts.main
            font.pixelSize: 13
            font.weight: Font.Medium
        }
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: ring.sub
            visible: text !== ""
            color: ring.palette ? ring.palette.dim : "#aaa"
            font.family: Fonts.numbers
            font.pixelSize: 10
        }
    }
}
