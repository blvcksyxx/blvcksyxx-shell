import Quickshell
import QtQuick

Item {
    id: clock
    property var host: null
    property var palette: null
    property bool shown: true
    height: host.barH
    width: host.goo ? clockRow.width + 8 : Math.max(timeText.implicitWidth, dateText.implicitWidth) + 12

    Row {
        id: clockRow
        visible: clock.host.goo
        anchors.centerIn: parent
        spacing: 8
        Text {
            anchors.verticalCenter: parent.verticalCenter
            text: clock.host.timeText
            color: clock.palette.inkContainer
            font.family: Fonts.main
            font.pixelSize: 15
            font.weight: Font.DemiBold
        }
        Rectangle {
            anchors.verticalCenter: parent.verticalCenter
            width: 4
            height: 4
            radius: Look.sq ? 0 : 2
            color: clock.palette.inkContainer
            opacity: 0.5
        }
        Text {
            anchors.verticalCenter: parent.verticalCenter
            text: clock.host.dateText
            color: clock.palette.inkContainer
            opacity: 0.8
            font.family: Fonts.main
            font.pixelSize: 13
            font.weight: Font.Medium
        }
    }

    Text {
        id: timeText
        visible: !clock.host.goo
        anchors.centerIn: parent
        text: clock.host.timeText
        color: clock.host.fg
        font.family: Fonts.main
        font.pixelSize: 14
        font.weight: Font.Medium
        opacity: clockMouse.containsMouse ? 0 : 1
        scale: clockMouse.containsMouse ? 0.9 : 1
        Behavior on opacity { NumberAnimation { duration: 160 } }
        Behavior on scale { NumberAnimation { duration: 200; easing.type: Easing.OutCubic } }
    }

    Text {
        id: dateText
        visible: !clock.host.goo
        anchors.centerIn: parent
        text: clock.host.dateText
        color: clock.host.fg
        font.family: Fonts.main
        font.pixelSize: 14
        font.weight: Font.Medium
        opacity: clockMouse.containsMouse ? 1 : 0
        scale: clockMouse.containsMouse ? 1 : 1.1
        Behavior on opacity { NumberAnimation { duration: 160 } }
        Behavior on scale { NumberAnimation { duration: 200; easing.type: Easing.OutCubic } }
    }

    MouseArea {
        id: clockMouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: { Sfx.play("click"); clock.host.run("\"$HOME/.local/bin/rice-dashboard\" open") }
    }
}
