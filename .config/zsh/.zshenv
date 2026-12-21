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
    # export PAGER="bat -l man -p"
    export PAGER="bat --paging=always"
    # export PAGER="nvim -R -c 'set buftype=nofile bufhidden=hide noswapfile' -"
    # export PAGER='nvim -R +set\ noai\ nocin\ nosmartindent\ scrollback=1000000'
    export MANPAGER="nvim +Man!"
fi

# GPG
export GPG_TTY=$(tty)

# STARSHIP
# One config stays the source (~/.config/starship.toml); only the palette is
# swapped per appearance. The hex palettes are rendered by ~/.config/theme/render
# into the cache, and the console (TERM=linux, 16 colours) needs ANSI names
# instead of truecolor. Both cases rebuild a small per-mode file that starship
# is pointed at, so switching themes needs no edit to starship.toml.
_starship_mode=$(cat "$XDG_STATE_HOME/theme/current" 2>/dev/null)
case $_starship_mode in
light | dark) ;;
*) _starship_mode=dark ;;
esac
case "${TERM:-}" in
linux*)
    _starship_palette="$XDG_CACHE_HOME/theme/starship/palette-$_starship_mode-ansi.toml"
    _starship_out="$XDG_CACHE_HOME/starship/starship.$_starship_mode.tty.toml"
    ;;
*)
    _starship_palette="$XDG_CACHE_HOME/theme/starship/palette-$_starship_mode.toml"
    _starship_out="$XDG_CACHE_HOME/starship/starship.$_starship_mode.toml"
    ;;
esac
_starship_src="$XDG_CONFIG_HOME/starship.toml"
if [ -f "$_starship_palette" ]; then
    if [ ! -f "$_starship_out" ] ||
        [ "$_starship_src" -nt "$_starship_out" ] ||
        [ "$_starship_palette" -nt "$_starship_out" ]; then
        mkdir -p "$(dirname "$_starship_out")"
        # Build under a private temp name: several terminals starting at once
        # would otherwise interleave the truncate and the append below.
        _starship_tmp="$_starship_out.$$"
        awk '/^\[palettes\./{exit} {print}' "$_starship_src" |
            sed 's/^palette = .*/palette = "modus"/' >"$_starship_tmp"
        cat "$_starship_palette" >>"$_starship_tmp"
        mv -f "$_starship_tmp" "$_starship_out"
    fi
    export STARSHIP_CONFIG="$_starship_out"
else
    export STARSHIP_CONFIG="$_starship_src"
fi
unset _starship_mode _starship_palette _starship_src _starship_out

# LAZYGIT
# config.yml plus the Modus theme rendered by ~/.config/theme/theme; later files
# in LG_CONFIG_FILE win, so the theme only has to state what it changes.
if [ -f "$XDG_CONFIG_HOME/lazygit/colorscheme/current.yml" ]; then
    export LG_CONFIG_FILE="$XDG_CONFIG_HOME/lazygit/config.yml,$XDG_CONFIG_HOME/lazygit/colorscheme/current.yml"
fi

# Personal binaries/scripts
export PATH="$HOME/.local/bin:$PATH"

# Flutterfire
export PATH="$PATH":"$HOME/.pub-cache/bin"

# Personal .env
[ -f $ZDOTDIR/.zsh_env ] && source $ZDOTDIR/.zsh_env

# For rust/cargo compilation
export CARGO_BUILD_JOBS=4

# VMM
export LIBVIRT_DEFAULT_URI="qemu:///system"

export LD_LIBRARY_PATH=$HOME/.local/lib/compat${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}
