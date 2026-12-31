#!/bin/zsh
set -euo pipefail

APP_PATH="${1:-build/CeBattery.app}"
OUT_DMG="${2:-build/CeBattery-macOS-Universal.dmg}"
VOL_NAME="${3:-CeBattery}"

if [[ ! -d "$APP_PATH" ]]; then
    echo "Error: app bundle not found at $APP_PATH" >&2
    exit 1
fi

STAGING="$(mktemp -d)"
trap 'rm -rf "$STAGING"' EXIT

APP_NAME="$(basename "$APP_PATH")"
echo "Staging $APP_NAME for DMG..."
ditto "$APP_PATH" "$STAGING/$APP_NAME"
ln -s /Applications "$STAGING/Applications"

mkdir -p "$(dirname "$OUT_DMG")"
rm -f "$OUT_DMG"

echo "Creating compressed DMG at $OUT_DMG..."
hdiutil create \
    -volname "$VOL_NAME" \
    -srcfolder "$STAGING" \
    -ov \
    -format UDZO \
    -imagekey zlib-level=9 \
    "$OUT_DMG"

echo "Verifying DMG integrity..."
hdiutil verify "$OUT_DMG"

ls -lh "$OUT_DMG"
echo "Done: $OUT_DMG"
