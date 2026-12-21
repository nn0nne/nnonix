#!/usr/bin/env bash

# Change volume or mute based on the argument passed to the script
case "$1" in
  up) wpctl set-volume -l 1.0 @DEFAULT_AUDIO_SINK@ 2%+ ;;
  down) wpctl set-volume @DEFAULT_AUDIO_SINK@ 2%- ;;
  mute) wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle ;;
esac

# Get current volume and mute status (wpctl outputs e.g. "Volume: 0.45" or "Volume: 0.45 [MUTED]")
VOL_INFO=$(wpctl get-volume @DEFAULT_AUDIO_SINK@)
VOLUME=$(echo "$VOL_INFO" | awk '{print int($2 * 100)}')

if [[ "$VOL_INFO" == *"[MUTED]"* ]]; then
  notify-send "Muted"
else
  notify-send -h string:x-canonical-private-synchronous:volume_notif -h int:value:"$VOLUME" "Volume: ${VOLUME}%" -i audio-volume-high
fi

