# alias n="~/.config/kitty/scripts/kitty_nvim.sh"
# alias v="~/.config/kitty/scripts/kitty_nvim.sh"
alias n="nvim"

alias v="nvim"

alias nzsh="n $ZDOTDIR/.zshrc"
alias szsh="source $ZDOTDIR/.zshrc"

alias df="duf"
alias ls="eza -l -F --icons --smart-group"
alias du="dua i"
alias find="fd"
alias grep="rg --color=auto"
alias cat="bat"
alias y="yazi"
alias mpv="nice -n 19 env MESA_VK_DEVICE_SELECT_FORCE_DEFAULT_DEVICE=1 mpv"
alias celluloid="env DRI_PRIME=0 celluloid"
alias lg="lazygit"
alias cal="cal -y -m"
alias cc="caveman claude"
# dr exits with 75, and ds then enters a fresh devenv shell
ds() {
    local rc
    while true; do
        DS_LOOP=1 devenv shell --no-reload -- "$@"
        rc=$?
        (( rc == 75 )) || return $rc
    done
}
dr() {
    if [[ -z $DS_LOOP ]]; then
        print -u2 "dr: only works inside a shell started with ds"
        return 1
    fi
    exit 75
}

alias syscheck='watch -n 2 "echo \"=== SYSTEM STATUS ===\" && free -h | awk '\''NR==2{print \"RAM Used/Total: \" \$3 \" / \" \$2 \" (Available: \" \$7 \")\"} NR==3{print \"Swap Used/Total: \" \$3 \" / \" \$2}'\'' && echo \"--- TEMPERATURES ---\" && sensors 2>/dev/null | grep -E '\''Core|Tctl|edge|junction'\''"'
alias batt='~/.config/mango/scripts/batt'

### zim-utility ###

if (( ${+commands[aria2c]} )); then
    alias get='aria2c --max-connection-per-server=5 --continue'
elif (( ${+commands[axel]} )); then
    alias get='axel --num-connections=5 --alternate'
elif (( ${+commands[wget]} )); then
    alias get='wget --continue --progress=bar --timestamping'
elif (( ${+commands[curl]} )); then
    alias get='curl --continue-at - --location --progress-bar --remote-name --remote-time'
fi


if (( ${+commands[safe-rm]} && ! ${+commands[safe-rmdir]} )); then
    alias rm=safe-rm
fi
