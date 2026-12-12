import QtQuick

Item {
    id: tab
    property var palette: null
    property string label: ""
    property string icon: ""
    property bool selected: false
    signal hit()
    width: visible ? row.implicitWidth + 28 : 0
    height: parent ? parent.height : 30
    Row {
        id: row
        anchors.centerIn: parent
        spacing: 6
        MIcon {
            anchors.verticalCenter: parent.verticalCenter
            size: 16
            filled: tab.selected
            name: tab.icon
            glyph: ""
            color: tab.selected ? (tab.palette ? tab.palette.inkPrimary : "black") : (tab.palette ? tab.palette.fg : "white")
        }
        Text {
            anchors.verticalCenter: parent.verticalCenter
            text: tab.label
            font.family: Fonts.main
            font.pixelSize: 13
            font.weight: Font.Medium
            color: tab.selected ? (tab.palette ? tab.palette.inkPrimary : "black") : (tab.palette ? tab.palette.fg : "white")
            Behavior on color { ColorAnimation { duration: 200 } }
        }
    }
    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: tab.hit()
    }
}
