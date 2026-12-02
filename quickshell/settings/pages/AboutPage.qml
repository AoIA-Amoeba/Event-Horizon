import QtQuick
import QtQuick.Layouts
import "../common"
import "../components"

Page {
    id: page

    RowLayout {
        width: parent.width
        spacing: 18

        Rectangle {
            width: 68
            height: 68
            radius: 16
            color: Store.accentSoft
            border.width: 1
            border.color: Qt.rgba(Store.accentColor.r, Store.accentColor.g, Store.accentColor.b, 0.4)

            Text {
                anchors.centerIn: parent
                text: "\uf013"
                color: Store.accentColor
                font.family: Theme.iconFont
                font.pixelSize: 30
            }
        }

        Column {
            Layout.fillWidth: true
            spacing: 3

            Text {
                text: "Event Horizon Settings"
                color: Theme.text
                font.family: Theme.uiFont
                font.pixelSize: 24
                font.weight: Font.DemiBold
            }

            Text {
                text: "A friendly control room for your Hyprland rice."
                color: Theme.textMuted
                font.family: Theme.uiFont
                font.pixelSize: 13
            }
        }
    }

    SectionTitle { text: "About this app" }

    Card {
        width: parent.width

        SettingRow {
            title: "Version"
            subtitle: "1.0.0"
            icon: "\uf05a"
        }

        SettingRow {
            title: "Part of"
            subtitle: "Event Horizon · a Hyprland desktop on Arch Linux"
            icon: "\uf0ac"
        }

        SettingRow {
            title: "Built with"
            subtitle: "Quickshell 0.3 · Qt Quick · Python"
            icon: "\uf121"
        }

        SettingRow {
            title: "License"
            subtitle: "MIT"
            icon: "\uf0c0"
            divider: false
        }
    }

    SectionTitle { text: "Files" }

    Card {
        width: parent.width

        SettingRow {
            title: "Settings app"
            subtitle: "~/.config/quickshell/settings"
            icon: "\uf07b"
            divider: false

            ActionButton {
                text: "Open"
                compact: true
                onClicked: Store.open("settings")
            }
        }
    }

    SectionTitle { text: "Links" }

    Card {
        width: parent.width

        SettingRow {
            title: "Project repository"
            subtitle: "github.com/AoIA-Amoeba/Event-Horizon"
            icon: "\uf09b"
            clickable: true
            onActivated: Store.open("github")
        }

        SettingRow {
            title: "README"
            subtitle: "How the rice is put together"
            icon: "\uf15c"
            clickable: true
            onActivated: Store.open("readme")
        }

        SettingRow {
            title: "Hyprland documentation"
            subtitle: "wiki.hyprland.org"
            icon: "\uf108"
            clickable: true
            onActivated: Store.open("hyprland-docs")
        }

        SettingRow {
            title: "Quickshell documentation"
            subtitle: "quickshell.org"
            icon: "\uf0c2"
            clickable: true
            divider: false
            onActivated: Store.open("quickshell-docs")
        }
    }

    Text {
        width: parent.width
        text: "Made for a 1366 × 768 laptop, a blue-black wallpaper and a pill that grows into whatever you need."
        color: Theme.textFaint
        font.family: Theme.uiFont
        font.pixelSize: 12
        wrapMode: Text.WordWrap
    }
}
