import QtQuick
import "../common"

Row {
    id: pill

    property bool online: false
    property string onlineText: "Running"
    property string offlineText: "Stopped"

    spacing: 7

    Rectangle {
        width: 8
        height: 8
        radius: 4
        anchors.verticalCenter: parent.verticalCenter
        color: pill.online ? "#a6e3a1" : "#f38ba8"
    }

    Text {
        text: pill.online ? pill.onlineText : pill.offlineText
        color: Theme.textMuted
        font.family: Theme.uiFont
        font.pixelSize: 12
        anchors.verticalCenter: parent.verticalCenter
    }
}
