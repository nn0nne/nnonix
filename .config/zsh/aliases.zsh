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
alias mpv="nice -n 19 env MESA_VK_DEVICE_SELECT_FORCE_DEFAULT_DEVICE=1 mpv"
alias celluloid="env DRI_PRIME=0 celluloid"
alias lg="lazygit"
alias cal='python3 $ZDOTDIR/cal-id.py'
alias cc="caveman claude"

alias syscheck='watch -n 2 "echo \"=== SYSTEM STATUS ===\" && free -h | awk '\''NR==2{print \"RAM Used/Total: \" \$3 \" / \" \$2 \" (Available: \" \$7 \")\"} NR==3{print \"Swap Used/Total: \" \$3 \" / \" \$2}'\'' && echo \"--- TEMPERATURES ---\" && sensors 2>/dev/null | grep -E '\''Core|Tctl|edge|junction'\''"'
alias batt='~/.config/mango/scripts/batt'
