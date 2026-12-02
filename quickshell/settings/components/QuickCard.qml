import QtQuick
import QtQuick.Layouts
import "../common"

Rectangle {
    id: card

    property string glyph: ""
    property string title: ""
    property string subtitle: ""

    signal activated()

    implicitHeight: 86
    radius: Theme.radiusCard
    color: hover.hovered ? "#14ffffff" : Theme.cardBg
    border.width: 1
    border.color: hover.hovered ? "#26ffffff" : Theme.cardBorder

    Behavior on color { ColorAnimation { duration: 100 } }

    HoverHandler { id: hover }

    Rectangle {
        id: iconBox
        width: 38
        height: 38
        radius: 7
        color: Store.accentSoft
        anchors {
            left: parent.left
            leftMargin: 16
            verticalCenter: parent.verticalCenter
        }

        Text {
            anchors.centerIn: parent
            text: card.glyph
            color: Store.accentColor
            font.family: Theme.iconFont
            font.pixelSize: 17
        }
    }

    Column {
        anchors {
            left: iconBox.right
            leftMargin: 14
            right: chevron.left
            rightMargin: 10
            verticalCenter: parent.verticalCenter
        }
        spacing: 3

        Text {
            width: parent.width
            text: card.title
            color: Theme.text
            font.family: Theme.uiFont
            font.pixelSize: 14
            font.weight: Font.DemiBold
            elide: Text.ElideRight
        }

        Text {
            width: parent.width
            text: card.subtitle
            color: Theme.textMuted
            font.family: Theme.uiFont
            font.pixelSize: 12
            elide: Text.ElideRight
        }
    }

    Text {
        id: chevron
        anchors {
            right: parent.right
            rightMargin: 16
            verticalCenter: parent.verticalCenter
        }
        text: "\uf054"
        color: Theme.textFaint
        font.family: Theme.iconFont
        font.pixelSize: 11
    }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: card.activated()
    }
}
