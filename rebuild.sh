#!/usr/bin/env bash
# Build NixOS; commit + push hanya kalau build sukses.
# Pakai: ./rebuild.sh [switch|boot|test]   (default: switch)
set -euo pipefail

host=nnonne
repo=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)

# Pesan commit dari perubahan yang sudah di-stage: ringkasan per komponen + stat.
commit_message() {
  local groups added removed gen subject
  # .config/<app>/... -> <app>; file lain -> nama file
  groups=$(git diff --cached --name-only |
    sed -E 's#^\.config/([^/]+).*#\1#; s#.*/##' | sort -u | paste -sd, - | sed 's/,/, /g')
  read -r added removed < <(git diff --cached --numstat |
    awk '{a+=$1; r+=$2} END {print a+0, r+0}')
  subject="update ${groups} (+${added}/-${removed})"
  if ((${#subject} > 72)); then
    subject="update $(git diff --cached --name-only | wc -l) files (+${added}/-${removed})"
  fi
  gen=$(readlink /nix/var/nix/profiles/system 2>/dev/null | sed -E 's/system-([0-9]+)-link/\1/' || true)
  printf '%s\n\n' "$subject"
  git diff --cached --name-status | sed -E 's/^A\t/added:    /; s/^M\t/modified: /; s/^D\t/deleted:  /; s/^R[0-9]*\t/renamed:  /'
  [[ -n $gen ]] && printf '\nNixOS generation %s\n' "$gen"
  return 0
}

main() {
  local mode=${1:-switch}
  cd "$repo"
  # Flake hanya melihat file yang ter-track, jadi stage semuanya sebelum build.
  git add -A

  echo ">> nixos-rebuild $mode --flake .#$host"
  if ! sudo nixos-rebuild "$mode" --flake ".#$host"; then
    echo "!! build gagal, tidak ada commit/push (perubahan tetap ter-stage)" >&2
    exit 1
  fi

  if git diff --cached --quiet; then
    echo ">> tidak ada perubahan untuk di-commit"
    exit 0
  fi

  git commit -q -F <(commit_message)
  git log -1 --format='>> committed: %s'
  # Credential helper hanya untuk perintah ini, config git global tidak diubah.
  git -c credential.helper='!gh auth git-credential' push origin HEAD
}

if [[ ${BASH_SOURCE[0]} == "$0" ]]; then main "$@"; fi
