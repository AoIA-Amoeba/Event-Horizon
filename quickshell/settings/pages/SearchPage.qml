import QtQuick
import QtQuick.Layouts
import "../common"
import "../components"

Page {
    id: page

    property string query: ""
    property var entries: []

    readonly property var results: {
        const search = page.query.trim().toLowerCase()
        if (!search) return []
        return page.entries.filter(function(entry) {
            const haystack = (entry.title + " " + (entry.subtitle || "") + " " + (entry.keywords || "")).toLowerCase()
            return haystack.includes(search)
        })
    }

    Text {
        text: "Search results"
        color: Theme.text
        font.family: Theme.uiFont
        font.pixelSize: 28
        font.weight: Font.DemiBold
    }

    Text {
        width: parent.width
        text: "“" + page.query + "”  ·  " + page.results.length + " result"
            + (page.results.length === 1 ? "" : "s")
        color: Theme.textMuted
        font.family: Theme.uiFont
        font.pixelSize: 13
    }

    Card {
        width: parent.width

        Repeater {
            model: page.results

            SettingRow {
                title: modelData.title
                subtitle: modelData.subtitle
                icon: modelData.icon
                clickable: true
                divider: index < page.results.length - 1
                onActivated: {
                    page.app.search = ""
                    page.navigate(modelData.page)
                }

                Text {
                    text: "\uf054"
                    color: Theme.textFaint
                    font.family: Theme.iconFont
                    font.pixelSize: 11
                }
            }
        }
    }

    Text {
        visible: page.results.length === 0
        width: parent.width
        text: "Nothing matches that yet. Try “blur”, “gaps”, “wallpaper” or “startup”."
        color: Theme.textMuted
        font.family: Theme.uiFont
        font.pixelSize: 13
        wrapMode: Text.WordWrap
    }
}
