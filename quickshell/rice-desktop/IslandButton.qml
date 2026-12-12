import QtQuick

Item {
    id: button
    property var palette: null
    property string icon: ""
    signal hit()
    width: 34
    height: 34
    Rectangle {
        anchors.fill: parent
        radius: Look.sq ? 0 : width / 2
        color: button.palette ? button.palette.fg : "white"
        opacity: mouse.containsMouse ? 0.1 : 0
        Behavior on opacity { NumberAnimation { duration: 140 } }
    }
    MIcon {
        anchors.centerIn: parent
        size: 20
        filled: true
        name: button.icon
        glyph: ""
        color: button.palette ? button.palette.fg : "white"
    }
    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: button.hit()
    }
}
