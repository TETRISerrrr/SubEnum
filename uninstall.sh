#!/usr/bin/env bash

set -Eeuo pipefail

INSTALL_DIR="$HOME/.local/share/subenum"
BIN_FILE="$HOME/.local/bin/subenum"

echo "[*] Removing SubEnum..."

rm -rf "$INSTALL_DIR"
rm -f "$BIN_FILE"

echo "[+] SubEnum uninstalled."
echo "[+] Project source files were preserved."
