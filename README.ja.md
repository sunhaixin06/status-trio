# Status Trio DIY

[English](README.md) · [简体中文](README.zh-Hans.md) · [繁體中文](README.zh-Hant.md) · **日本語** · [한국어](README.ko.md) · [Español](README.es.md) · [Français](README.fr.md) · [Deutsch](README.de.md) · [Português (Brasil)](README.pt-BR.md) · [Русский](README.ru.md)

Status Trio DIY は、Status Trio をベースにした macOS ネイティブのシステム状態モニターです。`diy/tech-bold` ブランチでは円形の表示をコンパクトなステータス表示に置き換えています。バッテリー、接続、音量、ハードウェアの測定値をメニューバーや Dock に表示できます。

![DIY の 3 レイアウトを、ライト、ダーク、低バッテリーかつオフライン、ミュートの状態で比較](screenshots/status-trio-diy-layouts.png)

## レイアウトと測定値

**設定 → アプリアイコン → 全体の外観**で、3 種類のレイアウトをライトとダークの両方で比較できます。通常、充電中、ミュート、低バッテリーかつオフラインの状態はプレビュー用で、Mac の実際の状態は変わりません。

| レイアウト | 表示内容 |
| --- | --- |
| **コンパクト横並び** | バッテリー、接続、右側インジケーターを枠なしで横に並べます。 |
| **3分割** | 1 つのカプセルを細い区切り線で分け、3 つの情報を表示します。 |
| **接続デュアルカプセル** | バッテリーが独立し、接続と右側インジケーターがもう一方にまとまります。取得できる場合は Wi-Fi の周波数帯または LAN を表示します。 |

- **上部アーク：** Mac または AirPods のバッテリー、ハードウェアの測定値を選択できます。AirPods の読み取りには対応機器と権限が必要で、取得できない場合の代替表示も設定できます。
- **中央アイコン：** ネットワーク、Bluetooth 機器、現在の入力ソース、バッテリー残量、消費電力（W）、充電状態から選べます。
- **下部インジケーター：** 音量、Wi-Fi、バッテリー、カスタム測定値、非表示から選べます。目盛りは 4 つのドット、横バー、縦バーに対応します。カスタム測定値は追加アイコンなしで値と単位、目盛りを表示します。**数値の文字サイズ**は 85～120% に調整できます。
- **外観：** アイコンの大きさと目盛りの太さを調整できます。充電時の稲妻アニメーションはメニューバーと Dock で個別に設定できます。

アイコンをクリックすると、バッテリーの詳細と電力の流れ、ネットワーク、Bluetooth、オーディオ、輝度、ハードウェア監視を確認できます。この版では、取得可能な場合のメモリプレッシャーの割合、直近 60 秒のアプリ別消費エネルギー（対応環境では GPU の寄与を含む）、位置情報の権限なしでのローカル IP 表示に対応しました。Wi-Fi のネットワーク名の取得には引き続き位置情報へのアクセスが必要な場合があります。

## メインアイコンの位置

設定 → アプリアイコン → メインアイコン → 外観 → **メインアイコンの位置** で、メニューバーでメインアイコンを表示する位置に何を出すかを決めます。メインアイコン（既定）、何も表示しない、いずれかのリングを代わりに表示、の三択です。

- **非表示**：位置ごと取り除き、クリックやフォーカスできる空白を残しません。他のリングの位置・順序・スイッチは変わりません。
- **リングに置き換え**：そのリングの描画をこの位置に表示します。リング自身の項目は残るため、無効化済みのリングも代役に使えます。
- リングが削除されたりテキストに戻るとメインアイコンへ戻ります。「非表示」を選んだ場合は戻りません。

## ローカル DIY 版のインストール

検証済みのローカルパッケージは **Apple Silicon 向け 1.13.1（ビルド 138）**です。`Status-Trio-DIY-1.13.1-138-arm64.dmg` を開き、**Status Trio DIY.app** を **アプリケーション**にドラッグしてください。バンドル ID はオリジナルと異なる `local.statustrio.diy.status-strip` です。

- ローカル用のアドホック署名であり、Apple の公証は受けていません。特権ヘルパーを必要とする電源制御はこの署名では使えません。
- アップストリームの自動更新と本番用テレメトリーは無効です。公式の Homebrew Cask とリリースは DIY 版ではなく Status Trio をインストールします。
- バイナリのデプロイメントターゲットは macOS 13 です。Ventura 上での実行は未検証です。
- ダウンロード：[Gitee リリース](https://gitee.com/sidney_admin/status-trio-diy/releases) · [GitHub Releases](https://github.com/sunhaixin06/status-trio/releases)

## ビルドと検証

Swift 6 と macOS 26 以降の SDK が必要です。スマートフォンのバッテリー取得用ヘルパーをソースからビルドするには、`autoconf`、`automake`、`libtool`、`pkg-config` を用意してください。[ヘルパーのビルド手順](Support/MobileBatteryHelper/ThirdPartyNotices/NOTICE.md)も参照できます。

```bash
git clone --branch diy/tech-bold https://github.com/sunhaixin06/status-trio.git status-trio-diy
# Gitee mirror: git clone --branch diy/tech-bold https://gitee.com/sidney_admin/status-trio-diy.git status-trio-diy
cd status-trio-diy
bash scripts/verify-local.sh full
bash scripts/package-diy.sh 138 ./dist/diy
```

パッケージはビルドに使う Mac のアーキテクチャ向けに生成されます。アプリの起動、インストール、公開は行いません。ビルド番号は `Support/Info.plist` の基準値より大きくしてください。同名の DMG がある場合は番号か出力先を変えます。ドキュメントだけの変更は `bash scripts/verify-local.sh docs` で検証できます。

ビルド 138 はアップストリームの `main`（`8623e5ea8`）を `diy/tech-bold` にファイル単位で統合し、ブランチを置き換えずに DIY ステータスストリップを維持しています。5304 件の Swift テスト、`verify-local.sh full`、Release ビルド、バンドル契約、DMG の読み取り専用マウントに合格しました。実画面および実機アクセサリーでのテストは未実施です。`scripts/release-gitee.sh` はパッケージ作成・両ミラーへのプッシュ・Gitee リリース公開を一度に行い、トークンは環境変数 `GITEE_TOKEN` から読みます。

## オリジナルプロジェクトとライセンス

Status Trio は [lingyired](https://github.com/lingyired) が作成したプロジェクトです。公式リリースや旧スクリーンショットは[オリジナル版](https://github.com/lingyired/status-trio)のものです。

Copyright 2026 lingyired. [Apache-2.0](LICENSE) ライセンスです。[NOTICE](NOTICE) と[サードパーティーライセンス](docs/legal/third-party-licenses.md)も参照してください。
