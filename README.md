# Cyberpunk Desktop Widgets

PowerShell + WPFによるサイバーパンク風デスクトップウィジェット集

![Windows](https://img.shields.io/badge/Windows-10%2F11-blue)
![PowerShell](https://img.shields.io/badge/PowerShell-5.1+-green)
![License](https://img.shields.io/badge/License-MIT-yellow)

## 特徴

- 🎨 **サイバーパンク・ネオンデザイン** - 美しいグロー効果とアニメーション
- 🔒 **インストール不要** - スクリプト実行のみで動作
- 🖥️ **常時表示対応** - デスクトップに常駐表示
- ⚡ **リアルタイム更新** - システム情報を自動更新

## ウィジェット一覧

| ファイル | 説明 | 更新間隔 |
|----------|------|----------|
| CyberpunkWidget.ps1 | システムモニター（CPU/RAM/Disk） | 5秒 |
| DefenderWidget.ps1 | Windows Defender ステータス | 30秒 |
| ClockWidget.ps1 | ネオン時計 | 1秒 |

## スクリーンショット

![Cyberpunk Desktop Widgets](screenshot.png)

## インストール

```powershell
# リポジトリをクローン
git clone https://github.com/0x6d61/desktop_widget.git
cd desktop_widget
```

## 実行方法

### 個別起動

```powershell
# システムモニター
powershell -ExecutionPolicy Bypass -File "CyberpunkWidget.ps1"

# Defenderウィジェット
powershell -ExecutionPolicy Bypass -File "DefenderWidget.ps1"

# 時計ウィジェット
powershell -ExecutionPolicy Bypass -File "ClockWidget.ps1"
```

### 全ウィジェット同時起動

```powershell
# バックグラウンドで全ウィジェットを起動
Start-Process powershell -ArgumentList "-ExecutionPolicy Bypass -File CyberpunkWidget.ps1" -WindowStyle Hidden
Start-Process powershell -ArgumentList "-ExecutionPolicy Bypass -File DefenderWidget.ps1" -WindowStyle Hidden
Start-Process powershell -ArgumentList "-ExecutionPolicy Bypass -File ClockWidget.ps1" -WindowStyle Hidden
```

### Windows起動時に自動起動

```powershell
# スタートアップに登録
.\Install-Startup.ps1

# 登録解除
.\Uninstall-Startup.ps1
```

## 操作方法

| 操作 | 動作 |
|------|------|
| 左ドラッグ | ウィジェットを移動 |
| Escキー | ウィジェットを終了 |

## 機能詳細

### System Monitor (CyberpunkWidget.ps1)
- CPU使用率（リアルタイム）
- RAM使用量（使用中/合計 GB）
- ディスク容量（C:ドライブ）
- ⚠️ CPU使用率80%以上で警告アニメーション

### Defender Widget (DefenderWidget.ps1)
- 保護ステータス
- 最終スキャン日時
- リアルタイム保護状態
- 脅威検知履歴（過去7日間、最大10件）

### Clock Widget (ClockWidget.ps1)
- 時刻表示（HH:mm:ss）
- 日付表示（yyyy/MM/dd 曜日）
- ネオンピンク/シアンカラー

## 要件

- Windows 10/11
- PowerShell 5.1以上
- .NET Framework 4.5以上

## テスト

```powershell
# Pesterテストを実行
Import-Module Pester -MinimumVersion 5.0
Invoke-Pester -Path "CyberpunkWidget.Tests.ps1" -Output Detailed
```

## ファイル構成

```
desktop_widget/
├── CyberpunkWidget.ps1          # メインシステムモニター
├── CyberpunkWidget.Functions.ps1 # 共通関数
├── CyberpunkWidget.Tests.ps1    # Pesterテスト
├── DefenderWidget.ps1           # Defenderウィジェット
├── ClockWidget.ps1              # 時計ウィジェット
├── Install-Startup.ps1          # スタートアップ登録
├── Uninstall-Startup.ps1        # スタートアップ解除
└── README.md
```

## ライセンス

MIT License - 詳細は [LICENSE](LICENSE) を参照

## 作者

0x6d61

## 貢献

プルリクエストやイシューは歓迎します！
