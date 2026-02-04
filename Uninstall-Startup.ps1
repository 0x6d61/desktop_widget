# Uninstall-Startup.ps1
# Remove widgets from Windows startup

$startupFolder = [System.Environment]::GetFolderPath('Startup')

# Remove CyberpunkWidget shortcut
if (Test-Path "$startupFolder\CyberpunkWidget.lnk") {
    Remove-Item "$startupFolder\CyberpunkWidget.lnk" -Force
    Write-Host "Removed: CyberpunkWidget.lnk" -ForegroundColor Yellow
}

# Remove ClockWidget shortcut
if (Test-Path "$startupFolder\ClockWidget.lnk") {
    Remove-Item "$startupFolder\ClockWidget.lnk" -Force
    Write-Host "Removed: ClockWidget.lnk" -ForegroundColor Yellow
}

# Remove DefenderWidget scheduled task
$taskName = "DefenderWidget"
$task = Get-ScheduledTask -TaskName $taskName -ErrorAction SilentlyContinue
if ($task) {
    Unregister-ScheduledTask -TaskName $taskName -Confirm:$false
    Write-Host "Removed: DefenderWidget scheduled task" -ForegroundColor Yellow
}

Write-Host ""
Write-Host "Widgets will no longer start automatically." -ForegroundColor Green
