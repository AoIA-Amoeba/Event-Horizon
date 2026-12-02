import QtQuick
import "../common"

Item {
    id: button

    property string glyph: ""
    property bool close: false

    signal clicked()

    implicitWidth: 44
    implicitHeight: 32

    Rectangle {
        anchors.fill: parent
        radius: 4
        color: button.close && hover.hovered ? Theme.danger
            : hover.hovered ? "#16ffffff" : "transparent"
        Behavior on color { ColorAnimation { duration: 90 } }
    }

    Text {
        anchors.centerIn: parent
        text: button.glyph
        color: Theme.text
        font.family: Theme.iconFont
        font.pixelSize: 12
    }

    HoverHandler { id: hover }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: button.clicked()
    }
}
