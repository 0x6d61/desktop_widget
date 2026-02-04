# Install-Startup.ps1
# Install widgets to Windows startup
# DefenderWidget uses Task Scheduler for admin privileges

$scriptPath = $PSScriptRoot
$startupFolder = [System.Environment]::GetFolderPath('Startup')

# Create shortcut for CyberpunkWidget (normal user)
$shell = New-Object -ComObject WScript.Shell
$shortcut1 = $shell.CreateShortcut("$startupFolder\CyberpunkWidget.lnk")
$shortcut1.TargetPath = "powershell.exe"
$shortcut1.Arguments = "-ExecutionPolicy Bypass -WindowStyle Hidden -File `"$scriptPath\CyberpunkWidget.ps1`""
$shortcut1.WorkingDirectory = $scriptPath
$shortcut1.WindowStyle = 7  # Minimized
$shortcut1.Save()

Write-Host "CyberpunkWidget: Startup shortcut created" -ForegroundColor Green

# Create shortcut for ClockWidget (normal user)
$shortcutClock = $shell.CreateShortcut("$startupFolder\ClockWidget.lnk")
$shortcutClock.TargetPath = "powershell.exe"
$shortcutClock.Arguments = "-ExecutionPolicy Bypass -WindowStyle Hidden -File `"$scriptPath\ClockWidget.ps1`""
$shortcutClock.WorkingDirectory = $scriptPath
$shortcutClock.WindowStyle = 7  # Minimized
$shortcutClock.Save()

Write-Host "ClockWidget: Startup shortcut created" -ForegroundColor Green

# Create scheduled task for DefenderWidget (admin privileges)
$taskName = "DefenderWidget"
$action = New-ScheduledTaskAction -Execute "powershell.exe" `
    -Argument "-ExecutionPolicy Bypass -WindowStyle Hidden -File `"$scriptPath\DefenderWidget.ps1`"" `
    -WorkingDirectory $scriptPath

$trigger = New-ScheduledTaskTrigger -AtLogOn -User $env:USERNAME
$principal = New-ScheduledTaskPrincipal -UserId $env:USERNAME -RunLevel Highest
$settings = New-ScheduledTaskSettingsSet -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries -StartWhenAvailable

# Remove existing task if exists
Unregister-ScheduledTask -TaskName $taskName -Confirm:$false -ErrorAction SilentlyContinue

# Register new task
Register-ScheduledTask -TaskName $taskName -Action $action -Trigger $trigger -Principal $principal -Settings $settings | Out-Null

Write-Host "DefenderWidget: Scheduled task created (Admin)" -ForegroundColor Green
Write-Host ""
Write-Host "Installation complete!" -ForegroundColor Cyan
Write-Host "Location:" -ForegroundColor Yellow
Write-Host "  - CyberpunkWidget: $startupFolder\CyberpunkWidget.lnk"
Write-Host "  - ClockWidget: $startupFolder\ClockWidget.lnk"
Write-Host "  - DefenderWidget: Task Scheduler (runs as admin)"
Write-Host ""
Write-Host "Both widgets will start automatically on login." -ForegroundColor Green
