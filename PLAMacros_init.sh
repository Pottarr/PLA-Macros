#!/usr/bin/env bash

# -------- CONFIG --------
SRC="$HOME/Repos/PLAMacros/PLAMacros.sty"
# ------------------------

die() {
    printf "error: %s\n" "$1" >&2
    exit 1
}

command_exists() {
    command -v "$1" >/dev/null 2>&1
}

# Check source exists
[ -f "$SRC" ] || die "source file not found: $SRC"

# -------- Directory selection --------
if command_exists fd && command_exists fzf; then
    printf "fd + fzf detected — select target directory:\n"

    TARGET_DIR=$(
        fd . --type d --hidden --exclude .git "$HOME" 2>/dev/null |
        fzf --prompt="Link PLAMacros to: "
    )

    [ -n "$TARGET_DIR" ] || die "no directory selected"

else
    if [ -n "$1" ]; then
        TARGET_DIR="$1"
    else
        printf "Enter target directory: "
        read -r TARGET_DIR
    fi
fi

# Normalize path
TARGET_DIR=$(cd "$TARGET_DIR" 2>/dev/null && pwd) || die "invalid directory"

TARGET="$TARGET_DIR/PLAMacros.sty"

# -------- Create symlink --------
if [ -e "$TARGET" ]; then
    printf "warning: %s already exists\n" "$TARGET"
    printf "overwrite? [y/N]: "
    read -r ans
    case "$ans" in
        y|Y) rm -f "$TARGET" ;;
        *) die "aborted" ;;
    esac
fi

ln -s "$SRC" "$TARGET" || die "failed to create symlink"

printf "✓ Symlink created:\n"
printf "  %s -> %s\n" "$TARGET" "$SRC"

