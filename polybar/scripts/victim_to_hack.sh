#!/bin/bash

TARGET_FILE="$HOME/.config/scripts/target"

if [ -f "$TARGET_FILE" ]; then
    line=$(cat "$TARGET_FILE")
    IP_ADDRESS=$(echo "$line" | grep -oE '[0-9]+\.[0-9]+\.[0-9]+\.[0-9]+' | head -n1)
    MACHINE_NAME=$(echo "$line" | sed -E 's/[0-9]+\.[0-9]+\.[0-9]+\.[0-9]+//g' | xargs)
else
    IP_ADDRESS=""
    MACHINE_NAME=""
fi

if [ -n "$IP_ADDRESS" ] && [ -n "$MACHINE_NAME" ]; then
    echo "%{F#FF6961}%{T2}󰓾%{T-} %{F#ffffff}$IP_ADDRESS - $MACHINE_NAME%{F-}"
elif [ -n "$IP_ADDRESS" ]; then
    echo "%{F#FF6961}%{T2}󰓾%{T-} %{F#ffffff}$IP_ADDRESS%{F-}"
elif [ -n "$MACHINE_NAME" ]; then
    echo "%{F#FF6961}%{T2}󰓾%{T-} %{F#ffffff}$MACHINE_NAME%{F-}"
else
    echo "%{F#77DD77}%{T2}󰓾%{T-} %{F#ffffff}No target%{F-}"
fi
