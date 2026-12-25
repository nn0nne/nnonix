# osc7 for foot
function osc7-pwd() {
    emulate -L zsh # also sets localoptions for us
    setopt extendedglob
    local LC_ALL=C
    printf '\e]7;file://%s%s\e\' $HOST ${PWD//(#m)([^@-Za-z&-;_~])/%${(l:2::0:)$(([##16]#MATCH))}}
}
function chpwd-osc7-pwd() {
    (( ZSH_SUBSHELL )) || osc7-pwd
}
add-zsh-hook -Uz chpwd chpwd-osc7-pwd

# yazi; pressing ! makes this shell cd to yazi's directory instead of nesting a new shell
y() {
    local tmp dir
    tmp=$(mktemp) || return
    YAZI_CD_FILE=$tmp command yazi "$@"
    IFS= read -r dir < "$tmp" && builtin cd -- "$dir"
    command rm -f -- "$tmp"
}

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
