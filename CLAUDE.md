# QLTool — CLAUDE.md

## 概要

`qlmanage` の代替CLIツール。macOS の `QLPreviewPanel`（QuickLookUI.framework）を使い、
`.appex` ベースのQL Extensionを正しく呼び出してファイルをプレビューする。

主な用途：yaziのopenerとして使う。

## 要件

- **ファイルを引数で受け取り、Quick Lookプレビューを表示する**
- `.appex` ベースのQL Extensionが動くこと（`.xlsx` など、`qlmanage` で表示されないファイルが対象）
- ウィンドウが最前面に来ること（`NSApp.activate(ignoringOtherApps: true)`）
- プレビューパネルを閉じたらプロセスが終了すること
- 複数ファイルを引数に渡したときはナビゲーション可能にする（オプション、できれば）

## アーキテクチャ

### なぜ `.app` バンドルが必要か

`QLPreviewPanel` はCocoaのrunloopを必要とし、pure CLIバイナリでは動作しない。
そのため：

- 実体：`~/.local/share/QLTool.app/`
- シム：`~/.local/bin/ql`（`open -a` or 直接バイナリ呼び出し）

### 構成

```
QLTool.app/
└── Contents/
    ├── Info.plist
    ├── MacOS/
    │   └── QLTool          # Swift製メインバイナリ
    └── Resources/
```

シムスクリプト（`~/.local/bin/ql`）：
```sh
#!/bin/sh
exec /path/to/QLTool.app/Contents/MacOS/QLTool "$@"
```
※ `.app` バンドルのバイナリを直接実行すればrunloopが起動する。

## 実装方針（Swift）

### エントリポイント

```swift
// main.swift
// NSApplicationMain は使わず手動でrunloopを回す
let app = NSApplication.shared
let delegate = AppDelegate()
app.delegate = delegate
app.run()
```

### AppDelegate

```swift
class AppDelegate: NSObject, NSApplicationDelegate,
                   QLPreviewPanelDataSource, QLPreviewPanelDelegate {

    var urls: [URL] = []

    func applicationDidFinishLaunching(_ notification: Notification) {
        // コマンドライン引数からURLを構築
        urls = CommandLine.arguments.dropFirst()
            .map { URL(fileURLWithPath: ($0 as NSString).expandingTildeInPath) }

        guard !urls.isEmpty else { NSApp.terminate(nil); return }

        NSApp.activate(ignoringOtherApps: true)

        let panel = QLPreviewPanel.shared()!
        panel.dataSource = self
        panel.delegate = self
        panel.makeKeyAndOrderFront(nil)
    }

    // MARK: - QLPreviewPanelDataSource
    func numberOfPreviewItems(in panel: QLPreviewPanel!) -> Int { urls.count }
    func previewPanel(_ panel: QLPreviewPanel!, previewItemAt index: Int) -> QLPreviewItem! {
        urls[index] as NSURL
    }

    // MARK: - パネルを閉じたら終了
    func windowWillClose(_ notification: Notification) {
        NSApp.terminate(nil)
    }
}
```

### Info.plist の最低限の設定

```xml
<key>CFBundleExecutable</key>      <string>QLTool</string>
<key>CFBundleIdentifier</key>      <string>com.local.QLTool</string>
<key>NSPrincipalClass</key>        <string>NSApplication</string>
<key>LSUIElement</key>             <true/>   <!-- Dockに出さない -->
```

`LSUIElement = true` にするとDockアイコンが出ず、バックグラウンドアプリとして動作する。
ただし `NSApp.activate(ignoringOtherApps: true)` を明示的に呼ぶこと。

## ビルド

Xcodeプロジェクトは作らず **Swift Package Manager + カスタムビルドスクリプト** で完結させる。

```
Package.swift          # executableターゲット定義
Sources/QLTool/
  main.swift
  AppDelegate.swift
build.sh               # .app バンドルを組み立てるスクリプト
install.sh             # ~/.local/share/ と ~/.local/bin/ に配置
```

`build.sh` の流れ：
1. `swift build -c release`
2. `.app` ディレクトリ構造を作る
3. バイナリと `Info.plist` を配置

`Package.swift` の注意点：
- platforms: `[.macOS(.v12)]` 以上
- QuickLookUI は `linkerSettings` で `-framework QuickLookUI` を追加

```swift
// Package.swift
.target(
    name: "QLTool",
    path: "Sources/QLTool",
    linkerSettings: [
        .linkedFramework("QuickLookUI"),
        .linkedFramework("Cocoa"),
    ]
)
```

## やらないこと

- コード署名・公証（ローカル使用のみ）
- Xcodeプロジェクト管理
- Homebrew formula化

## yaziへの組み込み方（参考）

`~/.config/yazi/yazi.toml`：

```toml
[opener]
preview = [
  { run = 'ql "$@"', orphan = true, name = "QuickLook" },
]
```
