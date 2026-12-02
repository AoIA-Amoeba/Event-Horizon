import QtQuick
import QtQuick.Layouts
import "../common"
import "../components"

Page {
    id: page

    readonly property string currentName: Store.wallpaper
        ? String(Store.wallpaper).split("/").pop()
        : "No wallpaper selected"

    Text {
        text: "Wallpaper"
        color: Theme.text
        font.family: Theme.uiFont
        font.pixelSize: 28
        font.weight: Font.DemiBold
    }

    Text {
        width: parent.width
        text: "Pick the view behind your windows. Changes fade in immediately and are restored at login."
        color: Theme.textMuted
        font.family: Theme.uiFont
        font.pixelSize: 13
        wrapMode: Text.WordWrap
    }

    Rectangle {
        width: parent.width
        height: 300
        radius: Theme.radiusCard
        clip: true
        color: "#141416"
        border.width: 1
        border.color: Theme.cardBorder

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
            height: 76
            gradient: Gradient {
                GradientStop { position: 0; color: "transparent" }
                GradientStop { position: 1; color: "#d917171a" }
            }
        }

        Text {
            anchors {
                left: parent.left
                leftMargin: 18
                bottom: parent.bottom
                bottomMargin: 16
            }
            width: parent.width - 36
            text: page.currentName
            color: "#ffffff"
            font.family: Theme.uiFont
            font.pixelSize: 14
            font.weight: Font.Medium
            elide: Text.ElideMiddle
        }

        Rectangle {
            anchors {
                right: parent.right
                top: parent.top
                margins: 14
            }
            width: currentLabel.implicitWidth + 18
            height: 24
            radius: 12
            color: "#9917171a"
            border.width: 1
            border.color: "#33ffffff"

            Text {
                id: currentLabel
                anchors.centerIn: parent
                text: "Current"
                color: "#ffffff"
                font.family: Theme.uiFont
                font.pixelSize: 11
            }
        }
    }

    Row {
        spacing: 8

        ActionButton {
            text: "Open wallpapers folder"
            onClicked: Store.open("wallpapers")
        }

        ActionButton {
            text: "Refresh"
            onClicked: Store.refreshWallpapers()
        }
    }

    SectionTitle { text: "Wallpapers on this device" }

    Text {
        visible: Store.wallpapers.length === 0
        text: Store.loaded ? "No images found in Pictures or Downloads." : "Looking for wallpapers…"
        color: Theme.textMuted
        font.family: Theme.uiFont
        font.pixelSize: 13
    }

    Grid {
        id: grid
        width: parent.width
        columns: 3
        spacing: 12

        Repeater {
            model: Store.wallpapers

            Rectangle {
                id: tile
                width: (grid.width - grid.spacing * (grid.columns - 1)) / grid.columns
                height: 126
                radius: 7
                clip: true
                color: "#141416"
                border.width: tileHover.hovered || modelData.current ? 2 : 1
                border.color: modelData.current ? Store.accentColor
                    : tileHover.hovered ? "#55ffffff" : Theme.cardBorder

                Image {
                    anchors.fill: parent
                    source: Store.fileUrl(modelData.path)
                    fillMode: Image.PreserveAspectCrop
                    asynchronous: true
                    cache: true
                    sourceSize.width: 520
                }

                Rectangle {
                    anchors {
                        left: parent.left
                        right: parent.right
                        bottom: parent.bottom
                    }
                    height: 44
                    gradient: Gradient {
                        GradientStop { position: 0; color: "transparent" }
                        GradientStop { position: 1; color: "#cc141416" }
                    }
                }

                Text {
                    anchors {
                        left: parent.left
                        right: parent.right
                        bottom: parent.bottom
                        margins: 9
                    }
                    text: modelData.name
                    color: "#ffffff"
                    font.family: Theme.uiFont
                    font.pixelSize: 11
                    elide: Text.ElideRight
                }

                HoverHandler { id: tileHover }

                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: Store.applyWallpaper(modelData.path)
                }
            }
        }
    }
}
