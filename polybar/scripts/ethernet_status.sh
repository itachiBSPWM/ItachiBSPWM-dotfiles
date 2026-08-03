#!/bin/bash

CACHE="/tmp/polybar_eth_cache"
TTL=5
FALLBACK_IF="enp2s0"

now=$(date +%s)

# Usar caché si sigue vigente
if [ -f "$CACHE" ]; then
    last=$(stat -c %Y "$CACHE")
    age=$((now - last))
    if [ "$age" -lt "$TTL" ]; then
        cat "$CACHE"
        exit 0
    fi
fi

# ── Detectar si VPN está activa ─────────────────────────
VPN_UP=$(ip link show proton 2>/dev/null | grep -c "UP")

if [ "$VPN_UP" -gt 0 ]; then
    # VPN activa — mostrar IP del túnel en morado
    VPN_IP=$(ip -4 addr show proton 2>/dev/null \
        | awk '/inet / {print $2}' | cut -d/ -f1)

    if [ -n "$VPN_IP" ]; then
        output="%{F#B7BDF7}%{F-} %{F#B7BDF7}$VPN_IP%{F-}"
    else
        output="%{F#B7BDF7}󰦝 VPN (sin IP)%{F-}"
    fi

else
    # Sin VPN — mostrar IP local de enp2s0
    ip_addr=$(ip -4 addr show "$FALLBACK_IF" 2>/dev/null \
        | awk '/inet / {print $2}' | cut -d/ -f1)

    if [ -n "$ip_addr" ]; then
        output="%{F#aaaaaa}%{T2}󰈀%{T-}%{F-} %{F#ffffff}$ip_addr%{F-}"
    else
        output="%{F#FF6961}󰌙 %{F#ffffff}Disconnected%{F-}"
    fi
fi

echo "$output" | tee "$CACHE"
