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


# Transient prompt: once a command is entered, redraw its prompt with starship's
# "transient" profile so copied scrollback does not carry the full prompt.
_transient_prompt_on() {
    [[ $CONTEXT == start ]] || return 0 # continuation lines must not overwrite the saved prompt
    _full_prompt=$PROMPT _full_rprompt=$RPROMPT
    PROMPT='$(starship prompt --profile transient --terminal-width="$COLUMNS" --status="$STARSHIP_CMD_STATUS" --cmd-duration="${STARSHIP_DURATION:-}")'
    RPROMPT=''
    zle reset-prompt
}
_transient_prompt_off() {
    (( ${+_full_prompt} )) || return 0
    PROMPT=$_full_prompt RPROMPT=$_full_rprompt
    unset _full_prompt _full_rprompt
}
autoload -Uz add-zle-hook-widget
add-zle-hook-widget line-finish _transient_prompt_on
add-zsh-hook precmd _transient_prompt_off
