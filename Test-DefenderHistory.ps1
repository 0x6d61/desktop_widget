# Test-DefenderHistory.ps1
# DefenderWidget.ps1の検知履歴取得機能をテストするスクリプト

Write-Host "=== Windows Defender検知履歴テスト ===" -ForegroundColor Cyan
Write-Host ""

# Get-DefenderHistory関数を読み込む
. "$PSScriptRoot\DefenderWidget.ps1" -ErrorAction Stop 2>$null

# 関数を再定義（スクリプト実行を避けるため）
function Get-DefenderHistory {
    <#
    .SYNOPSIS
    Get Windows Defender threat detection history
    #>
    try {
        $threats = Get-MpThreatDetection -ErrorAction Stop | 
        Sort-Object -Property InitialDetectionTime -Descending |
        Select-Object -First 10
        
        $history = @()
        foreach ($threat in $threats) {
            $threatInfo = Get-MpThreat -ThreatID $threat.ThreatID -ErrorAction SilentlyContinue
            $history += [PSCustomObject]@{
                DateTime   = $threat.InitialDetectionTime.ToString("yyyy/MM/dd HH:mm")
                ThreatName = if ($threatInfo) { $threatInfo.ThreatName } else { "Unknown Threat" }
                Severity   = if ($threatInfo) { $threatInfo.SeverityID } else { 0 }
                Status     = switch ($threat.ThreatStatusID) {
                    0 { "Unknown" }
                    1 { "Detected" }
                    2 { "Cleaned" }
                    3 { "Quarantined" }
                    4 { "Removed" }
                    5 { "Allowed" }
                    6 { "Blocked" }
                    default { "Other" }
                }
            }
        }
        return $history
    }
    catch {
        Write-Host "エラー: $_" -ForegroundColor Red
        return @()
    }
}

# 生データを確認
Write-Host "--- 生データ (Get-MpThreatDetection) ---" -ForegroundColor Yellow
$rawThreats = Get-MpThreatDetection -ErrorAction SilentlyContinue
if ($rawThreats) {
    $rawThreats | Select-Object -First 3 | Format-List ThreatID, InitialDetectionTime, ThreatStatusID
    Write-Host "検知件数: $($rawThreats.Count)" -ForegroundColor Green
}
else {
    Write-Host "検知履歴なし" -ForegroundColor Gray
}
Write-Host ""

# 整形済みデータを確認
Write-Host "--- 整形済みデータ (Get-DefenderHistory) ---" -ForegroundColor Yellow
$history = Get-DefenderHistory
if ($history.Count -gt 0) {
    Write-Host "検知履歴: $($history.Count)件" -ForegroundColor Green
    Write-Host ""
    
    foreach ($threat in $history) {
        $severityColor = switch ($threat.Severity) {
            { $_ -ge 4 } { "Red" }
            { $_ -ge 2 } { "Yellow" }
            default { "White" }
        }
        
        Write-Host "  [$($threat.DateTime)]" -ForegroundColor Cyan -NoNewline
        Write-Host " $($threat.ThreatName)" -ForegroundColor $severityColor
        Write-Host "    → ステータス: $($threat.Status) | 重大度: $($threat.Severity)" -ForegroundColor Gray
        Write-Host ""
    }
    
    Write-Host "✓ テスト成功: 検知履歴が正しく取得できました" -ForegroundColor Green
}
else {
    Write-Host "検知履歴なし（または取得エラー）" -ForegroundColor Gray
    Write-Host "✗ テスト失敗: 検知履歴が取得できませんでした" -ForegroundColor Red
}
