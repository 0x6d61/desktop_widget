# DefenderWidget.ps1
# Windows Defender Status Widget - Cyberpunk Style
# Displays last scan info and malware detection history

# Load WPF assemblies
Add-Type -AssemblyName PresentationFramework, PresentationCore, WindowsBase, System.Windows.Forms

# Load helper functions
. "$PSScriptRoot\CyberpunkWidget.Functions.ps1"

# Get detailed Defender history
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
        return , @($history)
    }
    catch {
        return @()
    }
}

# XAML Definition - Defender Widget
$xaml = @"
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
        Title="Defender Widget"
        WindowStyle="None"
        AllowsTransparency="True"
        Background="Transparent"
        Topmost="False"
        ShowInTaskbar="False"
        ResizeMode="NoResize"
        Width="380"
        Height="420">
    
    <Window.Resources>
        <!-- Neon Glow Effect -->
        <DropShadowEffect x:Key="NeonGlow" Color="#00FF88" BlurRadius="15" ShadowDepth="0" Opacity="0.8"/>
        
        <!-- Label Style -->
        <Style x:Key="NeonLabel" TargetType="TextBlock">
            <Setter Property="Foreground" Value="#00FF88"/>
            <Setter Property="FontFamily" Value="Consolas"/>
            <Setter Property="FontSize" Value="12"/>
            <Setter Property="Effect">
                <Setter.Value>
                    <DropShadowEffect Color="#00FF88" BlurRadius="5" ShadowDepth="0" Opacity="0.6"/>
                </Setter.Value>
            </Setter>
        </Style>
        
        <!-- Threat Item Style -->
        <Style x:Key="ThreatItem" TargetType="Border">
            <Setter Property="CornerRadius" Value="5"/>
            <Setter Property="Background" Value="#20FF0040"/>
            <Setter Property="Padding" Value="8"/>
            <Setter Property="Margin" Value="0,3"/>
        </Style>
    </Window.Resources>
    
    <Border Name="MainBorder" CornerRadius="0" Margin="10"
            Background="#80000000"
            BorderThickness="0"
            BorderBrush="Transparent">
        
        <Grid Margin="15">
            <Grid.RowDefinitions>
                <RowDefinition Height="Auto"/>
                <RowDefinition Height="Auto"/>
                <RowDefinition Height="*"/>
            </Grid.RowDefinitions>
            
            <!-- Header -->
            <StackPanel Grid.Row="0" Margin="0,0,0,10">
                <TextBlock Text="[ WINDOWS DEFENDER ]" 
                          FontFamily="Consolas" FontSize="16" FontWeight="Bold"
                          Foreground="#00FF88" HorizontalAlignment="Center">
                    <TextBlock.Effect>
                        <DropShadowEffect Color="#00FF88" BlurRadius="10" ShadowDepth="0"/>
                    </TextBlock.Effect>
                </TextBlock>
                <Rectangle Height="2" Fill="#00FF88" Margin="0,8,0,0" Opacity="0.5"/>
            </StackPanel>
            
            <!-- Status Section -->
            <Border Grid.Row="1" CornerRadius="0" Background="Transparent" Padding="5" Margin="0,3">
                <StackPanel>
                    <Grid>
                        <TextBlock Text="STATUS" Style="{StaticResource NeonLabel}"/>
                        <TextBlock Name="StatusValue" Text="CHECKING..." 
                                  FontFamily="Consolas" FontSize="18" FontWeight="Bold"
                                  Foreground="#00FF88" HorizontalAlignment="Right">
                            <TextBlock.Effect>
                                <DropShadowEffect Color="#00FF88" BlurRadius="8" ShadowDepth="0" Opacity="0.7"/>
                            </TextBlock.Effect>
                        </TextBlock>
                    </Grid>
                    <StackPanel Orientation="Horizontal" Margin="0,8,0,0">
                        <TextBlock Text="Last Scan: " Style="{StaticResource NeonLabel}" FontSize="12" Opacity="0.7"/>
                        <TextBlock Name="LastScanValue" Text="--" 
                                  FontFamily="Consolas" FontSize="12" Foreground="#888899"/>
                    </StackPanel>
                    <StackPanel Orientation="Horizontal" Margin="0,3,0,0">
                        <TextBlock Text="Real-time: " Style="{StaticResource NeonLabel}" FontSize="12" Opacity="0.7"/>
                        <TextBlock Name="RealTimeValue" Text="--" 
                                  FontFamily="Consolas" FontSize="12" Foreground="#888899"/>
                    </StackPanel>
                </StackPanel>
            </Border>
            
            <!-- Threat History Section -->
            <Border Grid.Row="2" CornerRadius="0" Background="Transparent" Padding="5" Margin="0,3">
                <Grid>
                    <Grid.RowDefinitions>
                        <RowDefinition Height="Auto"/>
                        <RowDefinition Height="*"/>
                    </Grid.RowDefinitions>
                    
                    <TextBlock Grid.Row="0" Text="THREAT HISTORY (Last 7 days)" 
                              Style="{StaticResource NeonLabel}" Margin="0,0,0,8"/>
                    
                    <ScrollViewer Grid.Row="1" VerticalScrollBarVisibility="Auto">
                        <StackPanel Name="ThreatList">
                            <TextBlock Name="NoThreatsMessage" Text="No threats detected" 
                                      FontFamily="Consolas" FontSize="11" 
                                      Foreground="#666677" FontStyle="Italic"
                                      HorizontalAlignment="Center" Margin="0,20"/>
                        </StackPanel>
                    </ScrollViewer>
                </Grid>
            </Border>
        </Grid>
    </Border>
</Window>
"@

