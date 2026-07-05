# Prevent Python virtualenv from polluting the prompt
export VIRTUAL_ENV_DISABLE_PROMPT=1

# Initiazlie starhship
eval "$(starship init zsh)"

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

