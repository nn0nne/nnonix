# Prevent Python virtualenv from polluting the prompt
export VIRTUAL_ENV_DISABLE_PROMPT=1

# source "$ZDOTDIR/plugins/zsh-transient-prompt/transient-prompt.zsh-theme"
# Initiazlie starhship
eval "$(starship init zsh)"

TRANSIENT_PROMPT_PROMPT='$(starship prompt --terminal-width="$COLUMNS" --keymap="${KEYMAP:-}" --status="$STARSHIP_CMD_STATUS" --pipestatus="${STARSHIP_PIPE_STATUS[*]}" --cmd-duration="${STARSHIP_DURATION:-}" --jobs="$STARSHIP_JOBS_COUNT")'
TRANSIENT_PROMPT_RPROMPT='$(starship prompt --right --terminal-width="$COLUMNS" --keymap="${KEYMAP:-}" --status="$STARSHIP_CMD_STATUS" --pipestatus="${STARSHIP_PIPE_STATUS[*]}" --cmd-duration="${STARSHIP_DURATION:-}" --jobs="$STARSHIP_JOBS_COUNT")'
# TRANSIENT_PROMPT_TRANSIENT_PROMPT='$(echo "\n0$(date +"%u%d%m%H%M") (•˕ •マ.ᐟ$(starship module cmd_duration)\n$(starship module character)")'
# TRANSIENT_PROMPT_TRANSIENT_RPROMPT=''

# Remove (devenv) from prompt dynamically before every redraw
cleanup_devenv_prompt() {
    if [[ -n "$DEVENV_PROFILE" ]]; then
        PROMPT="${PROMPT//\(devenv\) /}"
        PS1="${PS1//\(devenv\) /}"
    fi
}
# Append to the precmd functions array
autoload -Uz add-zsh-hook
add-zsh-hook precmd cleanup_devenv_prompt


