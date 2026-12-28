#!/bin/sh
# Toggle floating pane Claude. Disembunyikan = dipindah ke session "_cc", proses tetap jalan.
# Satu Claude per root project. Argumen: pane id yang sedang aktif.
pane=$1
get() { tmux display -p -t "$pane" "$1"; }
float() { echo '-x 80% -y 80% -X 10% -Y 10%'; }

[ "$(get '#{window_zoomed_flag}')" = 1 ] && tmux resize-pane -Z -t "$pane"

# ada Claude di window ini: sembunyikan
shown=$(tmux list-panes -t "$pane" -F '#{pane_id} #{@cc}' | awk 'NF>1 {print $1; exit}')
if [ -n "$shown" ]; then
    if [ "$(get '#{window_panes}')" = 1 ]; then
        exec tmux display "cc satu-satunya pane di window ini, tidak bisa disembunyikan"
    fi
    # new-session selalu membawa satu shell kosong: buang setelah Claude masuk
    empty=
    tmux has-session -t=_cc 2>/dev/null || empty=$(tmux new-session -d -s _cc -P -F '#{window_id}')
    tmux break-pane -d -s "$shown" -t _cc: || exit
    [ -z "$empty" ] || tmux kill-window -t "$empty"
    exit
fi

dir=$(get '#{pane_current_path}')
root=$(git -C "$dir" rev-parse --show-toplevel 2>/dev/null) || root=$dir

# sudah ada Claude untuk project ini: tampilkan lagi
hidden=$(tmux list-panes -a -F '#{pane_id} #{@cc}' | root=$root awk '{id=$1; sub(/^[^ ]* /, "")} $0 == ENVIRON["root"] {print id; exit}')
if [ -n "$hidden" ]; then
    tmux join-pane -d -s "$hidden" -t "$pane" &&
        tmux break-pane -W -s "$hidden" $(float) &&
        exec tmux select-pane -t "$hidden"
    exit 1
fi

new=$(tmux new-pane -P -F '#{pane_id}' -t "$pane" -c "$root" $(float) caveman claude) &&
    tmux set -p -t "$new" @cc "$root"
