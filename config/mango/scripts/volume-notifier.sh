#!/usr/bin/env bash

# Change volume or mute based on the argument passed to the script
case "$1" in
    up)   wpctl set-volume @DEFAULT_AUDIO_SINK@ 1%+ ;;
    down) wpctl set-volume @DEFAULT_AUDIO_SINK@ 1%- ;;
    mute) wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle ;;
esac

# Get status string from wpctl (e.g., "Volume: 0.42" or "Volume: 0.42 [MUTED]")
STATUS=$(wpctl get-volume @DEFAULT_AUDIO_SINK@)

# Parse raw decimal string and convert it to a whole percentage integer (e.g., 0.42 -> 42)
VOLUME=$(echo "$STATUS" | awk '{print int($2 * 100)}')

# Check if the status string contains the word "[MUTED]"
if echo "$STATUS" | grep -q "\[MUTED\]"; then
    notify-send -h string:x-canonical-private-synchronous:volume_notif "Muted" -i audio-volume-muted
else
    notify-send -h string:x-canonical-private-synchronous:volume_notif -h int:value:"$VOLUME" "Volume: ${VOLUME}%" -i audio-volume-high
fi
