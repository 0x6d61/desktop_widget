# CyberpunkWidget.ps1
# Cyberpunk-style Desktop Widget
# PowerShell + WPF - No installation required

# Load WPF assemblies
Add-Type -AssemblyName PresentationFramework, PresentationCore, WindowsBase, System.Windows.Forms

# Load helper functions
. "$PSScriptRoot\CyberpunkWidget.Functions.ps1"

# XAML Definition - Cyberpunk Neon Design
$xaml = @"
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
        Title="Cyberpunk Widget"
        WindowStyle="None"
        AllowsTransparency="True"
        Background="Transparent"
        Topmost="False"
        ShowInTaskbar="False"
        ResizeMode="NoResize"
        Width="320"
        Height="290">
    
    <Window.Resources>
        <!-- Neon Glow Effect -->
        <DropShadowEffect x:Key="NeonGlow" Color="#00FFFF" BlurRadius="15" ShadowDepth="0" Opacity="0.8"/>
        <DropShadowEffect x:Key="RedGlow" Color="#FF0040" BlurRadius="20" ShadowDepth="0" Opacity="1"/>
        
        <!-- Progress Bar Style -->
        <Style x:Key="NeonProgressBar" TargetType="ProgressBar">
            <Setter Property="Height" Value="8"/>
            <Setter Property="Background" Value="#40000000"/>
            <Setter Property="Foreground" Value="#00FFFF"/>
            <Setter Property="BorderBrush" Value="Transparent"/>
            <Setter Property="BorderThickness" Value="0"/>
        </Style>
        
        <!-- Label Style -->
        <Style x:Key="NeonLabel" TargetType="TextBlock">
            <Setter Property="Foreground" Value="#00FFFF"/>
            <Setter Property="FontFamily" Value="Consolas"/>
            <Setter Property="FontSize" Value="14"/>
            <Setter Property="Effect">
                <Setter.Value>
                    <DropShadowEffect Color="#00FFFF" BlurRadius="5" ShadowDepth="0" Opacity="0.6"/>
                </Setter.Value>
            </Setter>
        </Style>
        
        <!-- Value Style -->
        <Style x:Key="NeonValue" TargetType="TextBlock">
            <Setter Property="Foreground" Value="#FF00FF"/>
            <Setter Property="FontFamily" Value="Consolas"/>
            <Setter Property="FontSize" Value="18"/>
            <Setter Property="FontWeight" Value="Bold"/>
            <Setter Property="Effect">
                <Setter.Value>
                    <DropShadowEffect Color="#FF00FF" BlurRadius="8" ShadowDepth="0" Opacity="0.7"/>
                </Setter.Value>
            </Setter>
        </Style>
        
        <!-- Pulse Animation for Warning -->
        <Storyboard x:Key="PulseAnimation" RepeatBehavior="Forever">
            <DoubleAnimation Storyboard.TargetProperty="Opacity"
                           From="1" To="0.5" Duration="0:0:0.5"
                           AutoReverse="True"/>
        </Storyboard>
    </Window.Resources>
    
    <Border Name="MainBorder" CornerRadius="0" Margin="10"
            Background="#80000000"
            BorderThickness="0"
            BorderBrush="Transparent">
        
        <Grid Margin="15">
            <Grid.RowDefinitions>
                <RowDefinition Height="Auto"/>
                <RowDefinition Height="*"/>
            </Grid.RowDefinitions>
            
            <!-- Header -->
            <StackPanel Grid.Row="0" Margin="0,0,0,10">
                <TextBlock Text="[ SYSTEM MONITOR ]" 
                          FontFamily="Consolas" FontSize="16" FontWeight="Bold"
                          Foreground="#00FF88" HorizontalAlignment="Center">
                    <TextBlock.Effect>
                        <DropShadowEffect Color="#00FF88" BlurRadius="10" ShadowDepth="0"/>
                    </TextBlock.Effect>
                </TextBlock>
                <Rectangle Height="2" Fill="#00FFFF" Margin="0,8,0,0" Opacity="0.5"/>
            </StackPanel>
            
            <!-- Content -->
            <StackPanel Grid.Row="1" VerticalAlignment="Top">
                
                <!-- CPU Section -->
                <Border Name="CpuSection" CornerRadius="0" Background="Transparent" Padding="5" Margin="0,3">
                    <StackPanel>
                        <Grid>
                            <TextBlock Text="CPU" Style="{StaticResource NeonLabel}"/>
                            <TextBlock Name="CpuValue" Text="0%" Style="{StaticResource NeonValue}" HorizontalAlignment="Right"/>
                        </Grid>
                        <ProgressBar Name="CpuBar" Style="{StaticResource NeonProgressBar}" Value="0" Maximum="100" Margin="0,5,0,0"/>
                    </StackPanel>
                </Border>
                
                <!-- RAM Section -->
                <Border CornerRadius="0" Background="Transparent" Padding="5" Margin="0,3">
                    <StackPanel>
                        <Grid>
                            <TextBlock Text="RAM" Style="{StaticResource NeonLabel}"/>
                            <TextBlock Name="RamValue" Text="0 / 0 GB" Style="{StaticResource NeonValue}" HorizontalAlignment="Right"/>
                        </Grid>
                        <ProgressBar Name="RamBar" Style="{StaticResource NeonProgressBar}" Value="0" Maximum="100" Margin="0,5,0,0"/>
                    </StackPanel>
                </Border>
                
                <!-- Disk Section -->
                <Border CornerRadius="0" Background="Transparent" Padding="5" Margin="0,3">
                    <StackPanel>
                        <Grid>
                            <TextBlock Text="DISK C:" Style="{StaticResource NeonLabel}"/>
                            <TextBlock Name="DiskValue" Text="0 / 0 GB" Style="{StaticResource NeonValue}" HorizontalAlignment="Right"/>
                        </Grid>
                        <ProgressBar Name="DiskBar" Style="{StaticResource NeonProgressBar}" Value="0" Maximum="100" Margin="0,5,0,0"/>
                    </StackPanel>
                </Border>
                
            </StackPanel>
        </Grid>
    </Border>
