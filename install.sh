#!/usr/bin/env bash
# install.sh — Run this from WSL2 to install the clip-img command
#
# Usage:
#   bash install.sh

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BIN="$HOME/.local/bin/clip-img"

mkdir -p "$HOME/.local/bin"
cp "$SCRIPT_DIR/scripts/clip-img" "$BIN"
chmod +x "$BIN"

# Ensure ~/.local/bin is in PATH
if ! echo "$PATH" | grep -q "$HOME/.local/bin"; then
    echo 'export PATH="$HOME/.local/bin:$PATH"' >> "$HOME/.bashrc"
    echo "Added ~/.local/bin to PATH in ~/.bashrc"
fi

echo "Installed: $BIN"
echo ""
echo "Next step — run this in PowerShell (Windows side):"
echo "  powershell -ExecutionPolicy Bypass -File $(wslpath -w "$SCRIPT_DIR/install.ps1")"
