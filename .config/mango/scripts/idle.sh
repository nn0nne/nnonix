#!/usr/bin/env bash

# Yambar on
# swayidle -w \
#   timeout 300 'swaylock --clock --indicator -f && pkill yambar; yambar &' \
#   timeout 600 'wlr-randr --output eDP-1 --off && pkill yambar' \
#   resume 'wlr-randr --output eDP-1 --on; yambar &' \
#   timeout 1800 'systemctl suspend' \
#   before-sleep 'swaylock --clock --indicator'

# Yambar off
swayidle -w \
  timeout 300 'swaylock --clock --indicator -f -C /home/nnonne/.config/swaylock/flavour.conf' \
  timeout 600 'wlr-randr --output eDP-1 --off' \
  resume 'wlr-randr --output eDP-1 --on' \
  timeout 1800 'systemctl suspend' \
  before-sleep 'swaylock --clock --indicator -f -C /home/nnonne/.config/swaylock/flavour.conf'
