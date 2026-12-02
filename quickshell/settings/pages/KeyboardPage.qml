import QtQuick
import QtQuick.Layouts
import "../common"
import "../components"

Page {
    id: page

    property string query: ""

    readonly property var categories: {
        const order = ["Apps & utilities", "Windows", "Workspaces", "Displays", "Other"]
        const search = page.query.trim().toLowerCase()
        const filtered = Store.keybinds.filter(function(bind) {
            if (!search) return true
            const haystack = (bind.mods.join(" ") + " " + bind.key + " "
                + bind.dispatcher + " " + bind.argument + " " + bind.category).toLowerCase()
            return haystack.includes(search)
        })
        const groups = []
        for (let i = 0; i < order.length; i++) {
            const items = filtered.filter(function(bind) { return bind.category === order[i] })
            if (items.length > 0) groups.push({ name: order[i], items: items })
        }
        return groups
    }

    readonly property int resultCount: {
        let count = 0
        for (let i = 0; i < categories.length; i++) count += categories[i].items.length
        return count
    }

    function readable(bind) {
        const arg = bind.argument
        switch (bind.dispatcher) {
        case "exec":
        case "execr":
            return arg
        case "workspace":
            return "Go to workspace " + arg
        case "movetoworkspace":
            return "Move window to workspace " + arg
        case "movetoworkspacesilent":
            return "Silently move to workspace " + arg
        case "movefocus":
            return "Focus " + ({ l: "left", r: "right", u: "up", d: "down" }[arg] || arg)
        case "movewindow":
            return "Move window " + ({ l: "left", r: "right", u: "up", d: "down" }[arg] || arg)
        case "resizeactive":
            return "Resize window " + arg
        case "togglefloating":
            return "Toggle floating"
        case "fullscreen":
            return "Toggle fullscreen"
        case "killactive":
            return "Close active window"
        case "pseudo":
            return "Toggle pseudotile"
        case "togglespecialworkspace":
            return "Toggle scratchpad"
        case "cyclenext":
            return arg === "prev" ? "Cycle windows backwards" : "Cycle windows"
        case "drag":
            return "Drag window (mouse)"
        case "focusmonitor":
            return "Focus monitor " + arg
        case "movecurrentworkspacetomonitor":
            return "Move workspace to monitor"
        default:
            return bind.dispatcher + (arg ? " " + arg : "")
        }
    }

    function friendlyMod(mod) {
        return ({ SUPER: "Super", SHIFT: "Shift", CTRL: "Ctrl", ALT: "Alt",
                  MOD4: "Super", MOD1: "Alt" })[mod] || mod
    }

    function friendlyKey(key) {
        return ({
            "mouse:272": "Left click",
            "mouse:273": "Right click",
            "mouse:274": "Middle click",
            "mouse_down": "Scroll down",
            "mouse_up": "Scroll up"
        })[key] || key
    }

    function chips(bind) {
        const list = bind.mods.map(friendlyMod)
        if (bind.key !== "") list.push(friendlyKey(bind.key))
        return list
    }

    Text {
        text: "Keyboard"
        color: Theme.text
        font.family: Theme.uiFont
        font.pixelSize: 28
        font.weight: Font.DemiBold
    }

    Text {
        width: parent.width
        text: "Every shortcut in your Hyprland config, in one searchable place."
        color: Theme.textMuted
        font.family: Theme.uiFont
        font.pixelSize: 13
        wrapMode: Text.WordWrap
    }

    RowLayout {
        width: parent.width
        spacing: 12

        SearchBox {
            Layout.preferredWidth: 320
            placeholder: "Search shortcuts"
            onEdited: page.query = text
        }

        Text {
            Layout.fillWidth: true
            Layout.alignment: Qt.AlignVCenter
            text: page.resultCount + " shortcut" + (page.resultCount === 1 ? "" : "s")
            color: Theme.textFaint
            font.family: Theme.uiFont
            font.pixelSize: 12
        }
    }

    Repeater {
        model: page.categories

        Column {
            id: category
            width: parent ? parent.width : page.width - 72
            spacing: 8

            property var entry: modelData

            SectionTitle {
                text: category.entry.name + "  ·  " + category.entry.items.length
            }

            Card {
                width: category.width

                Repeater {
                    model: category.entry.items

                    SettingRow {
                        title: page.readable(modelData)
                        divider: index < category.entry.items.length - 1

                        Row {
                            spacing: 5

                            Repeater {
                                model: page.chips(modelData)

                                Rectangle {
                                    width: chip.implicitWidth + 14
                                    height: 24
                                    radius: 4
                                    color: "#16ffffff"
                                    border.width: 1
                                    border.color: "#26ffffff"

                                    Text {
                                        id: chip
                                        anchors.centerIn: parent
                                        text: modelData
                                        color: Theme.text
                                        font.family: Theme.uiFont
                                        font.pixelSize: 11
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }

    Text {
        visible: page.resultCount === 0
        width: parent.width
        text: Store.loaded ? "No shortcut matches “" + page.query + "”." : "Reading your keybindings…"
        color: Theme.textMuted
        font.family: Theme.uiFont
        font.pixelSize: 13
    }
}
