import QtQuick
import QtQuick.Layouts
import "../common"

Item {
    id: row

    property string icon: ""
    property string title: ""
    property string subtitle: ""
    property bool clickable: false
    property bool divider: true

    default property alias control: controlSlot.data

    signal activated()

    implicitHeight: row.subtitle === "" ? 54 : 66
    width: parent ? parent.width : 0

    Rectangle {
        anchors.fill: parent
        radius: 6
        color: row.clickable && hover.hovered ? Theme.cardHover : "transparent"
        Behavior on color { ColorAnimation { duration: 100 } }
    }

    MouseArea {
        anchors.fill: parent
        enabled: row.clickable
        cursorShape: row.clickable ? Qt.PointingHandCursor : Qt.ArrowCursor
        onClicked: row.activated()
    }

    HoverHandler { id: hover }

    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: 16
        anchors.rightMargin: 16
        spacing: 14

        Icon {
            glyph: row.icon
            visible: row.icon !== ""
            font.pixelSize: 17
            Layout.alignment: Qt.AlignVCenter
        }

        Column {
            Layout.fillWidth: true
            Layout.alignment: Qt.AlignVCenter
            spacing: 2

            Text {
                width: parent.width
                text: row.title
                color: Theme.text
                font.family: Theme.uiFont
                font.pixelSize: 14
                elide: Text.ElideRight
            }

            Text {
                width: parent.width
                visible: row.subtitle !== ""
                text: row.subtitle
                color: Theme.textMuted
                font.family: Theme.uiFont
                font.pixelSize: 12
                elide: Text.ElideRight
            }
        }

        Item {
            id: controlSlot
            Layout.alignment: Qt.AlignVCenter
            implicitWidth: childrenRect.width
            implicitHeight: childrenRect.height
        }
    }

    Rectangle {
        visible: row.divider
        anchors {
            left: parent.left
            right: parent.right
            bottom: parent.bottom
            leftMargin: row.icon !== "" ? 50 : 16
            rightMargin: 16
        }
        height: 1
        color: Theme.divider
    }
}
