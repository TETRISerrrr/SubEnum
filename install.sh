#!/usr/bin/env bash

set -Eeuo pipefail

PROJECT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
INSTALL_DIR="$HOME/.local/share/subenum"
BIN_DIR="$HOME/.local/bin"

echo "[*] Installing SubEnum..."

for cmd in bash curl dig jq; do
    if ! command -v "$cmd" >/dev/null 2>&1; then
        echo "[-] Missing dependency: $cmd"
        exit 1
    fi
done

mkdir -p "$INSTALL_DIR" "$BIN_DIR"

cp -r "$PROJECT_DIR/config" "$INSTALL_DIR/"
cp -r "$PROJECT_DIR/modules" "$INSTALL_DIR/"
cp -r "$PROJECT_DIR/wordlists" "$INSTALL_DIR/"

cp "$PROJECT_DIR/subenum.sh" "$INSTALL_DIR/"

cat > "$BIN_DIR/subenum" <<'LAUNCHER'
#!/usr/bin/env bash
exec "$HOME/.local/share/subenum/subenum.sh" "$@"
LAUNCHER

chmod +x "$BIN_DIR/subenum"
chmod +x "$INSTALL_DIR/subenum.sh"

echo "[+] SubEnum installed successfully."
echo "[*] Command: subenum"
echo "[*] Location: $INSTALL_DIR"

if [[ ":$PATH:" != *":$BIN_DIR:"* ]]; then
    echo "[!] Add this to your shell configuration:"
    echo 'export PATH="$HOME/.local/bin:$PATH"'
fi
