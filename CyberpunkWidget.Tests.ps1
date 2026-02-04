# CyberpunkWidget.Tests.ps1
# Cyberpunk Desktop Widget - Pester Unit Tests

BeforeAll {
    . "$PSScriptRoot\CyberpunkWidget.Functions.ps1"
}

Describe "Get-CpuUsage" {
    It "Returns a value between 0-100" {
        $result = Get-CpuUsage
        $result | Should -BeGreaterOrEqual 0
        $result | Should -BeLessOrEqual 100
    }

    It "Returns a double type" {
        $result = Get-CpuUsage
        $result | Should -BeOfType [double]
    }
}

Describe "Get-RamUsage" {
    It "Returns object with UsedGB, TotalGB, PercentUsed properties" {
        $result = Get-RamUsage
        $result.PSObject.Properties.Name | Should -Contain "UsedGB"
        $result.PSObject.Properties.Name | Should -Contain "TotalGB"
        $result.PSObject.Properties.Name | Should -Contain "PercentUsed"
    }

    It "UsedGB returns positive value" {
        $result = Get-RamUsage
        $result.UsedGB | Should -BeGreaterThan 0
    }

    It "TotalGB returns positive value" {
        $result = Get-RamUsage
        $result.TotalGB | Should -BeGreaterThan 0
    }

    It "PercentUsed returns value between 0-100" {
        $result = Get-RamUsage
        $result.PercentUsed | Should -BeGreaterOrEqual 0
        $result.PercentUsed | Should -BeLessOrEqual 100
    }
}

Describe "Get-DiskSpace" {
    It "Returns object with UsedGB, TotalGB, FreeGB, PercentUsed properties" {
        $result = Get-DiskSpace
        $result.PSObject.Properties.Name | Should -Contain "UsedGB"
        $result.PSObject.Properties.Name | Should -Contain "TotalGB"
        $result.PSObject.Properties.Name | Should -Contain "FreeGB"
        $result.PSObject.Properties.Name | Should -Contain "PercentUsed"
    }

    It "TotalGB returns positive value" {
        $result = Get-DiskSpace
        $result.TotalGB | Should -BeGreaterThan 0
    }

    It "FreeGB returns value >= 0" {
        $result = Get-DiskSpace
        $result.FreeGB | Should -BeGreaterOrEqual 0
    }

    It "PercentUsed returns value between 0-100" {
        $result = Get-DiskSpace
        $result.PercentUsed | Should -BeGreaterOrEqual 0
        $result.PercentUsed | Should -BeLessOrEqual 100
    }
}

Describe "Get-DefenderStatus" {
    It "Returns object with RecentThreats, LastScan properties" {
        $result = Get-DefenderStatus
        $result.PSObject.Properties.Name | Should -Contain "RecentThreats"
        $result.PSObject.Properties.Name | Should -Contain "LastScan"
    }

    It "RecentThreats returns int >= 0" {
        $result = Get-DefenderStatus
        $result.RecentThreats | Should -BeOfType [int]
        $result.RecentThreats | Should -BeGreaterOrEqual 0
    }
}

Describe "Get-AlertColor" {
    It "Returns cyan when CPU < 80%" {
        $result = Get-AlertColor -CpuPercent 50
        $result | Should -Be "#00FFFF"
    }

    It "Returns red when CPU >= 80%" {
        $result = Get-AlertColor -CpuPercent 85
        $result | Should -Be "#FF0040"
    }

    It "Returns red when CPU = 80%" {
        $result = Get-AlertColor -CpuPercent 80
        $result | Should -Be "#FF0040"
    }
}
