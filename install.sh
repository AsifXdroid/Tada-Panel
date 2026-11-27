#!/usr/bin/env bash
set -e

PLASMOID_NAME="org.tada.panel"
SRC_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/package" && pwd)"
TARGET_DIR="$HOME/.local/share/plasma/plasmoids/$PLASMOID_NAME"

echo "==> Installing $PLASMOID_NAME..."

mkdir -p "$TARGET_DIR"
cp -r "$SRC_DIR/"* "$TARGET_DIR/"
chmod +x "$TARGET_DIR"/contents/ui/*.sh

echo "==> Refreshing Plasma cache..."
if command -v kpackagetool6 >/dev/null 2>&1; then
    kpackagetool6 --type Plasma/Applet --upgrade "$TARGET_DIR" 2>/dev/null || true
fi

echo "==> Restarting plasmashell..."
systemctl --user restart plasma-plasmashell.service

echo "==> Successfully installed Tada Panel!"
echo "You can now add 'Tada Panel' to your panel or desktop via 'Add Widgets...'."
