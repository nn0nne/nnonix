#!/usr/bin/env bash
# CRUD for kitty session files stored in ~/.local/share/kitty/sessions
set -uo pipefail

SESSION_DIR="${KITTY_SESSION_DIR:-$HOME/.local/share/kitty/sessions}"
EXT=".kitty-session"
mkdir -p "$SESSION_DIR"

list_sessions() {
    find "$SESSION_DIR" -maxdepth 1 -type f -name "*${EXT}" -printf '%f\n' 2>/dev/null \
        | sed "s/${EXT}$//" | sort
}


session_is_open() {
    # $1 = session name (without extension)
    kitten @ ls 2>/dev/null | jq -r '.. | .session_name? // empty' 2>/dev/null | grep -qxF -- "$1"
}

die() {
    # Jendela overlay/dock langsung tertutup, jadi tahan pesannya.
    printf '%s
' "$1" >&2
    read -rsn1 -p 'Press any key...' </dev/tty 2>/dev/null || true
    return 1
}

# fzf untuk daftar sesi, dengan preview isi file.
fzf_sessions() {
    fzf --prompt="$1" --height=100% --layout=reverse --border --exit-0 \
        --preview="cat -- $(printf '%q' "$SESSION_DIR")/{}$EXT 2>/dev/null"
}

pick_session() {
    # $1 = prompt
    list_sessions | fzf_sessions "${1:-Kitty session > }"
}

prompt_name() {
    # $1 = prompt
    # List hanya referensi supaya nama tidak bentrok; yang dipakai teks yang diketik.
    list_sessions | fzf --print-query --prompt="${1:-Name > }" --layout=reverse --border \
        --header='Sesi yang sudah ada (ketik nama, lalu Enter)' | head -n 1
}

sanitize_name() {
    local name="${1##*/}"
    name="${name%$EXT}"
    printf '%s' "${name//[^[:alnum:]._-]/-}"
}

confirm() {
    local ans=
    printf '%s [y/N] ' "$1" >/dev/tty 2>/dev/null || true
    read -r ans </dev/tty 2>/dev/null || true
    [[ "${ans,,}" == "y" || "${ans,,}" == "yes" ]]
}

create_session() {
    local name file
    name="$(prompt_name 'New session name > ')"
    [[ -n "$name" ]] || return 0
    name="$(sanitize_name "$name")"
    [[ -n "$name" && "$name" != "." && "$name" != ".." ]] || return 1
    file="$SESSION_DIR/$name$EXT"
    if [[ -e "$file" ]]; then
        die "Session already exists: $file"
        return
    fi
    printf 'layout tall\ncd ~\nlaunch\nfocus\n' > "$file"
    kitten @ action goto_session "$file"
}

open_session() {
    local choice
    choice=$(
        {
            printf '%s\n' '+ Create new session'
            list_sessions
        } | fzf_sessions 'Open kitty session > '
    ) || return 0
    [[ -n "$choice" ]] || return 0
    if [[ "$choice" == "+ Create new session" ]]; then
        create_session
    else
        kitten @ action goto_session "$SESSION_DIR/$choice$EXT"
    fi
}

# Sesi aktif saja, tanpa jendela script ini sendiri.
save_session() {
    kitten @ action save_as_session --save-only --use-foreground-process \
        "'--match=session:. and not id:${KITTY_WINDOW_ID:-0}'" "$1"
}

save_current() {
    # Save the currently active session back to its own file.
    save_session .
}

save_as() {
    local name file
    name="$(prompt_name 'Save session as > ')"
    [[ -n "$name" ]] || return 0
    name="$(sanitize_name "$name")"
    [[ -n "$name" && "$name" != "." && "$name" != ".." ]] || return 1
    file="$SESSION_DIR/$name$EXT"
    if [[ -e "$file" ]] && ! confirm "Overwrite $name?"; then
        return 0
    fi
    save_session "$file"
}

delete_session() {
    local choice
    choice="$(pick_session 'Delete kitty session > ')" || return 0
    [[ -n "$choice" ]] || return 0
    if session_is_open "$choice"; then
        die "Session \"$choice\" is still open. Close it first."
        return
    fi
    if ! confirm "Delete session '$choice'?"; then
        return 0
    fi
    rm -f -- "$SESSION_DIR/$choice$EXT"
}

rename_session() {
    local old new
    old="$(pick_session 'Rename kitty session (old) > ')" || return 0
    [[ -n "$old" ]] || return 0
    if session_is_open "$old"; then
        die "Session \"$old\" is still open. Close it first."
        return
    fi
    new="$(prompt_name 'New session name > ')"
    [[ -n "$new" ]] || return 0
    new="$(sanitize_name "$new")"
    [[ -n "$new" && "$new" != "." && "$new" != ".." ]] || return 1
    if [[ -e "$SESSION_DIR/$new$EXT" ]]; then
        die "Session already exists: $new"
        return
    fi
    mv -- "$SESSION_DIR/$old$EXT" "$SESSION_DIR/$new$EXT"
}

browse_dir() {
    # Native kitty directory browser for ad-hoc session files.
    kitten @ action goto_session "$SESSION_DIR"
}

menu() {
    local action
    action=$(
        printf '%s
' \
            'open   - Open/select session' \
            'create - Create new session' \
            'save   - Save current session' \
            'saveas - Save current session as...' \
            'delete - Delete session' \
            'rename - Rename session' \
            'browse - Browse session directory' \
        | fzf --prompt='Kitty sessions (CRUD) > ' \
              --height=100% --layout=reverse --border --exit-0
    ) || return 0
    case "$action" in
        open*)   open_session ;;
        create*) create_session ;;
        saveas*) save_as ;;
        save*)   save_current ;;
        delete*) delete_session ;;
        rename*) rename_session ;;
        browse*) browse_dir ;;
    esac
}

case "${1:-menu}" in
    menu)    menu ;;
    open)    open_session ;;
    create)  create_session ;;
    save)    save_current ;;
    save_as|saveas|save-as) save_as ;;
    delete|rm) delete_session ;;
    rename|mv) rename_session ;;
    browse)  browse_dir ;;
    *)
        printf 'Usage: %s {menu|open|create|save|save_as|delete|rename|browse}\n' "$0" >&2
        exit 2
        ;;
esac
