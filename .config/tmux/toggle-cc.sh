#!/bin/sh
# Toggle floating pane Claude. Argumen: pane id yang sedang aktif.
exec "$(dirname "$0")/toggle-float.sh" "$1" cc caveman claude
