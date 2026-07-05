# Initialize zoxide
eval "$(zoxide init zsh --cmd cd)"

# Initialize mise
# eval "$(/usr/bin/mise activate zsh)"

# Set up fzf for zsh
source <(fzf --zsh)

# Hook direnv
# eval "$(direnv hook zsh)"

# Hook devenv
eval "$(devenv hook zsh)"

# starting up nix-index's command-not-found
source /run/current-system/sw/etc/profile.d/command-not-found.sh
