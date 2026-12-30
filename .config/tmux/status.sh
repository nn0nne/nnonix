#!/bin/sh
# Isi status-right: CPU, RAM, battery, jumlah pane ber-devenv di session ini.
# Dijalankan tiap status-interval, jadi sebisa mungkin hanya builtin shell (tanpa fork).
# Argumen: session id, warna cpu, ram, battery, devenv, battery lemah.
session=$1

# CPU dihitung dari selisih /proc/stat dengan pemanggilan sebelumnya (per session)
cache=${XDG_RUNTIME_DIR:-/tmp}/tmux-status-cpu-${session#\$}
read -r _ user nice system idle iowait irq softirq steal _ </proc/stat
total=$((user + nice + system + idle + iowait + irq + softirq + steal))
idle=$((idle + iowait))
prev_total=0 prev_idle=0
[ -r "$cache" ] && read -r prev_total prev_idle <"$cache"
echo "$total $idle" >"$cache"
dt=$((total - prev_total))
[ "$dt" -gt 0 ] && cpu=$((100 * (dt - (idle - prev_idle)) / dt)) || cpu=0

while read -r key value _; do
    case $key in
    MemTotal:) mem_total=$value ;;
    MemAvailable:) mem_free=$value && break ;;
    esac
done </proc/meminfo

out="#[fg=$2] $cpu% #[fg=$3]󰍛 $((100 * (mem_total - mem_free) / mem_total))%"

for bat in /sys/class/power_supply/BAT*; do
    [ -r "$bat/capacity" ] || continue
    read -r capacity <"$bat/capacity"
    [ "$capacity" -lt 100 ] || continue # penuh tidak perlu ditampilkan
    read -r state <"$bat/status"
    color=$4 icon=󰁹
    if [ "$state" = Charging ]; then
        icon=󰂄
    elif [ "$state" = Discharging ] && [ "$capacity" -le 20 ]; then
        color=$6
    fi
    out="$out #[fg=$color]$icon $capacity%"
done

# `devenv shell` adalah turunan shell pane, jadi telusuri seluruh pohon prosesnya
count=0 devenv_color=$5 # `set --` di bawah menimpa argumen
for pid in $(tmux list-panes -s -t "$session" -F '#{pane_pid}'); do
    set -- "$pid"
    files=
    while [ $# -gt 0 ]; do
        files="$files /proc/$1/environ"
        for list in /proc/"$1"/task/*/children; do
            children=
            [ -r "$list" ] && read -r children <"$list"
            set -- "$@" $children
        done
        shift
    done
    grep -qsz '^DEVENV_ROOT=' $files && count=$((count + 1))
done
[ "$count" -gt 0 ] && out="$out #[fg=$devenv_color]󱄅 $count"
printf '%s ' "$out"
