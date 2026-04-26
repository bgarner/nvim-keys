#!/usr/bin/env bash
# install.sh - deploy nvim-menu-keybindings into the user's ~/.local tree.
#
# By default this creates symlinks so future `git pull`s in this repo are
# picked up automatically. Use --copy if you'd rather have plain copies.

set -euo pipefail

REPO_DIR="$(cd "$(dirname "$0")" && pwd)"
SCRIPT_SRC="$REPO_DIR/bin/nvim-menu-keybindings"
DOCS_SRC="$REPO_DIR/INSTALL.md"

BIN_DEST="$HOME/.local/bin/nvim-menu-keybindings"
DOCS_DEST_DIR="$HOME/.local/share/nvim-menu-keybindings"
DOCS_DEST="$DOCS_DEST_DIR/INSTALL.md"

mode="link"

usage() {
  sed -n '2,6p' "$0"
  cat <<EOF

Usage:
  install.sh              # symlink (default)
  install.sh --copy       # copy files instead of symlinking
  install.sh --uninstall  # remove deployed files
  install.sh -h | --help  # this message
EOF
}

case "${1:-}" in
  --copy)      mode="copy" ;;
  --uninstall) mode="uninstall" ;;
  -h|--help)   usage; exit 0 ;;
  "")          ;;
  *)           echo "Unknown argument: $1" >&2; usage; exit 2 ;;
esac

if [[ ! -f $SCRIPT_SRC ]]; then
  echo "install.sh: missing $SCRIPT_SRC" >&2
  exit 1
fi

if [[ $mode == "uninstall" ]]; then
  rm -f "$BIN_DEST" "$DOCS_DEST"
  rmdir "$DOCS_DEST_DIR" 2>/dev/null || true
  echo "Removed $BIN_DEST and $DOCS_DEST_DIR/"
  exit 0
fi

mkdir -p "$(dirname "$BIN_DEST")" "$DOCS_DEST_DIR"

# Always wipe any existing destination so re-running is idempotent.
rm -f "$BIN_DEST" "$DOCS_DEST"

if [[ $mode == "link" ]]; then
  ln -s "$SCRIPT_SRC" "$BIN_DEST"
  ln -s "$DOCS_SRC" "$DOCS_DEST"
  echo "Linked $BIN_DEST -> $SCRIPT_SRC"
  echo "Linked $DOCS_DEST -> $DOCS_SRC"
else
  install -m 0755 "$SCRIPT_SRC" "$BIN_DEST"
  install -m 0644 "$DOCS_SRC" "$DOCS_DEST"
  echo "Copied $SCRIPT_SRC -> $BIN_DEST"
  echo "Copied $DOCS_SRC -> $DOCS_DEST"
fi

# Friendly PATH check.
case ":$PATH:" in
  *":$HOME/.local/bin:"*) ;;
  *) echo "Note: \$HOME/.local/bin is not on your PATH. Add it to your shell rc." ;;
esac

echo "Done. Try: nvim-menu-keybindings --print | head"
