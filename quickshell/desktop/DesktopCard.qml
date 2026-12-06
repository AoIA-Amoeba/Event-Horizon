import QtQuick

Rectangle {
    id: root

    property string heading: ""
    property color foreground: "#cdd6f4"
    property color muted: "#a6adc8"
    property color accent: "#89b4fa"
    default property alias content: body.data

    radius: 18
    color: "#ed11111b"
    border.width: 1
    border.color: "#5531344a"
    clip: true

    Text {
        id: title
        anchors.left: parent.left
        anchors.top: parent.top
        anchors.leftMargin: 16
        anchors.topMargin: 13
        text: root.heading
        color: root.muted
        font.family: "JetBrainsMono Nerd Font"
        font.pixelSize: 10
        font.weight: Font.DemiBold
        font.letterSpacing: 0.7
    }

    Item {
        id: body
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: title.bottom
        anchors.bottom: parent.bottom
        anchors.leftMargin: 16
        anchors.rightMargin: 16
        anchors.topMargin: 9
        anchors.bottomMargin: 13
    }
}
