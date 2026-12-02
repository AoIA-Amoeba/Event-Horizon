import QtQuick
import "../common"

Rectangle {
    id: card

    default property alias rows: column.data
    property int padding: 4

    implicitHeight: column.implicitHeight + padding * 2
    radius: Theme.radiusCard
    color: Theme.cardBg
    border.width: 1
    border.color: Theme.cardBorder

    Column {
        id: column
        anchors {
            left: parent.left
            right: parent.right
            top: parent.top
            margins: card.padding
        }
        spacing: 0
    }
}
