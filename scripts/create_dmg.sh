#!/bin/zsh
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
APP_PATH="${1:-$ROOT_DIR/build/CeBattery.app}"
OUT_DMG="${2:-$ROOT_DIR/build/CeBattery-macOS-Universal.dmg}"
VOL_NAME="${3:-CeBattery}"

if [[ ! -d "$APP_PATH" ]]; then
    echo "Error: app bundle not found at $APP_PATH" >&2
    exit 1
fi

mkdir -p "$(dirname "$OUT_DMG")"
rm -f "$OUT_DMG"

# Resolve dmgbuild (env override -> PATH -> repo build venv)
DMGBUILD_BIN=""
if [[ -n "${DMGBUILD:-}" && -x "${DMGBUILD:-}" ]]; then
    DMGBUILD_BIN="$DMGBUILD"
elif command -v dmgbuild >/dev/null 2>&1; then
    DMGBUILD_BIN="$(command -v dmgbuild)"
elif [[ -x "$ROOT_DIR/build/dmg-venv/bin/dmgbuild" ]]; then
    DMGBUILD_BIN="$ROOT_DIR/build/dmg-venv/bin/dmgbuild"
fi

SETTINGS_FILE="$ROOT_DIR/scripts/dmg_settings.py"
BG_FILE="$ROOT_DIR/Resources/dmg-background.png"
ICON_FILE="$ROOT_DIR/Resources/AppIcon.icns"

if [[ -n "$DMGBUILD_BIN" && -f "$SETTINGS_FILE" ]]; then
    echo "Creating styled Retina drag-and-drop DMG with dmgbuild ($DMGBUILD_BIN)..."
    "$DMGBUILD_BIN" \
        -s "$SETTINGS_FILE" \
        -D app="$APP_PATH" \
        -D background="$BG_FILE" \
        -D icon="$ICON_FILE" \
        "$VOL_NAME" \
        "$OUT_DMG"
else
    echo "Note: dmgbuild not found; falling back to plain hdiutil DMG."
    echo "      Install dmgbuild ('pip install dmgbuild') for the styled drag-and-drop installer UI."
    STAGING="$(mktemp -d)"
    trap 'rm -rf "$STAGING"' EXIT
    APP_NAME="$(basename "$APP_PATH")"
    echo "Staging $APP_NAME for DMG..."
    ditto "$APP_PATH" "$STAGING/$APP_NAME"
    ln -s /Applications "$STAGING/Applications"
    hdiutil create \
        -volname "$VOL_NAME" \
        -srcfolder "$STAGING" \
        -ov \
        -format UDZO \
        -imagekey zlib-level=9 \
        "$OUT_DMG"
fi

echo "Verifying DMG integrity..."
hdiutil verify "$OUT_DMG"

ls -lh "$OUT_DMG"
echo "Done: $OUT_DMG"