# Parse XAML
$reader = [System.Xml.XmlReader]::Create([System.IO.StringReader]::new($xaml))
$window = [System.Windows.Markup.XamlReader]::Load($reader)

# Get UI Elements
$statusValue = $window.FindName("StatusValue")
$lastScanValue = $window.FindName("LastScanValue")
$realTimeValue = $window.FindName("RealTimeValue")
$threatList = $window.FindName("ThreatList")
$noThreatsMessage = $window.FindName("NoThreatsMessage")

# Position window
$screenWidth = [System.Windows.Forms.Screen]::PrimaryScreen.WorkingArea.Width
$window.Left = $screenWidth - $window.Width - 20
$window.Top = 320  # Below the main widget

# Enable window dragging
$window.Add_MouseLeftButtonDown({
        $window.DragMove()
    })

# Close on Escape key
$window.Add_KeyDown({
        if ($_.Key -eq "Escape") {
            $window.Close()
        }
    })

# 右クリックでは閉じない（常時表示用）

# Create threat item UI
function New-ThreatItem {
    param(
        [string]$DateTime,
        [string]$ThreatName,
        [string]$Status,
        [int]$Severity
    )
    
    $border = [System.Windows.Controls.Border]::new()
    $border.CornerRadius = [System.Windows.CornerRadius]::new(5)
    $border.Padding = [System.Windows.Thickness]::new(8)
    $border.Margin = [System.Windows.Thickness]::new(0, 3, 0, 3)
    
    # Color based on severity
    $bgColor = switch ($Severity) {
        { $_ -ge 4 } { "#40FF0000"; break }  # High - Red
        { $_ -ge 2 } { "#40FF8800"; break }  # Medium - Orange
        default { "#40FFFF00" }               # Low - Yellow
    }
    $border.Background = [System.Windows.Media.BrushConverter]::new().ConvertFromString($bgColor)
    
    $stack = [System.Windows.Controls.StackPanel]::new()
    
    # Threat name
    $nameText = [System.Windows.Controls.TextBlock]::new()
    $nameText.Text = $ThreatName
    $nameText.FontFamily = [System.Windows.Media.FontFamily]::new("Consolas")
    $nameText.FontSize = 13
    $nameText.FontWeight = [System.Windows.FontWeights]::Bold
    $nameText.Foreground = [System.Windows.Media.BrushConverter]::new().ConvertFromString("#FF6688")
    $nameText.TextTrimming = [System.Windows.TextTrimming]::CharacterEllipsis
    
    # Details line
    $detailText = [System.Windows.Controls.TextBlock]::new()
    $detailText.Text = "$DateTime | $Status"
    $detailText.FontFamily = [System.Windows.Media.FontFamily]::new("Consolas")
    $detailText.FontSize = 11
    $detailText.Foreground = [System.Windows.Media.BrushConverter]::new().ConvertFromString("#888899")
    $detailText.Margin = [System.Windows.Thickness]::new(0, 2, 0, 0)
    
    $stack.Children.Add($nameText) | Out-Null
    $stack.Children.Add($detailText) | Out-Null
    $border.Child = $stack
    
    return $border
}

# Update function
function Update-DefenderWidget {
    # Get Defender status
    try {
        $mpStatus = Get-MpComputerStatus -ErrorAction Stop
        
        # Status
        if ($mpStatus.AntivirusEnabled) {
            $statusValue.Text = "PROTECTED"
            $statusValue.Foreground = [System.Windows.Media.BrushConverter]::new().ConvertFromString("#00FF88")
        }
        else {
            $statusValue.Text = "DISABLED"
            $statusValue.Foreground = [System.Windows.Media.Brushes]::Red
        }
        
        # Last scan
        if ($mpStatus.QuickScanEndTime) {
            $lastScanValue.Text = $mpStatus.QuickScanEndTime.ToString("yyyy/MM/dd HH:mm")
        }
        else {
            $lastScanValue.Text = "Never"
        }
        
        # Real-time protection
        $realTimeValue.Text = if ($mpStatus.RealTimeProtectionEnabled) { "Enabled" } else { "Disabled" }
    }
    catch {
        $statusValue.Text = "ERROR"
        $statusValue.Foreground = [System.Windows.Media.Brushes]::Orange
        $lastScanValue.Text = "Cannot access"
        $realTimeValue.Text = "Cannot access"
    }
    
    # Get threat history
    $history = Get-DefenderHistory
    
    # Clear existing items (except NoThreatsMessage)
    $itemsToRemove = @()
    foreach ($child in $threatList.Children) {
        if ($child -ne $noThreatsMessage) {
            $itemsToRemove += $child
        }
    }
    foreach ($item in $itemsToRemove) {
        $threatList.Children.Remove($item) | Out-Null
    }
    
    if ($history -and $history.Count -gt 0) {
        $noThreatsMessage.Visibility = [System.Windows.Visibility]::Collapsed
        
        foreach ($threat in $history) {
            $item = New-ThreatItem -DateTime $threat.DateTime -ThreatName $threat.ThreatName -Status $threat.Status -Severity $threat.Severity
            $threatList.Children.Add($item) | Out-Null
        }
    }
    else {
        $noThreatsMessage.Visibility = [System.Windows.Visibility]::Visible
    }
}

# Timer setup (30 second interval - Defender info doesn't change frequently)
$timer = [System.Windows.Threading.DispatcherTimer]::new()
$timer.Interval = [TimeSpan]::FromSeconds(30)
$timer.Add_Tick({ Update-DefenderWidget })

# Initial update
Update-DefenderWidget

# Start timer
$timer.Start()

# Show window
$window.ShowDialog() | Out-Null

# Cleanup
$timer.Stop()
