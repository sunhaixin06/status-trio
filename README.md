# Status Trio DIY

**English** · [简体中文](README.zh-Hans.md) · [繁體中文](README.zh-Hant.md) · [日本語](README.ja.md) · [한국어](README.ko.md) · [Español](README.es.md) · [Français](README.fr.md) · [Deutsch](README.de.md) · [Português (Brasil)](README.pt-BR.md) · [Русский](README.ru.md)

Status Trio DIY is a native macOS status monitor based on Status Trio. The `diy/tech-bold` branch replaces the circular menu-bar layout with a compact status strip. Show battery, connection, volume, or hardware readings in the menu bar, Dock, or both.

![Three Status Trio DIY layouts in light, dark, low-battery and offline, and muted states](screenshots/status-trio-diy-layouts.png)

## Layouts and readings

Open **Settings → App Icon → Overall Appearance** to compare all three layouts in light and dark mode. The comparison can show normal, charging, muted, and low-battery/offline scenarios without changing your Mac's actual state.

| Layout | What it shows |
| --- | --- |
| **Compact row** | The shortest option: battery, connection, and the right-hand indicator, with no surrounding capsule. |
| **Three cells** | One capsule with thin dividers separating the three readings. |
| **Dual link capsules** | Battery in one capsule, connection and the right-hand indicator in the other. Shows the Wi-Fi band or LAN label when available. |

- **Primary Meter:** choose Mac battery, AirPods battery, or a hardware metric. AirPods readings depend on device availability and permission; choose a fallback when they are unavailable.
- **Middle Icon:** choose network, Bluetooth device, current input source, battery percentage, power in watts, or charging status.
- **Bottom Indicator:** choose volume, Wi-Fi, battery, a custom hardware metric, or hidden. Pick four dots, a horizontal bar, or a vertical bar. Custom readings show the value and unit alongside the meter, without an extra glyph. **Reading Size** adjusts the text from 85% to 120%.
- **Appearance:** adjust meter thickness and icon size. The animated charging bolt can be enabled separately for the menu bar and Dock.

Click the status icon to open the panel. The panel retains battery details and power flow, network and Bluetooth devices, audio and brightness controls, and hardware monitoring. This revision adds measured memory-pressure percentages when available, a 60-second app energy ranking with GPU attribution where supported, and local IP display without Location permission. Showing the Wi-Fi network name can still require permission.

## Main icon slot

Settings → App Icon → Main icon → Appearance → **Main icon slot** decides what the menu-bar slot that normally shows the main icon displays: the main icon (default), nothing, or one of your rings standing in for it.

- **Hidden** removes the slot without leaving a clickable or focusable gap; the other rings keep their position, order and switches.
- **A ring** draws that ring's scene in the slot while the ring keeps its own item, so an already-disabled ring can be the stand-in.
- A ring that is deleted or turned back into text falls back to the main icon; choosing Hidden never falls back.

## Install the local DIY build

The verified local package is **1.13.1 (build 138), Apple Silicon**, named `Status-Trio-DIY-1.13.1-138-arm64.dmg`. Open the DMG and drag **Status Trio DIY.app** to **Applications**. The DIY bundle ID is `local.statustrio.diy.status-strip`, separate from the upstream app.

- The package is ad-hoc signed, not notarized, and intended for local use. Power controls that require the privileged helper do not work with this signature.
- The DIY package disables upstream automatic updates and production telemetry. The official Homebrew cask and upstream releases install **Status Trio**, not this DIY build.
- The deployment target is macOS 13. That target was checked in the binary; Ventura runtime testing is still pending.
- Download: [Gitee releases](https://gitee.com/sidney_admin/status-trio-diy/releases) · [GitHub releases](https://github.com/sunhaixin06/status-trio/releases)

## Build and verify

Build with a Swift 6 toolchain and macOS 26 SDK or later. For a fresh build of the phone battery helper, install `autoconf`, `automake`, `libtool`, and `pkg-config` first; see the [helper build notes](Support/MobileBatteryHelper/ThirdPartyNotices/NOTICE.md).

```bash
git clone --branch diy/tech-bold https://github.com/sunhaixin06/status-trio.git status-trio-diy
# Gitee mirror: git clone --branch diy/tech-bold https://gitee.com/sidney_admin/status-trio-diy.git status-trio-diy
cd status-trio-diy
bash scripts/verify-local.sh full
bash scripts/package-diy.sh 138 ./dist/diy
```

The packaging script builds for the current Mac's architecture; it does not launch, install, or publish the app. Use a build number above the base number in `Support/Info.plist` and a new number or output location if the DMG already exists. For documentation-only edits, run `bash scripts/verify-local.sh docs`.

Build 138 integrates upstream `main` (`8623e5ea8`) into `diy/tech-bold` file by file, keeping the DIY status strip instead of replacing the branch. All 5304 Swift tests, the `verify-local.sh full` profile, release compilation, bundle contracts and read-only DMG verification passed. Visible UI and physical accessories were not tested. `scripts/release-gitee.sh` packages, pushes both mirrors and publishes a Gitee release in one step; it reads `GITEE_TOKEN` from the environment.

## Upstream and licensing

The original Status Trio was created by [lingyired](https://github.com/lingyired). Official releases and older screenshots are from the [upstream project](https://github.com/lingyired/status-trio).

Copyright 2026 lingyired. Licensed under [Apache-2.0](LICENSE); see [NOTICE](NOTICE) and [third-party licenses](docs/legal/third-party-licenses.md).