</Window>
"@

# Parse XAML
$reader = [System.Xml.XmlReader]::Create([System.IO.StringReader]::new($xaml))
$window = [System.Windows.Markup.XamlReader]::Load($reader)

# Get UI Elements
$cpuSection = $window.FindName("CpuSection")
$cpuValue = $window.FindName("CpuValue")
$cpuBar = $window.FindName("CpuBar")
$ramValue = $window.FindName("RamValue")
$ramBar = $window.FindName("RamBar")
$diskValue = $window.FindName("DiskValue")
$diskBar = $window.FindName("DiskBar")

# Get Storyboard for animation
$pulseAnimation = $window.FindResource("PulseAnimation")

# Position window at top-right corner
$screenWidth = [System.Windows.Forms.Screen]::PrimaryScreen.WorkingArea.Width
$window.Left = $screenWidth - $window.Width - 20
$window.Top = 20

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

# Track animation state
$script:isAnimating = $false
$script:lastCpuHigh = $false

# Update function
function Update-Widget {
    # CPU
    $cpu = Get-CpuUsage
    $cpuValue.Text = "{0:N0}%" -f $cpu
    $cpuBar.Value = $cpu
    
    # CPU Alert Animation
    $isHigh = $cpu -ge 80
    
    if ($isHigh) {
        # Change to red when CPU is high
        $cpuValue.Foreground = [System.Windows.Media.Brushes]::Red
        $cpuBar.Foreground = [System.Windows.Media.Brushes]::Red
        $cpuSection.BorderBrush = [System.Windows.Media.Brushes]::Red
        $cpuSection.BorderThickness = [System.Windows.Thickness]::new(2)
        
        # Start pulse animation
        if (-not $script:isAnimating) {
            $pulseAnimation.Begin($cpuSection)
            $script:isAnimating = $true
        }
    }
    else {
        # Return to normal
        $cpuValue.Foreground = [System.Windows.Media.BrushConverter]::new().ConvertFromString("#FF00FF")
        $cpuBar.Foreground = [System.Windows.Media.BrushConverter]::new().ConvertFromString("#00FFFF")
        $cpuSection.BorderBrush = $null
        $cpuSection.BorderThickness = [System.Windows.Thickness]::new(0)
        
        # Stop animation
        if ($script:isAnimating) {
            $pulseAnimation.Stop($cpuSection)
            $cpuSection.Opacity = 1
            $script:isAnimating = $false
        }
    }
    
    # RAM
    $ram = Get-RamUsage
    $ramValue.Text = "{0:N1} / {1:N1} GB" -f $ram.UsedGB, $ram.TotalGB
    $ramBar.Value = $ram.PercentUsed
    
    # Disk
    $disk = Get-DiskSpace
    $diskValue.Text = "{0:N0} / {1:N0} GB" -f $disk.UsedGB, $disk.TotalGB
    $diskBar.Value = $disk.PercentUsed
}

# Timer setup (5 second interval)
$timer = [System.Windows.Threading.DispatcherTimer]::new()
$timer.Interval = [TimeSpan]::FromSeconds(5)
$timer.Add_Tick({ Update-Widget })

# Initial update
Update-Widget

# Start timer
$timer.Start()

# Show window
$window.ShowDialog() | Out-Null

# Cleanup
$timer.Stop()
