<p align="center">
  <img src="Resources/AppIcon.png" width="128" height="128" alt="CeBattery icon">
</p>

<h1 align="center">CeBattery (测灵石)</h1>

<p align="center">
  A native frosted-glass macOS app for monitoring real battery SOH, power wattage, temperature, and display specs on Apple Silicon & Intel Macs.
</p>

<p align="center">
  <strong>English</strong> | <a href="README_ZH.md">简体中文</a>
</p>

<p align="center">
  <a href="https://github.com/Francesco-Chen/CeBattery/actions/workflows/release.yml">
    <img src="https://github.com/Francesco-Chen/CeBattery/actions/workflows/release.yml/badge.svg" alt="Build & Release">
  </a>
  <a href="https://github.com/Francesco-Chen/CeBattery/releases/latest">
    <img src="https://img.shields.io/github/v/release/Francesco-Chen/CeBattery" alt="Latest Release">
  </a>
  <a href="LICENSE">
    <img src="https://img.shields.io/github/license/Francesco-Chen/CeBattery" alt="MIT License">
  </a>
</p>

---

## 📸 Screenshot

<p align="center">
  <img src="docs/screenshot-en.png" width="680" alt="CeBattery screenshot captured by GitHub Actions">
</p>

> *Auto-captured by [GitHub Actions](https://github.com/Francesco-Chen/CeBattery/actions/workflows/release.yml) on a macOS runner. Cloud macOS runners do not have a physical battery, so capacity/SOH values reflect the CI environment.*

## ⬇️ Download

Download the latest Universal 2 build (`arm64` + `x86_64`, macOS 14.0+) from [**Releases**](https://github.com/Francesco-Chen/CeBattery/releases/latest):

- **Installer (recommended)**: `CeBattery-macOS-Universal.dmg` — open and drag `CeBattery.app` into `Applications`
- **Portable Archive**: `CeBattery-macOS-Universal.zip`
- **Checksums**: `SHA256SUMS.txt`

> **Gatekeeper Tip**: If macOS blocks launching after installing, allow it in **System Settings → Privacy & Security** or remove the quarantine attribute with:
> ```bash
> xattr -cr /Applications/CeBattery.app
> ```

## ✨ Features

- **True Physical Battery Health (SOH)**: Uses the standard physical formula `SOH = (Full Charge Capacity / Design Capacity) × 100%` and shows the exact ratio right below the gauge (e.g. `SOH: 3721 / 5103 mAh`).
- **Real-Time Power (W) & Adapter Detection**: Calculates live charge/discharge wattage from voltage and signed amperage (handles IOKit 64-bit two's complement values) and displays the rated wattage of the connected adapter.
- **Battery Temperature (°C)**: Reads `Temperature` (0.1 K) and `VirtualTemperature` (0.01 °C) from `AppleSmartBattery` and converts accurately to Celsius.
- **Apple Silicon & Intel Universal Support**: Dynamically detects Mac model and CPU via `sysctl`, reads accurate state-of-charge percentage via `IOKit.ps`, and avoids locale grouping-separator bugs (e.g. `.` thousands separators in European locales).
- **Display Specifications**: Lists every connected display with its localized name, logical viewport size, Retina scale factor, and physical pixel resolution.
- **Bilingual UI (English / 简体中文)**: Automatically follows the macOS system language (`CeBattery` in English, `测灵石` in Chinese), with a one-click **`EN` / `中文`** switcher in the header that updates the UI, window title, and menu bar live (persisted via `UserDefaults`).
- **Native Frosted-Glass UI**: Built with SwiftUI + AppKit (`NSVisualEffectView`), resizable window, and full macOS menu bar with `⌘Q` (Quit), `⌘W` (Close), `⌘M` (Minimize), and `⌘H` (Hide).
- **Universal 2 Binary**: Compiles for both `arm64` and `x86_64` targeting **macOS 14.0+** (compatible with macOS 15.0 Sequoia and newer).

## 🛠️ Requirements

- macOS 14.0 or later
- Xcode Command Line Tools (`xcode-select --install`)

## 🚀 Build & Run

```bash
git clone https://github.com/Francesco-Chen/CeBattery.git
cd CeBattery
chmod +x build.sh
./build.sh
open build/CeBattery.app
```

To also package a styled Retina `.dmg` installer (`build/CeBattery-macOS-Universal.dmg`):

```bash
pip install dmgbuild   # optional: enables custom drag-and-drop background & icon layout
./build.sh --dmg
```

To build against a specific macOS SDK:

```bash
MACOSX_SDK=/Library/Developer/CommandLineTools/SDKs/MacOSX.sdk ./build.sh
```

> **Gatekeeper Tip**: If macOS blocks the app after transferring it to another Mac, remove the quarantine attribute with:
> ```bash
> xattr -cr /Applications/CeBattery.app
> ```

## 🎨 Glass Appearance Config

Both the repo root and `CeBattery.app/Contents/Resources/` include `glass_config.json`:

```json
{
  "bgTint": 0.0,
  "cardOpacity": 0.3,
  "borderOpacity": 0.4
}
```

## 🧰 Helper Script & CLI Options

Render a Retina `@2x` window screenshot directly from the app binary (used by GitHub Actions):

```bash
build/CeBattery.app/Contents/MacOS/CeBattery --screenshot docs/screenshot-en.png --lang en
build/CeBattery.app/Contents/MacOS/CeBattery --screenshot docs/screenshot-zh.png --lang zh
```

Crop any square artwork into a 1024×1024 macOS Squircle icon with drop shadow using `scripts/crop_apple_icon.swift`:

```bash
swift scripts/crop_apple_icon.swift <input-image-path> <output-png-path>
```

## 🔄 Automated Releases

This repository uses [Release Please](https://github.com/googleapis/release-please-action) for fully automated versioning, changelog generation, and GitHub Releases:

1. Push commits to `main` using [Conventional Commits](https://www.conventionalcommits.org/) (e.g. `feat: ...`, `fix: ...`, `perf: ...`).
2. Release Please automatically opens/updates a Release PR bumping the version and updating `CHANGELOG.md` and `build.sh`.
3. Merging the Release PR automatically creates the `vX.Y.Z` tag and GitHub Release, compiles the Universal 2 app on `macos-15`, verifies and packages `CeBattery-macOS-Universal.dmg` + `CeBattery-macOS-Universal.zip` + `SHA256SUMS.txt`, and attaches them to the release.

## 📁 Project Structure

```text
CeBattery/
├── Sources/
│   └── main.swift              # SwiftUI + AppKit source code (EN/ZH)
├── Resources/
│   ├── AppIcon.icns            # macOS icon bundle
│   └── AppIcon.png             # High-resolution icon
├── scripts/
│   ├── create_dmg.sh           # Styled DMG packager (dmgbuild + hdiutil fallback)
│   ├── dmg_settings.py         # dmgbuild window layout & Retina background config
│   ├── generate_dmg_bg.swift   # CoreGraphics DMG drag-and-drop background generator
│   └── crop_apple_icon.swift   # Apple HIG squircle icon generator
├── glass_config.json           # Frosted-glass opacity config
├── build.sh                    # Universal 2 build & bundle script
├── LICENSE                     # MIT License
├── README.md                   # English README
└── README_ZH.md                # Simplified Chinese README
```

## 📄 License

Released under the [MIT License](LICENSE).
