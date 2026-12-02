import QtQuick
import QtQuick.Layouts
import "../common"
import "../components"

Page {
    id: page

    Text {
        text: "Startup apps"
        color: Theme.text
        font.family: Theme.uiFont
        font.pixelSize: 28
        font.weight: Font.DemiBold
    }

    Text {
        width: parent.width
        text: "Programs Hyprland launches when you log in. Turning one off comments out its exec-once line, so it is easy to restore."
        color: Theme.textMuted
        font.family: Theme.uiFont
        font.pixelSize: 13
        wrapMode: Text.WordWrap
    }

    Row {
        spacing: 8

        ActionButton {
            text: "Refresh list"
            onClicked: Store.refreshStartup()
        }

        ActionButton {
            text: "Open Hyprland config"
            onClicked: Store.open("config")
        }
    }

    SectionTitle { text: "Login entries" }

    Card {
        width: parent.width

        Repeater {
            model: Store.startupItems

            SettingRow {
                title: modelData.name
                subtitle: modelData.command
                icon: "\uf135"
                divider: index < Store.startupItems.length - 1

                ToggleSwitch {
                    checked: !modelData.disabled
                    onToggled: Store.toggleStartup(modelData.id)
                }
            }
        }
    }

    Text {
        visible: Store.startupItems.length === 0
        text: Store.loaded ? "No exec-once entries found." : "Reading startup entries…"
        color: Theme.textMuted
        font.family: Theme.uiFont
        font.pixelSize: 13
    }

    Text {
        width: parent.width
        text: "A backup of hyprland.conf is written before every change. Restart your session to apply disabled entries."
        color: Theme.textFaint
        font.family: Theme.uiFont
        font.pixelSize: 12
        wrapMode: Text.WordWrap
    }
}
