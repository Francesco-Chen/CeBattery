<p align="center">
  <img src="Resources/AppIcon.png" width="128" height="128" alt="测灵石图标">
</p>

<h1 align="center">测灵石 (CeBattery)</h1>

<p align="center">
  原生 macOS 磨砂玻璃电池健康度 (SOH)、实时功率、温度与屏幕规格监控工具
</p>

<p align="center">
  <a href="README.md">English</a> | <strong>简体中文</strong>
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

## 📸 界面预览

<p align="center">
  <img src="docs/screenshot-zh.png" width="680" alt="测灵石 GitHub Actions 自动截图">
</p>

> *本截图由 [GitHub Actions](https://github.com/Francesco-Chen/CeBattery/actions/workflows/release.yml) 在云端 macOS Runner 上自动编译并截取。云端 Mac Runner 通常没有物理电池，因此容量 / SOH 数值仅反映 CI 环境。*

## ⬇️ 下载

前往 [**Releases**](https://github.com/Francesco-Chen/CeBattery/releases/latest) 下载最新 Universal 2 安装包（支持 Apple Silicon + Intel，macOS 14.0+）：

- **DMG 安装包（推荐）**：`CeBattery-macOS-Universal.dmg` — 打开后将 `CeBattery.app` 拖入 `Applications` 即可安装
- **便携压缩包**：`CeBattery-macOS-Universal.zip`
- **校验文件**：`SHA256SUMS.txt`

> **提示**：如安装后首次打开遇到 macOS 安全隔离（Gatekeeper）拦截，可在「系统设置 → 隐私与安全性」点击「仍要打开」，或在终端执行：
> ```bash
> xattr -cr /Applications/CeBattery.app
> ```

## ✨ 功能特性

- **真实物理电池健康度 (SOH)**：统一按行业标准公式 `SOH = (充满最大容量 FCC ÷ 出厂设计容量 Design Capacity) × 100%` 计算，并在圆环下方直接展示分式依据（如 `SOH: 3721 / 5103 mAh`）。
- **实时充/放电功率 (W) 与适配器识别**：结合电压与有符号电流（兼容 IOKit 64 位补码）计算充放电瓦数，并在连接电源时显示适配器标称功率。
- **电芯温度监控 (°C)**：读取 `AppleSmartBattery` 的 `Temperature`（0.1 K）与 `VirtualTemperature`（0.01 °C）传感器数据，准确换算为摄氏度。
- **全架构动态兼容**：同时支持 **Apple Silicon** 与 **Intel Mac**，自动通过 `sysctl` 识别机型与处理器型号，通过 `IOKit.ps` 准确读取电量百分比，并屏蔽欧洲等区域千位分隔符对数字显示的影响。
- **屏幕规格检测**：列出所有连接显示器的名称、逻辑视口尺寸、Retina 缩放倍率与真实物理像素分辨率。
- **中英文双语支持**：自动跟随 macOS 系统语言（英文显示 **CeBattery**，中文显示 **测灵石**），顶栏内置 **`EN` / `中文`** 一键切换按钮，实时同步更新界面、窗口标题与菜单栏并持久化记忆偏好。
- **原生磨砂玻璃界面**：基于 SwiftUI + AppKit（`NSVisualEffectView`）打造，支持窗口缩放与标准 macOS 菜单栏（含 `⌘Q` 退出、`⌘W` 关闭、`⌘M` 最小化、`⌘H` 隐藏）。
- **低版本系统兼容**：编译为 Universal 2（`arm64` + `x86_64`）通用二进制，最低支持 **macOS 14.0+**（兼容 macOS 15.0 Sequoia 及更新版本）。

## 🛠️ 环境要求

- macOS 14.0 或更高版本
- Xcode Command Line Tools（`xcode-select --install`）

## 🚀 构建与运行

```bash
git clone https://github.com/Francesco-Chen/CeBattery.git
cd CeBattery
chmod +x build.sh
./build.sh
open build/CeBattery.app
```

如需同时生成带拖拽引导界面的 `.dmg` 安装包（`build/CeBattery-macOS-Universal.dmg`）：

```bash
pip install dmgbuild   # 可选：启用自定义视网膜背景与拖拽引导布局
./build.sh --dmg
```

如需指定其他 macOS SDK，可通过环境变量传入：

```bash
MACOSX_SDK=/Library/Developer/CommandLineTools/SDKs/MacOSX.sdk ./build.sh
```

> **提示**：如将打包好的 `CeBattery.app` 拷贝至另一台 Mac 后遇到系统安全隔离（Gatekeeper）拦截，可在终端执行：
> ```bash
> xattr -cr /Applications/CeBattery.app
> ```

## 🎨 自定义磨砂玻璃参数

项目根目录与打包后的 `CeBattery.app/Contents/Resources/` 中均包含 `glass_config.json`，可按需调整透明度与边框强度：

```json
{
  "bgTint": 0.0,
  "cardOpacity": 0.3,
  "borderOpacity": 0.4
}
```

## 🧰 命令行参数与辅助脚本

支持直接通过命令行生成 `@2x` 视网膜窗口截图（GitHub Actions 自动截图即基于此实现）：

```bash
build/CeBattery.app/Contents/MacOS/CeBattery --screenshot docs/screenshot-en.png --lang en
build/CeBattery.app/Contents/MacOS/CeBattery --screenshot docs/screenshot-zh.png --lang zh
```

使用 `scripts/crop_apple_icon.swift` 可将任意正方形原画裁剪为符合 Apple HIG 规范的 1024×1024 Squircle 圆角阴影图标：

```bash
swift scripts/crop_apple_icon.swift <input-image-path> <output-png-path>
```

## 🔄 自动发版

本项目已接入 [Release Please](https://github.com/googleapis/release-please-action)，实现全自动版本号管理、`CHANGELOG.md` 生成与 GitHub Release 发布：

1. 按 [Conventional Commits](https://www.conventionalcommits.org/) 规范提交到 `main`（例如 `feat: ...`、`fix: ...`、`perf: ...`）。
2. GitHub Actions 会自动创建/更新 Release PR，自动推算版本号并同步更新 `CHANGELOG.md` 与 `build.sh`。
3. 合并该 Release PR 后，将自动打上 `vX.Y.Z` 标签、在 `macos-15` 编译 Universal 2 应用、校验并打包 `CeBattery-macOS-Universal.dmg` / `CeBattery-macOS-Universal.zip` / `SHA256SUMS.txt` 并上传到 GitHub Release。

## 📁 目录结构

```text
CeBattery/
├── Sources/
│   └── main.swift              # SwiftUI + AppKit 主程序源码（中英双语）
├── Resources/
│   ├── AppIcon.icns            # macOS 应用图标集
│   └── AppIcon.png             # 高清应用图标
├── scripts/
│   ├── create_dmg.sh           # 美化版 DMG 打包脚本（dmgbuild + hdiutil 兜底）
│   ├── dmg_settings.py         # dmgbuild 窗口布局与视网膜背景配置
│   ├── generate_dmg_bg.swift   # CoreGraphics 拖拽引导背景图生成脚本
│   └── crop_apple_icon.swift   # Apple HIG 圆角阴影图标裁剪脚本
├── glass_config.json           # 磨砂玻璃外观配置
├── build.sh                    # Universal 2 构建与打包脚本
├── LICENSE                     # MIT 开源协议
├── README.md                   # 英文说明文档
└── README_ZH.md                # 简体中文说明文档
```

## 📄 开源协议

本项目基于 [MIT License](LICENSE) 开源。
