import QtQuick
import "../common"

Rectangle {
    id: button

    property string text: ""
    property bool primary: false
    property bool compact: false
    property bool danger: false

    signal clicked()

    implicitWidth: label.implicitWidth + (button.compact ? 20 : 30)
    implicitHeight: button.compact ? 28 : 32
    radius: Theme.radiusControl
    color: button.primary ? Store.accentColor
        : button.danger && hover.hovered ? Theme.danger
        : hover.hovered ? "#1fffffff"
        : "#0dffffff"
    border.width: button.primary ? 0 : 1
    border.color: "#26ffffff"

    Behavior on color { ColorAnimation { duration: 100 } }

    HoverHandler { id: hover }

    Text {
        id: label
        anchors.centerIn: parent
        text: button.text
        color: button.primary ? "#101418" : Theme.text
        font.family: Theme.uiFont
        font.pixelSize: button.compact ? 12 : 13
        font.weight: Font.Medium
    }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: button.clicked()
    }
}
