# Simple-DefenderHistoryTest.ps1
# シンプルな検証スクリプト

function Get-DefenderHistory {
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
        Write-Host "Error: $_"
        return @()
    }
}

$history = Get-DefenderHistory
Write-Host "Detection Count: $($history.Count)"
$history | Format-Table -AutoSize
