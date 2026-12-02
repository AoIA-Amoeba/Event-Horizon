import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import Quickshell
import Quickshell.Io
import "common"
import "components"
import "pages"

ShellRoot {
    id: shell

    FloatingWindow {
        id: win

        title: "Settings"
        visible: true
        color: "transparent"
        implicitWidth: 1080
        implicitHeight: 680
        minimumSize: Qt.size(940, 580)

        property string page: "home"
        property string search: ""
        property string toast: ""

        readonly property var pageOrder: ["home", "appearance", "wallpaper", "bar",
                                          "keyboard", "startup", "system", "about"]

        readonly property int contentIndex: win.search !== ""
            ? 8 : Math.max(0, win.pageOrder.indexOf(win.page))

        readonly property var navModel: [
            { id: "home", label: "Home", icon: "\uf015" },
            { id: "appearance", label: "Appearance", icon: "\uf1fc" },
            { id: "wallpaper", label: "Wallpaper", icon: "\uf03e" },
            { id: "bar", label: "Bar & island", icon: "\uf108" },
            { id: "keyboard", label: "Keyboard", icon: "\uf11c" },
            { id: "startup", label: "Startup apps", icon: "\uf135" },
            { id: "system", label: "System", icon: "\uf109" },
            { id: "about", label: "About", icon: "\uf05a" }
        ]

        readonly property var searchEntries: [
            { page: "appearance", title: "Accent color", subtitle: "Color for borders and highlights", icon: "\uf1fc", keywords: "colour theme blue purple pink" },
            { page: "appearance", title: "Inner gaps", subtitle: "Space between windows", icon: "\uf1fc", keywords: "spacing layout" },
            { page: "appearance", title: "Outer gaps", subtitle: "Space around the screen edge", icon: "\uf1fc", keywords: "spacing layout" },
            { page: "appearance", title: "Border size", subtitle: "Thickness of the window outline", icon: "\uf1fc", keywords: "outline" },
            { page: "appearance", title: "Corner rounding", subtitle: "How round windows are", icon: "\uf1fc", keywords: "radius corners" },
            { page: "appearance", title: "Blur", subtitle: "Frosted glass behind windows", icon: "\uf0c2", keywords: "transparency effects glass" },
            { page: "appearance", title: "Animations", subtitle: "Window and workspace motion", icon: "\uf021", keywords: "motion speed" },
            { page: "appearance", title: "Window opacity", subtitle: "Let the wallpaper show through", icon: "\uf0c2", keywords: "transparent opacity" },
            { page: "wallpaper", title: "Change wallpaper", subtitle: "Pick the view behind your windows", icon: "\uf03e", keywords: "background image picture" },
            { page: "bar", title: "Top bar", subtitle: "Restart or open Waybar", icon: "\uf108", keywords: "waybar status bar" },
            { page: "bar", title: "Dynamic island", subtitle: "Restart or open the island", icon: "\uf0c2", keywords: "quickshell pill" },
            { page: "keyboard", title: "Keyboard shortcuts", subtitle: "Search every keybinding", icon: "\uf11c", keywords: "keys bind super" },
            { page: "startup", title: "Startup apps", subtitle: "Programs launched at login", icon: "\uf135", keywords: "autostart exec-once login" },
            { page: "system", title: "System information", subtitle: "Device, software and uptime", icon: "\uf109", keywords: "kernel about memory cpu" },
            { page: "system", title: "Reload Hyprland", subtitle: "Re-read the configuration", icon: "\uf021", keywords: "restart refresh" },
            { page: "about", title: "About", subtitle: "Version, files and links", icon: "\uf05a", keywords: "version license repository" }
        ]

        function navigateTo(id) {
            win.search = ""
            win.page = id
            navSearch.text = ""
        }

        function showToast(text) {
            win.toast = text
            toastTimer.restart()
        }

        Connections {
            target: Store
            function onNotice(text) { win.showToast(text) }
        }

        Timer {
            id: toastTimer
            interval: 2300
            onTriggered: win.toast = ""
        }

        Shortcut {
            sequence: "Escape"
            context: Qt.WindowShortcut
            onActivated: Qt.quit()
        }

        Rectangle {
            anchors.fill: parent
            radius: 10
            color: Theme.windowBg
            border.width: 1
            border.color: "#33ffffff"
            clip: true

            // ---------------------------------------------------------------- //
            // title bar
            // ---------------------------------------------------------------- //

            Rectangle {
                id: titleBar
                width: parent.width
                height: 44
                color: "transparent"

                MouseArea {
                    anchors.fill: parent
                    onPressed: win.startSystemMove()
                }

                RowLayout {
                    anchors {
                        left: parent.left
                        leftMargin: 14
                        verticalCenter: parent.verticalCenter
                    }
                    spacing: 9

                    Rectangle {
                        width: 22
                        height: 22
                        radius: 6
                        color: Store.accentColor

                        Text {
                            anchors.centerIn: parent
                            text: "\uf013"
                            color: "#101418"
                            font.family: Theme.iconFont
                            font.pixelSize: 12
                        }
                    }

                    Text {
                        text: "Settings"
                        color: Theme.text
                        font.family: Theme.uiFont
                        font.pixelSize: 12
                        font.weight: Font.Medium
                    }
                }

                Row {
                    anchors {
                        right: parent.right
                        top: parent.top
                    }
                    height: titleBar.height

                    WindowButton {
                        glyph: "\uf068"
                        onClicked: win.minimized = true
                    }

                    WindowButton {
                        glyph: "\uf00d"
                        close: true
                        onClicked: Qt.quit()
                    }
                }
            }

            // ---------------------------------------------------------------- //
            // sidebar
            // ---------------------------------------------------------------- //

            Rectangle {
                id: sidebar
                width: 264
                anchors {
                    top: titleBar.bottom
                    left: parent.left
                    bottom: parent.bottom
                }
                color: Theme.sidebarBg

                Rectangle {
                    anchors {
                        right: parent.right
                        top: parent.top
                        bottom: parent.bottom
                    }
                    width: 1
                    color: Theme.divider
                }

                SearchBox {
                    id: navSearch
                    anchors {
                        top: parent.top
                        topMargin: 6
                        left: parent.left
                        leftMargin: 14
                        right: parent.right
                        rightMargin: 14
                    }
                    placeholder: "Find a setting"
                    onEdited: win.search = text
                }

                Column {
                    id: navColumn
                    anchors {
                        top: navSearch.bottom
                        topMargin: 10
                        left: parent.left
                        right: parent.right
                    }
                    spacing: 1

                    Repeater {
                        model: win.navModel

                        NavItem {
                            width: navColumn.width
                            glyph: modelData.icon
                            label: modelData.label
                            selected: win.page === modelData.id && win.search === ""
                            onActivated: win.navigateTo(modelData.id)
                        }
                    }
                }

                Row {
                    id: userRow
                    anchors {
                        left: parent.left
                        leftMargin: 18
                        right: parent.right
                        rightMargin: 14
                        bottom: parent.bottom
                        bottomMargin: 14
                    }
                    spacing: 10

                    Rectangle {
                        width: 30
                        height: 30
                        radius: 15
                        color: Store.accentSoft
                        border.width: 1
                        border.color: Qt.rgba(Store.accentColor.r, Store.accentColor.g, Store.accentColor.b, 0.4)

                        Text {
                            anchors.centerIn: parent
                            text: String(Store.systemInfo.user || "terminal").charAt(0).toUpperCase()
                            color: Store.accentColor
                            font.family: Theme.uiFont
                            font.pixelSize: 13
                            font.weight: Font.DemiBold
                        }
                    }

                    Column {
                        width: parent.width - 40
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: 1

                        Text {
                            width: parent.width
                            text: Store.systemInfo.user || "terminal"
                            color: Theme.text
                            font.family: Theme.uiFont
                            font.pixelSize: 12
                            elide: Text.ElideRight
                        }

                        Text {
                            width: parent.width
                            text: Store.systemInfo.hostname || ""
                            color: Theme.textFaint
                            font.family: Theme.uiFont
                            font.pixelSize: 11
                            elide: Text.ElideRight
                        }
                    }
                }
            }

            // ---------------------------------------------------------------- //
            // content
            // ---------------------------------------------------------------- //

            StackLayout {
                id: stack
                anchors {
                    top: titleBar.bottom
                    left: sidebar.right
                    right: parent.right
                    bottom: parent.bottom
                }
                currentIndex: win.contentIndex

                HomePage {
                    app: win
                    onNavigate: win.navigateTo(pageId)
                }

                AppearancePage {
                    app: win
                    onNavigate: win.navigateTo(pageId)
                }

                WallpaperPage {
                    app: win
                    onNavigate: win.navigateTo(pageId)
                }

                BarPage {
                    app: win
                    onNavigate: win.navigateTo(pageId)
                }

                KeyboardPage {
                    app: win
                    onNavigate: win.navigateTo(pageId)
                }

                StartupPage {
                    app: win
                    onNavigate: win.navigateTo(pageId)
                }

                SystemPage {
                    app: win
                    onNavigate: win.navigateTo(pageId)
                }

                AboutPage {
                    app: win
                    onNavigate: win.navigateTo(pageId)
                }

                SearchPage {
                    app: win
                    query: win.search
                    entries: win.searchEntries
                    onNavigate: win.navigateTo(pageId)
                }
            }

            // ---------------------------------------------------------------- //
            // toast
            // ---------------------------------------------------------------- //

            Rectangle {
                id: toast
                visible: win.toast !== ""
                opacity: visible ? 1 : 0
                anchors {
                    right: parent.right
                    bottom: parent.bottom
                    rightMargin: 24
                    bottomMargin: 22
                }
                width: toastLabel.implicitWidth + 28
                height: 36
                radius: 18
                color: "#f22a2a2d"
                border.width: 1
                border.color: "#2affffff"

                Behavior on opacity { NumberAnimation { duration: 140 } }

                Text {
                    id: toastLabel
                    anchors.centerIn: parent
                    text: win.toast
                    color: Theme.text
                    font.family: Theme.uiFont
                    font.pixelSize: 12
                }
            }
        }

        Component.onCompleted: Store.init()
    }

    IpcHandler {
        target: "settings"

        function openPage(name: string): void {
            win.navigateTo(name)
        }

        function show(): void {
            win.visible = true
        }
    }
}
