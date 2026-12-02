pragma Singleton

import QtQuick
import Quickshell

Singleton {
    id: theme

    // Windows 11 dark palette, warmed up to sit next to Catppuccin.
    readonly property color windowBg: "#d90e0e10"
    readonly property color sidebarBg: "#59101012"
    readonly property color contentBg: "transparent"
    readonly property color cardBg: "#0dffffff"
    readonly property color cardHover: "#16ffffff"
    readonly property color cardBorder: "#14ffffff"
    readonly property color divider: "#0fffffff"
    readonly property color controlBorder: "#24ffffff"
    readonly property color text: "#ffffff"
    readonly property color textMuted: "#b3b3b3"
    readonly property color textFaint: "#8f8f8f"
    readonly property color danger: "#c42b1c"
    readonly property color knob: "#111214"

    readonly property string uiFont: "Adwaita Sans"
    readonly property string monoFont: "CaskaydiaCove Nerd Font"
    readonly property string iconFont: "CaskaydiaCove Nerd Font"

    readonly property int radiusCard: 8
    readonly property int radiusControl: 4
}
