import QtQuick
import QtQuick.Layouts
import "../common"
import "../components"

Page {
    id: page

    Text {
        text: "Top bar, island & taskbar"
        color: Theme.text
        font.family: Theme.uiFont
        font.pixelSize: 28
        font.weight: Font.DemiBold
    }

    Text {
        width: parent.width
        text: "The status bar, dynamic island and taskbar run as separate pieces. Control what is shown here, then restart a service after editing its config."
        color: Theme.textMuted
        font.family: Theme.uiFont
        font.pixelSize: 13
        wrapMode: Text.WordWrap
    }

    SectionTitle { text: "Top bar" }

    Card {
        width: parent.width

        SettingRow {
            title: "Waybar"
            subtitle: "Workspaces, clock and system status"
            icon: "\uf108"

            StatusPill { online: Store.systemInfo.bar_running === true }
        }

        SettingRow {
            title: "Bar configuration"
            subtitle: "~/.config/waybar"
            icon: "\uf07b"

            Row {
                spacing: 6
                ActionButton {
                    text: "Open"
                    compact: true
                    onClicked: Store.open("bar")
                }
                ActionButton {
                    text: "Restart"
                    compact: true
                    primary: true
                    onClicked: Store.restart("bar")
                }
            }
        }

        SettingRow {
            title: "Restart the bar"
            subtitle: "Useful after editing config.jsonc or style.css"
            icon: "\uf021"
            divider: false

            ActionButton {
                text: "Restart now"
                compact: true
                onClicked: Store.restart("bar")
            }
        }
    }

    SectionTitle { text: "Taskbar" }

    Card {
        width: parent.width

        SettingRow {
            title: "Show the taskbar"
            subtitle: "Minimal window strip at the bottom; toggle it from the island"
            icon: "\uf108"
            divider: false

            ToggleSwitch {
                checked: Store.value("taskbar", true)
                onToggled: Store.setValue("taskbar", value)
            }
        }
    }

    SectionTitle { text: "Dynamic island" }

    Card {
        width: parent.width

        SettingRow {
            title: "Quickshell island"
            subtitle: "The pill that expands into panels"
            icon: "\uf0c2"

            StatusPill { online: Store.systemInfo.island_running === true }
        }

        SettingRow {
            title: "Island configuration"
            subtitle: "~/.config/quickshell/island"
            icon: "\uf07b"

            Row {
                spacing: 6
                ActionButton {
                    text: "Open"
                    compact: true
                    onClicked: Store.open("island")
                }
                ActionButton {
                    text: "Restart"
                    compact: true
                    primary: true
                    onClicked: Store.restart("island")
                }
            }
        }

        SettingRow {
            title: "Restart the island"
            subtitle: "Reloads island QML without touching the bar"
            icon: "\uf021"
            divider: false

            ActionButton {
                text: "Restart now"
                compact: true
                onClicked: Store.restart("island")
            }
        }
    }

    SectionTitle { text: "Island panels" }

    Card {
        width: parent.width

        Item {
            width: parent.width
            implicitHeight: chips.implicitHeight + 24

            Flow {
                id: chips
                anchors {
                    left: parent.left
                    right: parent.right
                    top: parent.top
                    margins: 14
                }
                spacing: 8

                Repeater {
                    model: ["Launcher", "Music", "Wi-Fi", "Bluetooth", "Battery",
                            "Brightness", "Volume", "Timer", "System", "Displays", "Weather", "Record"]

                    Rectangle {
                        width: chipLabel.implicitWidth + 20
                        height: 26
                        radius: 13
                        color: "#12ffffff"
                        border.width: 1
                        border.color: "#1fffffff"

                        Text {
                            id: chipLabel
                            anchors.centerIn: parent
                            text: modelData
                            color: Theme.textMuted
                            font.family: Theme.uiFont
                            font.pixelSize: 12
                        }
                    }
                }
            }
        }
    }

    Text {
        width: parent.width
        text: "Panels are part of the island itself. Open its folder to add or change what the pill can become."
        color: Theme.textFaint
        font.family: Theme.uiFont
        font.pixelSize: 12
        wrapMode: Text.WordWrap
    }
}
