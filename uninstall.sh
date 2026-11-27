#!/usr/bin/env bash
set -e

PLASMOID_NAME="org.tada.panel"
TARGET_DIR="$HOME/.local/share/plasma/plasmoids/$PLASMOID_NAME"

echo "==> Uninstalling $PLASMOID_NAME..."
if command -v kpackagetool6 >/dev/null 2>&1; then
    kpackagetool6 --type Plasma/Applet --remove "$PLASMOID_NAME" 2>/dev/null || true
fi

rm -rf "$TARGET_DIR"
systemctl --user restart plasma-plasmashell.service

echo "==> Uninstalled Tada Panel successfully."
