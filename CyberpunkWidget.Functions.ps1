# CyberpunkWidget.Functions.ps1
# Cyberpunk Desktop Widget - Function Definitions

function Get-CpuUsage {
    <#
    .SYNOPSIS
    Get CPU usage percentage
    .OUTPUTS
    [double] CPU usage 0-100
    #>
    try {
        $cpu = Get-CimInstance -ClassName Win32_Processor -ErrorAction Stop
        return [double]($cpu.LoadPercentage)
    }
    catch {
        try {
            $counter = Get-Counter '\Processor(_Total)\% Processor Time' -ErrorAction Stop
            return [double]($counter.CounterSamples[0].CookedValue)
        }
        catch {
            return [double]0
        }
    }
}

function Get-RamUsage {
    <#
    .SYNOPSIS
    Get RAM usage information
    .OUTPUTS
    [PSCustomObject] Object with UsedGB, TotalGB, PercentUsed
    #>
    try {
        $os = Get-CimInstance -ClassName Win32_OperatingSystem -ErrorAction Stop
        $totalGB = [math]::Round($os.TotalVisibleMemorySize / 1MB, 2)
        $freeGB = [math]::Round($os.FreePhysicalMemory / 1MB, 2)
        $usedGB = [math]::Round($totalGB - $freeGB, 2)
        $percentUsed = [math]::Round(($usedGB / $totalGB) * 100, 1)
        
        return [PSCustomObject]@{
            UsedGB      = $usedGB
            TotalGB     = $totalGB
            PercentUsed = $percentUsed
        }
    }
    catch {
        return [PSCustomObject]@{
            UsedGB      = 0
            TotalGB     = 1
            PercentUsed = 0
        }
    }
}

function Get-DiskSpace {
    <#
    .SYNOPSIS
    Get disk space for C: drive
    .OUTPUTS
    [PSCustomObject] Object with UsedGB, TotalGB, FreeGB, PercentUsed
    #>
    param(
        [string]$DriveLetter = "C"
    )
    
    try {
        $disk = Get-CimInstance -ClassName Win32_LogicalDisk -Filter "DeviceID='${DriveLetter}:'" -ErrorAction Stop
        $totalGB = [math]::Round($disk.Size / 1GB, 2)
        $freeGB = [math]::Round($disk.FreeSpace / 1GB, 2)
        $usedGB = [math]::Round($totalGB - $freeGB, 2)
        $percentUsed = [math]::Round(($usedGB / $totalGB) * 100, 1)
        
        return [PSCustomObject]@{
            UsedGB      = $usedGB
            TotalGB     = $totalGB
            FreeGB      = $freeGB
            PercentUsed = $percentUsed
        }
    }
    catch {
        return [PSCustomObject]@{
            UsedGB      = 0
            TotalGB     = 1
            FreeGB      = 1
            PercentUsed = 0
        }
    }
}

function Get-DefenderStatus {
    <#
    .SYNOPSIS
    Get Windows Defender status
    .OUTPUTS
    [PSCustomObject] Object with RecentThreats, LastScan
    #>
    try {
        $threats = Get-MpThreatDetection -ErrorAction SilentlyContinue
        $recentThreats = if ($threats) { 
            @($threats | Where-Object { $_.InitialDetectionTime -gt (Get-Date).AddDays(-7) }).Count 
        }
        else { 
            0 
        }
        
        $mpStatus = Get-MpComputerStatus -ErrorAction SilentlyContinue
        $lastScan = if ($mpStatus.QuickScanEndTime) {
            $mpStatus.QuickScanEndTime.ToString("yyyy/MM/dd HH:mm")
        }
        else {
            "N/A"
        }
        
        return [PSCustomObject]@{
            RecentThreats = [int]$recentThreats
            LastScan      = $lastScan
        }
    }
    catch {
        return [PSCustomObject]@{
            RecentThreats = [int]0
            LastScan      = "Error"
        }
    }
}

function Get-AlertColor {
    <#
    .SYNOPSIS
    Get alert color based on CPU usage
    .PARAMETER CpuPercent
    CPU usage percentage (0-100)
    .OUTPUTS
    [string] HEX color value
    #>
    param(
        [Parameter(Mandatory)]
        [double]$CpuPercent
    )
    
    if ($CpuPercent -ge 80) {
        return "#FF0040"  # Neon Red (warning)
    }
    else {
        return "#00FFFF"  # Neon Cyan (normal)
    }
}
