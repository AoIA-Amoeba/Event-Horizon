import QtQuick
import "../common"

Flickable {
    id: page

    property var app
    signal navigate(string pageId)

    contentWidth: width
    contentHeight: column.implicitHeight + 56
    boundsBehavior: Flickable.StopAtBounds
    flickableDirection: Flickable.VerticalFlick
    clip: true

    default property alias body: column.data

    Column {
        id: column
        x: 36
        y: 30
        width: Math.min(780, page.width - 72)
        spacing: 16
    }

    Rectangle {
        id: scrollbar
        visible: page.contentHeight > page.height
        width: 5
        radius: 2.5
        color: "#40ffffff"
        opacity: page.moving ? 0.85 : 0.35
        x: page.width - 12
        y: 8 + page.visibleArea.yPosition * (page.height - 16)
        height: Math.max(30, page.visibleArea.heightRatio * (page.height - 16))
        Behavior on opacity { NumberAnimation { duration: 150 } }
    }
}
