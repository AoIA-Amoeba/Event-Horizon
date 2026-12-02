import QtQuick
import "../common"

Item {
    id: toggle

    property bool checked: false

    signal toggled(bool value)

    implicitWidth: 40
    implicitHeight: 20

    Rectangle {
        id: track
        anchors.fill: parent
        radius: height / 2
        color: toggle.checked ? Store.accentColor : "transparent"
        border.width: 1
        border.color: toggle.checked ? Store.accentColor : "#8d8d8d"
        Behavior on color { ColorAnimation { duration: 120 } }
        Behavior on border.color { ColorAnimation { duration: 120 } }
    }

    Rectangle {
        id: knob
        width: 12
        height: 12
        radius: 6
        y: 4
        x: toggle.checked ? toggle.width - width - 4 : 4
        color: toggle.checked ? Theme.knob : "#ffffff"
        Behavior on x {
            NumberAnimation { duration: 130; easing.type: Easing.OutCubic }
        }
        Behavior on color { ColorAnimation { duration: 120 } }
    }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: toggle.toggled(!toggle.checked)
    }
}
