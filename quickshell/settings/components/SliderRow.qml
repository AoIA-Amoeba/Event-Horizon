import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import "../common"

Item {
    id: row

    property string title: ""
    property string subtitle: ""
    property real from: 0
    property real to: 100
    property real stepSize: 1
    property real value: 0
    property int decimals: 0
    property string suffix: ""
    property bool divider: true

    signal previewed(real value)
    signal committed(real value)

    implicitHeight: row.subtitle === "" ? 58 : 70
    width: parent ? parent.width : 0

    Rectangle {
        anchors.fill: parent
        radius: 6
        color: "transparent"
    }

    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: 16
        anchors.rightMargin: 16
        spacing: 16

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

        Text {
            Layout.alignment: Qt.AlignVCenter
            Layout.preferredWidth: 48
            horizontalAlignment: Text.AlignRight
            text: row.value.toFixed(row.decimals) + row.suffix
            color: Theme.textMuted
            font.family: Theme.uiFont
            font.pixelSize: 13
        }

        Slider {
            id: slider
            Layout.alignment: Qt.AlignVCenter
            Layout.preferredWidth: 190
            from: row.from
            to: row.to
            stepSize: row.stepSize
            value: row.value
            snapMode: Slider.SnapAlways

            Binding {
                target: slider
                property: "value"
                value: row.value
                when: !slider.pressed
                restoreMode: Binding.RestoreBindingOrValue
            }

            background: Rectangle {
                x: slider.leftPadding
                y: slider.topPadding + slider.availableHeight / 2 - height / 2
                width: slider.availableWidth
                height: 4
                radius: 2
                color: "#33ffffff"

                Rectangle {
                    width: slider.visualPosition * parent.width
                    height: parent.height
                    radius: 2
                    color: Store.accentColor
                }
            }

            handle: Rectangle {
                x: slider.leftPadding + slider.visualPosition * (slider.availableWidth - width)
                y: slider.topPadding + slider.availableHeight / 2 - height / 2
                width: 16
                height: 16
                radius: 8
                color: "#ffffff"
                border.width: 2
                border.color: Store.accentColor
            }

            onMoved: {
                if (!throttle.running) {
                    row.previewed(value)
                    throttle.start()
                }
            }

            onPressedChanged: {
                if (!pressed) {
                    throttle.stop()
                    row.committed(value)
                }
            }
        }
    }

    Timer {
        id: throttle
        interval: 70
        repeat: false
        onTriggered: row.previewed(slider.value)
    }

    Rectangle {
        visible: row.divider
        anchors {
            left: parent.left
            right: parent.right
            bottom: parent.bottom
            leftMargin: 16
            rightMargin: 16
        }
        height: 1
        color: Theme.divider
    }
}
