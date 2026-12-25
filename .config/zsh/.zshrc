# =========================================================
# kitty shell integration
# =========================================================
# /etc/zsh/zshenv unconditionally points ZDOTDIR at ~/.config/zsh, which
# overrides the ZDOTDIR kitty uses to inject its own integration wrapper.
# Load it explicitly here. This is required for prompt marks, scroll_to_prompt,
# notify_on_cmd_finish, and for `save_as_session --use-foreground-process` to
# capture running commands so sessions can be resurrected.
if [[ -n "$KITTY_INSTALLATION_DIR" ]]; then
  export KITTY_SHELL_INTEGRATION="${KITTY_SHELL_INTEGRATION:-enabled}"
  autoload -Uz -- "$KITTY_INSTALLATION_DIR/shell-integration/zsh/kitty-integration"
  kitty-integration
  unfunction kitty-integration 2>/dev/null
fi

# =========================================================
# pi-notify (extra sound on agent settle; visual notifications use OSC 777/99)
# =========================================================
export PI_NOTIFY_SOUND_CMD='paplay --volume=65536 /home/nnonne/Music/alarm_asset/sound_garage-cat-meow-8-fx-306184.mp3'

# =========================================================
# Shell behaviour (opsi umum lain sudah diatur modul environment ZimFW)
# =========================================================

setopt NOBEEP
setopt NUMERIC_GLOB_SORT # sort file10 after file9, not after file1

# set to emacs for yazi shell drop to not be vi-mode
bindkey -e

# Remove path separator from WORDCHARS.
WORDCHARS=${WORDCHARS//[\/]/}

# =========================================================
# Modular Config Files
# =========================================================

# ZimFW
ZIM_CONFIG_FILE=~/.config/zsh/zimrc
ZIM_HOME=${ZDOTDIR:-${HOME}}/.zim

# Download zimfw plugin manager if missing.
if [[ ! -e ${ZIM_HOME}/zimfw.zsh ]]; then
  curl -fsSL --create-dirs -o ${ZIM_HOME}/zimfw.zsh \
      https://github.com/zimfw/zimfw/releases/latest/download/zimfw.zsh
fi

# Install missing modules and update ${ZIM_HOME}/init.zsh if missing or outdated.
if [[ ! ${ZIM_HOME}/init.zsh -nt ${ZIM_CONFIG_FILE:-${ZDOTDIR:-${HOME}}/.zimrc} ]]; then
  source ${ZIM_HOME}/zimfw.zsh init
fi

# Initialize modules.
source ${ZIM_HOME}/init.zsh

# =========================================================
# History (setelah ZimFW: modul environment menimpa HISTSIZE/SAVEHIST)
# =========================================================

HISTFILE="$XDG_STATE_HOME/zsh/history"
HISTSIZE=100000
SAVEHIST=100000

setopt HIST_IGNORE_ALL_DUPS
setopt HIST_EXPIRE_DUPS_FIRST

# Git
source "$ZDOTDIR/git.zsh"

# fzf configuration
source "$ZDOTDIR/fzf.zsh"

# dotnet configuration
source "$ZDOTDIR/dotnet.zsh"

# Aliases
source "$ZDOTDIR/aliases.zsh"

# Prompt/theme
source "$ZDOTDIR/prompt.zsh"

# Functions
source "$ZDOTDIR/functions.zsh"

# Docker
source "$ZDOTDIR/docker.zsh"

if command -v wt >/dev/null 2>&1; then eval "$(command wt config shell init zsh)"; fi

# Initialize zoxide
source "$ZDOTDIR/init.zsh"
