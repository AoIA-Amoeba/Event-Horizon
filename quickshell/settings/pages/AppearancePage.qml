import QtQuick
import QtQuick.Layouts
import "../common"
import "../components"

Page {
    id: page

    Text {
        text: "Appearance"
        color: Theme.text
        font.family: Theme.uiFont
        font.pixelSize: 28
        font.weight: Font.DemiBold
    }

    Text {
        width: parent.width
        text: "Personalize colors, spacing and effects. Changes apply to your desktop as you make them."
        color: Theme.textMuted
        font.family: Theme.uiFont
        font.pixelSize: 13
        wrapMode: Text.WordWrap
    }

    SectionTitle { text: "Colors" }

    Card {
        width: parent.width

        SettingRow {
            title: "Accent color"
            subtitle: "Used for window borders, switches and highlights"
            icon: "\uf1fc"
            divider: false

            Row {
                spacing: 8

                Repeater {
                    model: Store.accents

                    Item {
                        width: 26
                        height: 26

                        Rectangle {
                            anchors.fill: parent
                            radius: 13
                            color: "#" + modelData
                            border.width: Store.value("accent", "") === modelData ? 2 : 0
                            border.color: "#ffffff"

                            Rectangle {
                                anchors.centerIn: parent
                                width: 6
                                height: 6
                                radius: 3
                                visible: Store.value("accent", "") === modelData
                                color: "#ffffff"
                            }
                        }

                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: Store.setValue("accent", modelData)
                        }
                    }
                }
            }
        }
    }

    SectionTitle { text: "Window layout" }

    Card {
        width: parent.width

        SliderRow {
            title: "Inner gaps"
            subtitle: "Space between windows in a group"
            from: 0
            to: 40
            stepSize: 1
            value: Store.value("gaps_in", 5)
            suffix: " px"
            onPreviewed: Store.previewValue("gaps_in", value)
            onCommitted: Store.setValue("gaps_in", value)
        }

        SliderRow {
            title: "Outer gaps"
            subtitle: "Space between windows and the screen edge"
            from: 0
            to: 80
            stepSize: 1
            value: Store.value("gaps_out", 5)
            suffix: " px"
            onPreviewed: Store.previewValue("gaps_out", value)
            onCommitted: Store.setValue("gaps_out", value)
        }

        SliderRow {
            title: "Border size"
            subtitle: "Thickness of the active window outline"
            from: 0
            to: 12
            stepSize: 1
            value: Store.value("border_size", 2)
            suffix: " px"
            onPreviewed: Store.previewValue("border_size", value)
            onCommitted: Store.setValue("border_size", value)
        }

        SliderRow {
            title: "Corner rounding"
            subtitle: "How round your windows are"
            from: 0
            to: 40
            stepSize: 1
            value: Store.value("rounding", 10)
            suffix: " px"
            divider: false
            onPreviewed: Store.previewValue("rounding", value)
            onCommitted: Store.setValue("rounding", value)
        }
    }

    SectionTitle { text: "Effects" }

    Card {
        width: parent.width

        SettingRow {
            title: "Blur"
            subtitle: "Frosted glass behind translucent windows"
            icon: "\uf0c2"

            ToggleSwitch {
                checked: Store.value("blur_enabled", true)
                onToggled: Store.setValue("blur_enabled", value)
            }
        }

        SliderRow {
            title: "Blur strength"
            subtitle: "Noise size used by the blur"
            from: 1
            to: 20
            stepSize: 1
            value: Store.value("blur_size", 3)
            enabled: Store.value("blur_enabled", true)
            opacity: enabled ? 1 : 0.45
            onPreviewed: Store.previewValue("blur_size", value)
            onCommitted: Store.setValue("blur_size", value)
        }

        SliderRow {
            title: "Blur passes"
            subtitle: "More passes means a smoother blur"
            from: 1
            to: 6
            stepSize: 1
            value: Store.value("blur_passes", 3)
            enabled: Store.value("blur_enabled", true)
            opacity: enabled ? 1 : 0.45
            onPreviewed: Store.previewValue("blur_passes", value)
            onCommitted: Store.setValue("blur_passes", value)
        }

        SettingRow {
            title: "Animations"
            subtitle: "Window open, close and workspace motion"
            icon: "\uf021"

            ToggleSwitch {
                checked: Store.value("animations", true)
                onToggled: Store.setValue("animations", value)
            }
        }

        SliderRow {
            title: "Focused window opacity"
            subtitle: "Lets the wallpaper show through your active window"
            from: 0.5
            to: 1.0
            stepSize: 0.05
            decimals: 2
            value: Store.value("active_opacity", 1.0)
            onPreviewed: Store.previewValue("active_opacity", value)
            onCommitted: Store.setValue("active_opacity", value)
        }

        SliderRow {
            title: "Unfocused window opacity"
            subtitle: "Dim everything that is not in focus"
            from: 0.5
            to: 1.0
            stepSize: 0.05
            decimals: 2
            value: Store.value("inactive_opacity", 1.0)
            divider: false
            onPreviewed: Store.previewValue("inactive_opacity", value)
            onCommitted: Store.setValue("inactive_opacity", value)
        }
    }

    Row {
        spacing: 8
        topPadding: 2

        ActionButton {
            text: "Reset to defaults"
            onClicked: Store.resetValues()
        }
    }
}
