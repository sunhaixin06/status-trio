# Status Trio DIY

[English](README.md) · [简体中文](README.zh-Hans.md) · **繁體中文** · [日本語](README.ja.md) · [한국어](README.ko.md) · [Español](README.es.md) · [Français](README.fr.md) · [Deutsch](README.de.md) · [Português (Brasil)](README.pt-BR.md) · [Русский](README.ru.md)

Status Trio DIY 是以 Status Trio 為基礎的原生 macOS 狀態監控程式。`diy/tech-bold` 分支以緊湊狀態列取代圓環版面，可在選單列、Dock，或兩處同時查看電量、連線、音量和自訂硬體指標。

![Status Trio DIY 的三種版面，分別呈現淺色、深色、低電量且離線，以及靜音狀態](screenshots/status-trio-diy-layouts.png)

## 版面與讀數

在 **設定 → 應用程式圖示 → 整體外觀** 可以並排比較三種版面的淺色及深色效果。預覽可切換正常、充電、靜音及低電量且離線，不會改變 Mac 的實際狀態。

| 版面 | 顯示方式 |
| --- | --- |
| **極簡橫排** | 不加外框，將電量、連線與右側指標排成一列。 |
| **一體三格** | 三個指標共用一個膠囊，以細線分隔。 |
| **連線雙艙** | 電量獨立一艙，連線與右側指標共用另一艙。可取得資料時會顯示 Wi-Fi 頻段或 LAN 標籤。 |

- **頂部圓弧**：可選本機電池、AirPods 電量或硬體指標。AirPods 讀數視裝置及授權而定，無法取得時可指定備用來源。
- **中間圖示**：可選網路、藍牙裝置、目前輸入來源、電池百分比、功率（瓦）或充電狀態。
- **底部指示器**：可選音量、Wi-Fi、電池、自訂硬體指標或隱藏。支援四點、橫條及直條；自訂指標只顯示數值、單位和量表，不另加圖示。**讀數大小**可在 85% 至 120% 之間調整。
- **外觀與充電**：可調整圖示大小和量表粗細。充電閃電動畫可分別在選單列及 Dock 啟用。

點按狀態圖示即可開啟面板，查看電池詳細資料、電力流向、網路、藍牙、音訊、亮度和硬體監控。本版新增可取得時的記憶體壓力百分比、最近 60 秒的 App 耗能排行（支援時納入 GPU 耗能歸因），以及未授予定位權限時的區域網路 IP 顯示。讀取 Wi-Fi 名稱仍可能需要定位權限。

## 主圖示位置

設定 → 應用程式圖示 → 主圖示 → 外觀 → **主圖示位置** 決定選單列中原本放主圖示的位置顯示什麼：主圖示（預設）、什麼都不顯示，或以某個圓環取代。

- **隱藏**：整個位置從選單列移除，不留可點擊或可聚焦的空位；其他圓環的位置、順序與開關都不變。
- **改用圓環**：該圓環的圖形畫在這個位置，圓環自己那一條仍然保留，因此已停用的圓環也能拿來取代。
- 圓環被刪除或改回文字後回退到主圖示；明確選擇「隱藏」不會回退。

## 安裝本機 DIY 版

已驗證的本機套件為 **1.13.1（組建 138），適用於 Apple Silicon**。開啟 `Status-Trio-DIY-1.13.1-138-arm64.dmg`，將 **Status Trio DIY.app** 拖入 **應用程式**。套件識別碼 `local.statustrio.diy.status-strip` 與上游版不同。

- 套件使用臨時簽署（ad-hoc），未經 Apple 公證。需要特權輔助程式的電源控制無法在此簽署下使用。
- DIY 套件停用上游自動更新和正式環境的遙測。官方 Homebrew Cask 和發行套件安裝的是原版，而非 DIY。
- 已從二進位檔確認部署目標為 macOS 13；尚未在 Ventura 上執行驗證。
- 下載：[Gitee 發行版](https://gitee.com/sidney_admin/status-trio-diy/releases) · [GitHub Releases](https://github.com/sunhaixin06/status-trio/releases)

## 從原始碼建置與驗證

建置需要 Swift 6 工具鏈與 macOS 26 或更新版本的 SDK。首次從原始碼建置手機電量輔助程式前，請安裝 `autoconf`、`automake`、`libtool` 及 `pkg-config`。詳見[輔助程式建置說明](Support/MobileBatteryHelper/ThirdPartyNotices/NOTICE.md)。

```bash
git clone --branch diy/tech-bold https://github.com/sunhaixin06/status-trio.git status-trio-diy
# Gitee mirror: git clone --branch diy/tech-bold https://gitee.com/sidney_admin/status-trio-diy.git status-trio-diy
cd status-trio-diy
bash scripts/verify-local.sh full
bash scripts/package-diy.sh 138 ./dist/diy
```

指令碼會依目前 Mac 的架構產生套件，不會啟動、安裝或發佈程式。組建編號必須大於 `Support/Info.plist` 的基準編號。若同名 DMG 已存在，請改用另一個編號或輸出目錄。僅修改文件時，請執行 `bash scripts/verify-local.sh docs`。

組建 138 將上游 `main`（`8623e5ea8`）逐檔結合進 `diy/tech-bold`，保留 DIY 狀態列而非整包替換。5304 項 Swift 測試、`verify-local.sh full`、Release 建置、套件契約及 DMG 唯讀掛載均已通過。未實測可見介面或實體配件。`scripts/release-gitee.sh` 可一次完成打包、雙遠端推送與 Gitee 發行版發佈，權杖從環境變數 `GITEE_TOKEN` 讀取。

## 上游與授權

原版 Status Trio 由 [lingyired](https://github.com/lingyired) 建立。官方發行及舊版截圖請參考[上游專案](https://github.com/lingyired/status-trio)。

Copyright 2026 lingyired。使用 [Apache-2.0](LICENSE) 授權，另見 [NOTICE](NOTICE) 與[第三方授權](docs/legal/third-party-licenses.md)。
