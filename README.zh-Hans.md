# Status Trio DIY

[English](README.md) · **简体中文** · [繁體中文](README.zh-Hant.md) · [日本語](README.ja.md) · [한국어](README.ko.md) · [Español](README.es.md) · [Français](README.fr.md) · [Deutsch](README.de.md) · [Português (Brasil)](README.pt-BR.md) · [Русский](README.ru.md)

Status Trio DIY 是基于 Status Trio 改造的原生 macOS 状态监控应用。`diy/tech-bold` 分支用紧凑状态条取代菜单栏里的圆环布局，可在菜单栏、程序坞，或两处同时查看电量、连接、音量和自定义硬件指标。

![Status Trio DIY 的三种布局，分别展示浅色、深色、低电断网和静音状态](screenshots/status-trio-diy-layouts.png)

## 布局与读数

打开 **设置 → 应用图标 → 整体外观**，可以并排对比三种布局的浅色和深色效果。预览可切换正常、充电、静音、低电断网，不会改变 Mac 的实际状态。

| 布局 | 区别 |
| --- | --- |
| **极简横排** | 不加外框，把电量、连接和右侧指标排成一行，最省菜单栏空间。 |
| **一体三格** | 电量、连接和右侧指标共用一个胶囊，用细分隔线区分。 |
| **连接双舱** | 电量独立一舱，连接和右侧指标合用一舱；网络可用时可显示 Wi-Fi 频段或 LAN 标签。 |

- **主量表**：可选本机电池、AirPods 电量或自定义硬件指标。AirPods 读数取决于设备和授权，不可用时可设置回退来源。
- **中间图标**：可选网络、蓝牙设备、当前输入法、电池百分比、功耗或充电状态。
- **底部显示**：可选音量、Wi-Fi、电池、自定义硬件指标或隐藏。量表支持四点、横条和竖条。自定义项只显示数值、单位和所选量表，不附加温度计等图标；**读数大小**可在 85%–120% 之间调整。
- **外观与充电**：可调节图标大小和量表粗细；充电闪电动画可分别在菜单栏和程序坞开启。

点击状态图标打开面板，原有电池详情、功耗流向、网络、蓝牙、音频、亮度和硬件监控仍可使用。本次适配新增了可用时的内存压力百分比、最近 60 秒的应用能耗排行（支持时纳入 GPU 能耗归因），以及未授权定位时显示内网 IP。读取 Wi-Fi 名称仍可能需要定位权限。

## 主图标位置

设置 → 应用图标 → 主图标 → 外观 → **主图标位置** 决定菜单栏里原本放主图标的位置显示什么：主图标（默认）、什么都不显示，或用某个圆环顶替。

- **隐藏**：整个位置从菜单栏移除，不留可点击或可聚焦的空位；其他圆环的位置、顺序和开关都不变。
- **改用圆环**：该圆环的图形画在这个位置，圆环自己那条仍然保留，所以已禁用的圆环也能拿来顶替。
- 圆环被删除或改回文字后回退到主图标；显式选择「隐藏」不会回退。

## 安装本地 DIY 版

已验证的本地安装包是 **1.13.1（构建 138），适用于 Apple Silicon**，文件名为 `Status-Trio-DIY-1.13.1-138-arm64.dmg`。打开 DMG，把 **Status Trio DIY.app** 拖入 **应用程序**。DIY 的 Bundle ID 是 `local.statustrio.diy.status-strip`，与上游版分开。

- 安装包使用本地临时签名（ad-hoc），未经 Apple 公证。依赖特权助手的电源控制在此签名下不可用。
- DIY 安装包关闭上游自动更新和生产遥测。上游 Homebrew Cask 与 GitHub 发行包安装的是原版 **Status Trio**，不是 DIY。
- 部署目标为 macOS 13，已检查二进制兼容目标，尚未在 Ventura 上运行验证。
- 下载：[Gitee 发行版](https://gitee.com/sidney_admin/status-trio-diy/releases) · [GitHub Releases](https://github.com/sunhaixin06/status-trio/releases)

## 源码构建与验证

构建需要 Swift 6 工具链及 macOS 26 或更新的 SDK。首次从源码构建手机电量助手时，先安装 `autoconf`、`automake`、`libtool` 和 `pkg-config`。详见[辅助组件构建说明](Support/MobileBatteryHelper/ThirdPartyNotices/NOTICE.md)。

```bash
git clone --branch diy/tech-bold https://github.com/sunhaixin06/status-trio.git status-trio-diy
# Gitee mirror: git clone --branch diy/tech-bold https://gitee.com/sidney_admin/status-trio-diy.git status-trio-diy
cd status-trio-diy
bash scripts/verify-local.sh full
bash scripts/package-diy.sh 138 ./dist/diy
```

打包脚本按当前 Mac 的架构生成产物，不会启动、安装或发布应用。构建号须大于 `Support/Info.plist` 中的基础构建号；如果同名 DMG 已存在，请使用新的构建号或输出目录。仅修改文档时，运行 `bash scripts/verify-local.sh docs`。

构建 138 把上游 `main`（`8623e5ea8`）逐文件结合进 `diy/tech-bold`，保留 DIY 状态条而不是整包替换。5304 项 Swift 测试、`verify-local.sh full`、Release 编译、应用包契约和 DMG 只读挂载校验全部通过；未做可见界面和实体外设实测。`scripts/release-gitee.sh` 可一次完成打包、双远端推送与 Gitee 发行版发布，令牌从环境变量 `GITEE_TOKEN` 读取。

## 上游与许可

Status Trio 原项目由 [lingyired](https://github.com/lingyired) 创建。正式发行包和旧版截图均来自[上游项目](https://github.com/lingyired/status-trio)。

Copyright 2026 lingyired。项目使用 [Apache-2.0](LICENSE) 许可证，另见 [NOTICE](NOTICE) 和[第三方许可](docs/legal/third-party-licenses.md)。
