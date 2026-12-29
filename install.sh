#!/usr/bin/env bash
# Link dotfiles into $HOME and wire up the shared git config.
# Usage: ./install.sh [--dry-run]
set -euo pipefail

DOTFILES="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DRY_RUN=0

case "${1:-}" in
    -n|--dry-run) DRY_RUN=1 ;;
    "") ;;
    *) echo "usage: $0 [--dry-run]" >&2; exit 2 ;;
esac

run() {
    if [ "$DRY_RUN" -eq 1 ]; then
        echo "would run: $*"
    else
        "$@"
    fi
}

link() {
    local src="$DOTFILES/$1" dest="$HOME/$1"
    if [ -L "$dest" ] && [ "$(readlink "$dest")" = "$src" ]; then
        echo "ok: $dest"
        return
    fi
    if [ -e "$dest" ] || [ -L "$dest" ]; then
        local backup="$dest.bak.$(date +%Y%m%d%H%M%S)"
        echo "backup: $dest -> $backup"
        run mv "$dest" "$backup"
    fi
    echo "link: $dest -> $src"
    run ln -s "$src" "$dest"
}

link .editorconfig

if ! command -v git >/dev/null 2>&1; then
    echo "git not found, skipping git config" >&2
    exit 0
fi

if git config --global --get-all include.path 2>/dev/null | grep -qxF "$DOTFILES/.gitconfig"; then
    echo "ok: include.path"
else
    echo "git: include $DOTFILES/.gitconfig"
    run git config --global --add include.path "$DOTFILES/.gitconfig"
fi

current_attrs="$(git config --global --get core.attributesfile 2>/dev/null || true)"
if [ -z "$current_attrs" ]; then
    echo "git: core.attributesfile = $DOTFILES/.gitattributes"
    run git config --global core.attributesfile "$DOTFILES/.gitattributes"
elif [ "$current_attrs" != "$DOTFILES/.gitattributes" ]; then
    echo "skip: core.attributesfile already set to $current_attrs" >&2
else
    echo "ok: core.attributesfile"
fi
