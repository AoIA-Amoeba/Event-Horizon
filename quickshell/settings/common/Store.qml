pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: store

    readonly property string script: (Quickshell.env("HOME") || "") + "/.config/quickshell/settings/settingsctl.py"

    property bool loaded: false
    property bool busy: false
    property var values: ({})
    property string wallpaper: ""
    property var accents: ["f5f5f5", "e2e2e2", "cfcfcf", "b8b8b8", "a0a0a0", "888888"]
    property var wallpapers: []
    property var keybinds: []
    property var startupItems: []
    property var systemInfo: ({})

    readonly property color accentColor: "#" + (values.accent || "dedede")
    readonly property color accentSoft: Qt.rgba(accentColor.r, accentColor.g, accentColor.b, 0.18)

    signal notice(string text)

    property var jobs: []

    function value(key, fallback) {
        const current = values[key]
        return current === undefined || current === null ? fallback : current
    }

    function fileUrl(path) {
        if (!path) return ""
        return "file://" + String(path).split("/").map(function(part) {
            return encodeURIComponent(part)
        }).join("/")
    }

    function parse(text, fallback) {
        try {
            return JSON.parse(text)
        } catch (error) {
            console.warn("Settings backend returned bad JSON:", error)
            return fallback
        }
    }

    function run(args, callback) {
        jobs = jobs.concat([{ args: args, callback: callback }])
        pump()
    }

    function pump() {
        if (runner.running || jobs.length === 0) return
        const job = jobs[0]
        jobs = jobs.slice(1)
        runner.activeCallback = job.callback
        runner.command = ["python3", script].concat(job.args)
        runner.running = true
    }

    Process {
        id: runner
        property var activeCallback: null
        running: false

        stdout: StdioCollector {
            onStreamFinished: {
                const callback = runner.activeCallback
                runner.activeCallback = null
                if (callback) {
                    try {
                        callback(text)
                    } catch (error) {
                        console.warn("Settings callback failed:", error)
                    }
                }
            }
        }

        stderr: StdioCollector {
            onStreamFinished: {
                if (text.trim().length > 0)
                    console.warn("settingsctl:", text.trim())
            }
        }

        onRunningChanged: {
            if (!running) store.pump()
        }
    }

    function applySnapshot(text) {
        const data = parse(text, null)
        if (!data) return
        if (data.values) values = data.values
        if (data.wallpaper !== undefined) wallpaper = data.wallpaper
        if (data.accents) accents = data.accents
        loaded = true
    }

    function init() {
        run(["init"], function(text) {
            applySnapshot(text)
            refreshWallpapers()
            refreshKeybinds()
            refreshStartup()
            refreshSystem()
        })
    }

    function refresh() {
        run(["get"], applySnapshot)
    }

    function setValue(key, value) {
        const next = Object.assign({}, values)
        next[key] = value
        values = next
        run(["set", key, String(value)])
    }

    function previewValue(key, value) {
        run(["preview", key, String(value)])
    }

    function resetValues() {
        run(["reset"], function() {
            notice("Appearance reset to defaults")
            refresh()
        })
    }

    function applyWallpaper(path) {
        run(["set-wallpaper", path], function() {
            wallpaper = path
            notice("Wallpaper changed")
            refreshWallpapers()
        })
    }

    function refreshWallpapers() {
        run(["wallpapers"], function(text) {
            const items = parse(text, [])
            if (Array.isArray(items)) wallpapers = items
        })
    }

    function refreshKeybinds() {
        run(["keybinds"], function(text) {
            const items = parse(text, [])
            if (Array.isArray(items)) keybinds = items
        })
    }

    function refreshStartup() {
        run(["startup"], function(text) {
            const items = parse(text, [])
            if (Array.isArray(items)) startupItems = items
        })
    }

    function toggleStartup(id) {
        run(["toggle-startup", String(id)], function(text) {
            const data = parse(text, null)
            if (data && Array.isArray(data.items)) {
                startupItems = data.items
                notice("Startup entry updated")
            }
        })
    }

    function refreshSystem() {
        run(["system"], function(text) {
            const data = parse(text, null)
            if (data) systemInfo = data
        })
    }

    function restart(target) {
        run(["restart", target], function() {
            notice(target === "bar" ? "Top bar restarted"
                : target === "island" ? "Island restarted"
                : "Hyprland reloaded")
            refreshSystem()
        })
    }

    function open(target) {
        run(["open", target])
    }

    Timer {
        interval: 10000
        repeat: true
        running: store.loaded
        onTriggered: store.refreshSystem()
    }
}
