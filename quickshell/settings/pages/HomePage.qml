import QtQuick
import QtQuick.Layouts
import "../common"
import "../components"

Page {
    id: page

    function greeting() {
        const hour = new Date().getHours()
        if (hour < 5) return "Good night"
        if (hour < 12) return "Good morning"
        if (hour < 18) return "Good afternoon"
        return "Good evening"
    }

    readonly property string userName: String(Store.systemInfo.user || "terminal")
    readonly property string wallpaperName: Store.wallpaper
        ? String(Store.wallpaper).split("/").pop().replace(/\.[^.]+$/, "")
        : "Not set"

    Text {
        text: "Home"
        color: Theme.text
        font.family: Theme.uiFont
        font.pixelSize: 28
        font.weight: Font.DemiBold
    }

    RowLayout {
        width: parent.width
        spacing: 16

        Rectangle {
            width: 54
            height: 54
            radius: 27
            color: Store.accentSoft
            border.width: 1
            border.color: Qt.rgba(Store.accentColor.r, Store.accentColor.g, Store.accentColor.b, 0.45)

            Text {
                anchors.centerIn: parent
                text: page.userName.charAt(0).toUpperCase()
                color: Store.accentColor
                font.family: Theme.uiFont
                font.pixelSize: 22
                font.weight: Font.DemiBold
            }
        }

        Column {
            Layout.fillWidth: true
            spacing: 1

            Text {
                text: page.greeting()
                color: Theme.textMuted
                font.family: Theme.uiFont
                font.pixelSize: 12
            }

            Text {
                text: page.userName
                color: Theme.text
                font.family: Theme.uiFont
                font.pixelSize: 22
                font.weight: Font.DemiBold
            }
        }
    }

    Rectangle {
        width: parent.width
        height: 170
        radius: Theme.radiusCard
        color: Theme.cardBg
        border.width: 1
        border.color: Theme.cardBorder

        RowLayout {
            anchors.fill: parent
            anchors.margins: 22
            spacing: 24

            Column {
                Layout.fillWidth: true
                Layout.alignment: Qt.AlignVCenter
                spacing: 8

                Text {
                    text: "Make this desktop yours"
                    color: Theme.text
                    font.family: Theme.uiFont
                    font.pixelSize: 20
                    font.weight: Font.DemiBold
                }

                Text {
                    width: parent.width
                    text: "Tune spacing, colors and effects. Everything applies as you change it."
                    color: Theme.textMuted
                    font.family: Theme.uiFont
                    font.pixelSize: 12
                    wrapMode: Text.WordWrap
                }

                Row {
                    topPadding: 4
                    spacing: 8

                    ActionButton {
                        text: "Appearance"
                        primary: true
                        onClicked: page.navigate("appearance")
                    }

                    ActionButton {
                        text: "Change wallpaper"
                        onClicked: page.navigate("wallpaper")
                    }
                }
            }

            Rectangle {
                Layout.alignment: Qt.AlignVCenter
                implicitWidth: 264
                implicitHeight: 126
                radius: 7
                clip: true
                color: "#141416"
                border.width: 1
                border.color: "#26ffffff"

                Image {
                    anchors.fill: parent
                    source: Store.fileUrl(Store.wallpaper)
                    fillMode: Image.PreserveAspectCrop
                    asynchronous: true
                    cache: true
                }

                Rectangle {
                    anchors {
                        left: parent.left
                        right: parent.right
                        bottom: parent.bottom
                    }
                    height: 40
                    gradient: Gradient {
                        GradientStop { position: 0; color: "transparent" }
                        GradientStop { position: 1; color: "#cc17171a" }
                    }
                }

                Text {
                    anchors {
                        left: parent.left
                        leftMargin: 10
                        bottom: parent.bottom
                        bottomMargin: 8
                    }
                    width: parent.width - 20
                    text: page.wallpaperName
                    color: "#ffffff"
                    font.family: Theme.uiFont
                    font.pixelSize: 11
                    elide: Text.ElideMiddle
                }
            }
        }
    }

    SectionTitle { text: "Quick settings" }

    Grid {
        width: parent.width
        columns: 2
        spacing: 12

        QuickCard {
            width: (parent.width - parent.spacing) / 2
            glyph: "\uf1fc"
            title: "Appearance"
            subtitle: "Colors, gaps, blur"
            onActivated: page.navigate("appearance")
        }

        QuickCard {
            width: (parent.width - parent.spacing) / 2
            glyph: "\uf03e"
            title: "Wallpaper"
            subtitle: "Pick a new view"
            onActivated: page.navigate("wallpaper")
        }

        QuickCard {
            width: (parent.width - parent.spacing) / 2
            glyph: "\uf11c"
            title: "Keyboard shortcuts"
            subtitle: "Every keybinding, searchable"
            onActivated: page.navigate("keyboard")
        }

        QuickCard {
            width: (parent.width - parent.spacing) / 2
            glyph: "\uf109"
            title: "System"
            subtitle: "Device info and maintenance"
            onActivated: page.navigate("system")
        }
    }

    SectionTitle { text: "At a glance" }

    Card {
        width: parent.width

        SettingRow {
            title: "Top bar"
            subtitle: Store.systemInfo.bar_running ? "Waybar is running" : "Waybar is not running"
            icon: "\uf108"

            Row {
                spacing: 7
                Rectangle {
                    width: 8
                    height: 8
                    radius: 4
                    anchors.verticalCenter: parent.verticalCenter
                    color: Store.systemInfo.bar_running ? "#a6e3a1" : "#f38ba8"
                }
                Text {
                    text: Store.systemInfo.bar_running ? "Running" : "Stopped"
                    color: Theme.textMuted
                    font.family: Theme.uiFont
                    font.pixelSize: 12
                    anchors.verticalCenter: parent.verticalCenter
                }
            }
        }

        SettingRow {
            title: "Dynamic island"
            subtitle: Store.systemInfo.island_running ? "Quickshell island is running" : "Island is not running"
            icon: "\uf0c2"

            Row {
                spacing: 7
                Rectangle {
                    width: 8
                    height: 8
                    radius: 4
                    anchors.verticalCenter: parent.verticalCenter
                    color: Store.systemInfo.island_running ? "#a6e3a1" : "#f38ba8"
                }
                Text {
                    text: Store.systemInfo.island_running ? "Running" : "Stopped"
                    color: Theme.textMuted
                    font.family: Theme.uiFont
                    font.pixelSize: 12
                    anchors.verticalCenter: parent.verticalCenter
                }
            }
        }

        SettingRow {
            title: "Wallpaper"
            subtitle: page.wallpaperName
            icon: "\uf03e"
            clickable: true
            onActivated: page.navigate("wallpaper")
        }

        SettingRow {
            title: "Hyprland"
            subtitle: String(Store.systemInfo.hyprland || "Checking…").split(" built")[0]
            icon: "\uf109"
            divider: false
        }
    }
}
