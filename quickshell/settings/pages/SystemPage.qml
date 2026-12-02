import QtQuick
import QtQuick.Layouts
import "../common"
import "../components"

Page {
    id: page

    readonly property var info: Store.systemInfo

    Text {
        text: "System"
        color: Theme.text
        font.family: Theme.uiFont
        font.pixelSize: 28
        font.weight: Font.DemiBold
    }

    Text {
        width: parent.width
        text: "What this machine is running, and the handful of actions that keep the desktop healthy."
        color: Theme.textMuted
        font.family: Theme.uiFont
        font.pixelSize: 13
        wrapMode: Text.WordWrap
    }

    SectionTitle { text: "Device" }

    Card {
        width: parent.width

        SettingRow {
            title: "Device name"
            subtitle: page.info.hostname || "…"
            icon: "\uf109"
        }

        SettingRow {
            title: "Processor"
            subtitle: page.info.cpu || "…"
            icon: "\uf085"
        }

        SettingRow {
            title: "Memory"
            subtitle: page.info.memory || "…"
            icon: "\uf1c0"
        }

        SettingRow {
            title: "Display"
            subtitle: (page.info.resolution || "…") + "  ·  " + (page.info.refresh || "")
            icon: "\uf108"
            divider: false
        }
    }

    SectionTitle { text: "Software" }

    Card {
        width: parent.width

        SettingRow {
            title: "Operating system"
            subtitle: page.info.os || "Arch Linux"
            icon: "\uf17c"
        }

        SettingRow {
            title: "Kernel"
            subtitle: page.info.kernel || "…"
            icon: "\uf0ad"
        }

        SettingRow {
            title: "Hyprland"
            subtitle: String(page.info.hyprland || "…").split(" built")[0]
            icon: "\uf108"
        }

        SettingRow {
            title: "Quickshell"
            subtitle: page.info.quickshell || "…"
            icon: "\uf0c2"
        }

        SettingRow {
            title: "Shell"
            subtitle: page.info.shell || "…"
            icon: "\uf120"
        }

        SettingRow {
            title: "Uptime"
            subtitle: page.info.uptime || "…"
            icon: "\uf017"
            divider: false
        }
    }

    SectionTitle { text: "Maintenance" }

    Card {
        width: parent.width

        SettingRow {
            title: "Reload Hyprland"
            subtitle: "Re-read hyprland.conf and the settings include"
            icon: "\uf021"

            ActionButton {
                text: "Reload"
                compact: true
                onClicked: Store.restart("hypr")
            }
        }

        SettingRow {
            title: "Restart the top bar"
            subtitle: "Waybar picks up config and style changes"
            icon: "\uf108"

            ActionButton {
                text: "Restart"
                compact: true
                onClicked: Store.restart("bar")
            }
        }

        SettingRow {
            title: "Restart the island"
            subtitle: "Quickshell reloads the dynamic island"
            icon: "\uf0c2"

            ActionButton {
                text: "Restart"
                compact: true
                onClicked: Store.restart("island")
            }
        }

        SettingRow {
            title: "Config folders"
            subtitle: "~/.config/hypr and ~/.config/quickshell"
            icon: "\uf07b"
            divider: false

            Row {
                spacing: 6
                ActionButton {
                    text: "Hypr"
                    compact: true
                    onClicked: Store.open("config")
                }
                ActionButton {
                    text: "Quickshell"
                    compact: true
                    onClicked: Store.open("quickshell")
                }
            }
        }
    }

    Row {
        spacing: 8

        ActionButton {
            text: "Refresh"
            onClicked: Store.refreshSystem()
        }
    }
}
