# Centralizes config/cache/data locations
export XDG_CONFIG_HOME="$HOME/.config"
export XDG_CACHE_HOME="$HOME/.cache"
export XDG_DATA_HOME="$HOME/.local/share"
export XDG_STATE_HOME="$HOME/.local/state"
case ":$XDG_DATA_DIRS:" in
*":$XDG_DATA_HOME:"*) ;;
*) export XDG_DATA_DIRS="$XDG_DATA_HOME${XDG_DATA_DIRS:+:$XDG_DATA_DIRS}" ;;
esac

[[ -d "$XDG_STATE_HOME/zsh" ]] || mkdir -p "$XDG_STATE_HOME/zsh"

# Default editor used by git, crontab, etc.
export EDITOR="nvim"
export VISUAL="nvim"
if [[ -n ${KITTY_WINDOW_ID:-} ]]; then export TERMINAL=kitty; else export TERMINAL=foot; fi

# Pager
if command -v bat >/dev/null 2>&1; then
    export PAGER="bat --paging=always"
    export MANPAGER="nvim +Man!"
fi

# GPG
export GPG_TTY=$(tty)

# Personal binaries/scripts
export PATH="$HOME/.local/bin:$PATH"

# Flutterfire
export PATH="$PATH":"$HOME/.pub-cache/bin"

# Personal .env
[ -f $ZDOTDIR/.zsh_env ] && source $ZDOTDIR/.zsh_env

# For rust/cargo compilation
export CARGO_BUILD_JOBS=4
