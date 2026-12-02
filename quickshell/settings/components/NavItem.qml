import QtQuick
import QtQuick.Layouts
import "../common"

Item {
    id: item

    property string glyph: ""
    property string label: ""
    property bool selected: false

    signal activated()

    implicitHeight: 40

    Rectangle {
        anchors.fill: parent
        anchors.leftMargin: 6
        anchors.rightMargin: 6
        radius: 5
        color: item.selected ? "#16ffffff" : hover.hovered ? "#0dffffff" : "transparent"
        Behavior on color { ColorAnimation { duration: 100 } }
    }

    Rectangle {
        visible: item.selected
        width: 3
        height: 18
        radius: 2
        color: Store.accentColor
        anchors {
            left: parent.left
            leftMargin: 12
            verticalCenter: parent.verticalCenter
        }
    }

    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: 20
        anchors.rightMargin: 14
        spacing: 14

        Text {
            text: item.glyph
            font.family: Theme.iconFont
            font.pixelSize: 15
            color: item.selected ? Store.accentColor : Theme.textMuted
            Layout.alignment: Qt.AlignVCenter
        }

        Text {
            Layout.fillWidth: true
            text: item.label
            color: Theme.text
            font.family: Theme.uiFont
            font.pixelSize: 13
            elide: Text.ElideRight
            Layout.alignment: Qt.AlignVCenter
        }
    }

    HoverHandler { id: hover }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: item.activated()
    }
}
