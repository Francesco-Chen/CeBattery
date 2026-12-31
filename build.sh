#!/bin/zsh
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "$0")" && pwd)"
SRC="$ROOT_DIR/Sources/main.swift"
BUILD_DIR="$ROOT_DIR/build"
APP="$BUILD_DIR/CeBattery.app"
BIN="$APP/Contents/MacOS/CeBattery"
CACHE="$BUILD_DIR/cache"

BUILD_DMG=false
for arg in "$@"; do
    case "$arg" in
        --dmg)
            BUILD_DMG=true
            ;;
        *)
            echo "Unknown option: $arg" >&2
            echo "Usage: $0 [--dmg]" >&2
            exit 1
            ;;
    esac
done

if [[ -n "${MACOSX_SDK:-}" ]]; then
    SDK="$MACOSX_SDK"
elif [[ "$(xcode-select -p)" == "/Library/Developer/CommandLineTools" && -d "/Library/Developer/CommandLineTools/SDKs/MacOSX.sdk" ]]; then
    SDK="/Library/Developer/CommandLineTools/SDKs/MacOSX.sdk"
else
    SDK="$(xcrun --show-sdk-path)"
fi

RAW_VERSION="${APP_VERSION:-1.0.2}" # x-release-please-version
BUNDLE_VERSION="${RAW_VERSION#v}"

echo "🔨 Using SDK: $SDK"
echo "🔨 Building CeBattery $BUNDLE_VERSION Universal 2 binary (arm64 + x86_64) for macOS 14.0+..."

rm -rf "$APP"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources/en.lproj" "$APP/Contents/Resources/zh-Hans.lproj" "$CACHE"

# 1. Build Apple Silicon (arm64), macOS 14.0+
swiftc -sdk "$SDK" \
       -target arm64-apple-macosx14.0 \
       -module-cache-path "$CACHE" \
       "$SRC" -o "$BUILD_DIR/bin_arm64"

# 2. Build Intel (x86_64), macOS 14.0+
swiftc -sdk "$SDK" \
       -target x86_64-apple-macosx14.0 \
       -module-cache-path "$CACHE" \
       "$SRC" -o "$BUILD_DIR/bin_x86_64"

# 3. Combine into Universal 2 binary
lipo -create "$BUILD_DIR/bin_arm64" \
            "$BUILD_DIR/bin_x86_64" \
            -output "$BIN"

rm -f "$BUILD_DIR/bin_arm64" "$BUILD_DIR/bin_x86_64"
chmod +x "$BIN"

# 4. Write Info.plist
cat << EOF > "$APP/Contents/Info.plist"
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleDevelopmentRegion</key>
    <string>en</string>
    <key>CFBundleLocalizations</key>
    <array>
        <string>en</string>
        <string>zh-Hans</string>
    </array>
    <key>LSHasLocalizedDisplayName</key>
    <true/>
    <key>CFBundleDisplayName</key>
    <string>CeBattery</string>
    <key>CFBundleExecutable</key>
    <string>CeBattery</string>
    <key>CFBundleIconFile</key>
    <string>AppIcon</string>
    <key>CFBundleIdentifier</key>
    <string>io.github.francesco-chen.CeBattery</string>
    <key>CFBundleInfoDictionaryVersion</key>
    <string>6.0</string>
    <key>CFBundleName</key>
    <string>CeBattery</string>
    <key>CFBundlePackageType</key>
    <string>APPL</string>
    <key>CFBundleShortVersionString</key>
    <string>${BUNDLE_VERSION}</string>
    <key>CFBundleVersion</key>
    <string>${BUNDLE_VERSION}</string>
    <key>LSMinimumSystemVersion</key>
    <string>14.0</string>
    <key>NSHighResolutionCapable</key>
    <true/>
</dict>
</plist>
EOF

# 5. Localized display names (EN: CeBattery, ZH: 测灵石)
cat << 'EOF' > "$APP/Contents/Resources/en.lproj/InfoPlist.strings"
"CFBundleName" = "CeBattery";
"CFBundleDisplayName" = "CeBattery";
EOF

cat << 'EOF' > "$APP/Contents/Resources/zh-Hans.lproj/InfoPlist.strings"
"CFBundleName" = "测灵石";
"CFBundleDisplayName" = "测灵石";
EOF

# 6. Copy icon and default frosted-glass config
cp "$ROOT_DIR/Resources/AppIcon.icns" "$APP/Contents/Resources/AppIcon.icns"
cp "$ROOT_DIR/Resources/AppIcon.png" "$APP/Contents/Resources/AppIcon.png"
cp "$ROOT_DIR/glass_config.json" "$APP/Contents/Resources/glass_config.json"

touch "$APP"
echo "Done: $APP"
echo "Supported OS: macOS 14.0+ / macOS 15.0 Sequoia and newer"
echo "Architectures: Apple Silicon (arm64) + Intel (x86_64) Universal 2"

if [[ "$BUILD_DMG" == true ]]; then
    "$ROOT_DIR/scripts/create_dmg.sh" "$APP" "$BUILD_DIR/CeBattery-macOS-Universal.dmg" "CeBattery"
fi
