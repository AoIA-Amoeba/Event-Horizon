import QtQuick
import QtQuick.Controls
import "../common"

Item {
    id: search

    property string placeholder: "Find a setting"
    property alias text: field.text

    signal edited()

    implicitHeight: 34

    Rectangle {
        anchors.fill: parent
        radius: 5
        color: hover.hovered ? "#14ffffff" : "#0bffffff"
        border.width: 1
        border.color: field.activeFocus ? Store.accentColor : "#1fffffff"
        Behavior on border.color { ColorAnimation { duration: 100 } }
    }

    HoverHandler { id: hover }

    Icon {
        anchors {
            left: parent.left
            leftMargin: 11
            verticalCenter: parent.verticalCenter
        }
        glyph: "\uf002"
        font.pixelSize: 13
        color: Theme.textFaint
    }

    TextField {
        id: field
        anchors.fill: parent
        anchors.leftMargin: 32
        anchors.rightMargin: 8
        placeholderText: search.placeholder
        placeholderTextColor: Theme.textFaint
        color: Theme.text
        font.family: Theme.uiFont
        font.pixelSize: 13
        selectionColor: Store.accentColor
        selectedTextColor: "#111111"
        background: Item {}
        onTextChanged: search.edited()
        Keys.onEscapePressed: field.text = ""
    }
}
