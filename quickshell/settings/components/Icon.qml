import QtQuick
import "../common"

Text {
    property string glyph: ""

    text: glyph
    font.family: Theme.iconFont
    font.pixelSize: 16
    color: Theme.textMuted
    horizontalAlignment: Text.AlignHCenter
    verticalAlignment: Text.AlignVCenter
}
