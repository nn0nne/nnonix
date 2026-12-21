#!/usr/bin/env bash
# Toggle the colour filter. gammastep runs as a systemd user unit (it autostarts
# and follows the day/night schedule in ~/.config/gammastep/config.ini), so this
# stops the unit instead of killing the process: a plain pkill would look like a
# crash to systemd and the unit would come straight back.
if systemctl --user is-active --quiet gammastep.service; then
    systemctl --user stop gammastep.service
    notify-send "Gammastep" "Disabled — SUPER+SHIFT+g to re-enable" -t 1500
else
    systemctl --user start gammastep.service
    notify-send "Gammastep" "Enabled — day/night schedule" -t 1500
fi
