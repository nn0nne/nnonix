#!/bin/sh
# Toggle floating pane Claude. Disembunyikan = dipindah ke session "_cc", proses tetap jalan.
# Satu Claude per root project. Argumen: pane id yang sedang aktif.
pane=$1
get() { tmux display -p -t "$pane" "$1"; }
float() { echo '-x 80% -y 80% -X 10% -Y 10%'; }

# pane tidak bisa dipindah saat window zoom: lepas dulu, pasang lagi saat script selesai
zoomed=$(tmux list-panes -t "$pane" -F '#{?pane_zoomed_flag,#{pane_id},}' | grep .)
if [ -n "$zoomed" ]; then
    win=$(get '#{window_id}')
    rezoom() {
        # tidak berlaku kalau yang di-zoom itu Claude dan baru saja disembunyikan
        [ "$(tmux display -p -t "$zoomed" '#{window_id}')" != "$win" ] ||
            tmux resize-pane -Z -t "$zoomed"
    }
    trap rezoom EXIT
    tmux resize-pane -Z -t "$zoomed"
fi

# ada Claude di window ini: sembunyikan
shown=$(tmux list-panes -t "$pane" -F '#{pane_id} #{@cc}' | awk 'NF>1 {print $1; exit}')
if [ -n "$shown" ]; then
    if [ "$(get '#{window_panes}')" = 1 ]; then
        tmux display "cc satu-satunya pane di window ini, tidak bisa disembunyikan"
        exit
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
    # join-pane membelah pane dan mengubah layout: tukar tempat dengan float sementara
    slot=$(tmux new-pane -A -P -F '#{pane_id}' -t "$pane" $(float) 'sleep 60') &&
        tmux swap-pane -s "$hidden" -t "$slot" &&
        tmux kill-pane -t "$slot" &&
        tmux select-pane -t "$hidden"
    exit
fi

# -A: tetap tampil di atas pane yang di-zoom
new=$(tmux new-pane -A -P -F '#{pane_id}' -t "$pane" -c "$root" $(float) caveman claude) &&
    tmux set -p -t "$new" @cc "$root"
