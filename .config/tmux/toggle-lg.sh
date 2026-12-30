#!/bin/sh
# Toggle floating pane lazygit. Argumen: pane id yang sedang aktif.
exec "$(dirname "$0")/toggle-float.sh" "$1" lg lazygit
