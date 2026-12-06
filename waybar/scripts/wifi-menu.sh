#!/usr/bin/env bash
set -euo pipefail

theme="$HOME/.config/rofi/arch-wifi.rasi"
wifi_device=$(nmcli -t -f DEVICE,TYPE device status | awk -F: '$2 == "wifi" { print $1; exit }')

if [[ -z "$wifi_device" ]]; then
    notify-send -u normal "Wi-Fi" "No Wi-Fi adapter found"
    exit 1
fi

wifi_enabled=$(nmcli -t -f WIFI g)
if [[ "$wifi_enabled" == "disabled" ]]; then
    choice=$(printf '󰤨  Turn Wi-Fi on\n󰈀  Ethernet status\n󰑓  Refresh\n' |
        rofi -dmenu -i -p "Network" -theme "$theme")
    [[ -z "${choice:-}" ]] && exit 0
    case "$choice" in
        *"Turn Wi-Fi on") nmcli radio wifi on ;;
        *"Ethernet status") nmcli -t -f DEVICE,TYPE,STATE,CONNECTION device status | grep -v ':disconnected:' ;;
        *"Refresh") "$0" ;;
    esac
    exit 0
fi

nmcli device wifi rescan "$wifi_device" >/dev/null 2>&1 || true
sleep 0.8

active_ssid=$(nmcli -t -f ACTIVE,SSID -m tabular device wifi list ifname "$wifi_device" |
    awk -F $'\t' '$1 == "yes" { print $2; exit }')

networks=$(nmcli -t -f SSID,SIGNAL,SECURITY -m tabular device wifi list ifname "$wifi_device" |
    awk -F $'\t' '
        $1 != "" {
            key = $1
            if (!(key in seen) || $2 + 0 > strength[key] + 0) {
                seen[key] = 1
                strength[key] = $2 + 0
                security[key] = $3
            }
        }
        END {
            for (ssid in seen) {
                bars = "󰤯"
                if (strength[ssid] >= 25) bars = "󰤟"
                if (strength[ssid] >= 50) bars = "󰤢"
                if (strength[ssid] >= 75) bars = "󰤥"
                if (strength[ssid] >= 90) bars = "󰤨"
                lock = (security[ssid] != "" ? " 󰌾" : "")
                printf "%s  %s  %s%%%s\n", bars, ssid, strength[ssid], lock
            }
        }' | sort -k3,3nr)

menu=$(printf '󰤮  Disconnect\n󰤭  Turn Wi-Fi off\n󰑓  Rescan\n%b' "$networks")
choice=$(printf '%s\n' "$menu" |
    rofi -dmenu -i -p "Wi-Fi" -theme "$theme")

[[ -z "${choice:-}" ]] && exit 0

case "$choice" in
    *"Disconnect")
        nmcli device disconnect "$wifi_device"
        ;;
    *"Turn Wi-Fi off")
        nmcli radio wifi off
        ;;
    *"Rescan")
        "$0"
        ;;
    *)
        ssid=$(printf '%s' "$choice" | awk -F '  +' '{print $2}')
        if [[ -n "$ssid" ]]; then
            if nmcli -t -f SSID connection show | grep -Fxq "$ssid"; then
                nmcli device wifi connect "$ssid" ifname "$wifi_device"
            else
                security=$(nmcli -t -f SSID,SECURITY -m tabular device wifi list ifname "$wifi_device" |
                    awk -F $'\t' -v s="$ssid" '$1 == s { print $2; exit }')
                if [[ -n "$security" ]]; then
                    password=$(rofi -dmenu -password -p "Password" -theme "$theme")
                    [[ -z "${password:-}" ]] && exit 0
                    nmcli device wifi connect "$ssid" password "$password" ifname "$wifi_device"
                else
                    nmcli device wifi connect "$ssid" ifname "$wifi_device"
                fi
            fi
        fi
        ;;
esac
