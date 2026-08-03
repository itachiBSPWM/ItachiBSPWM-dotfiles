#!/bin/bash

# Buscar interfaz "proton" primero, luego genéricas tun/wg/tap
VPN_INTERFACE=$(ip -o link show 2>/dev/null | \
    awk -F': ' '/^[0-9]+: proton:/ {print $2; exit}')

if [ -z "$VPN_INTERFACE" ]; then
    VPN_INTERFACE=$(ip -o link show 2>/dev/null | \
        awk -F': ' '/(tun|wg|tap)[0-9]+/ {print $2; exit}')
fi

if [ -n "$VPN_INTERFACE" ]; then
    case "$VPN_INTERFACE" in
        proton)
            COLOR="#B7BDF7"
            ICON="󰦝"
            LABEL="ProtonVPN"
            ;;
        tun0)
            COLOR="#77DD77"
            ICON="󰆧"
            LABEL="VPN"
            ;;
        tun1|wg0|tap0)
            COLOR="#FF6961"
            ICON=""
            LABEL="VPN"
            ;;
        *)
            COLOR="#2495e7"
            ICON="󰦝"
            LABEL="VPN"
            ;;
    esac
    echo "%{F$COLOR}%{T2}$ICON%{T-} $LABEL%{F-}"
else
    echo "%{F#aaaaaa}%{T2}󰦞%{T-}%{F-} %{F#aaaaaa}VPN Off%{F-}"
fi
