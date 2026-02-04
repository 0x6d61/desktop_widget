# ClockWidget.ps1
# Cyberpunk Clock Widget
# Displays real-time clock in neon style

# Load WPF assemblies
Add-Type -AssemblyName PresentationFramework, PresentationCore, WindowsBase

# XAML Definition
$xaml = @"
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
        Title="Clock Widget"
        WindowStyle="None"
        AllowsTransparency="True"
        Background="Transparent"
        Topmost="False"
        ShowInTaskbar="False"
        ResizeMode="NoResize"
        Width="300"
        Height="150">
    
    <Window.Resources>
        <!-- Neon Glow Effects -->
        <DropShadowEffect x:Key="TimeGlow" Color="#FF00FF" BlurRadius="15" ShadowDepth="0" Opacity="0.8"/>
        <DropShadowEffect x:Key="DateGlow" Color="#00FFFF" BlurRadius="10" ShadowDepth="0" Opacity="0.6"/>
        
        <!-- Styles -->
        <Style x:Key="TimeText" TargetType="TextBlock">
            <Setter Property="FontFamily" Value="Consolas"/>
            <Setter Property="FontWeight" Value="Bold"/>
            <Setter Property="Foreground" Value="#FF00FF"/>
            <Setter Property="FontSize" Value="56"/>
            <Setter Property="Effect" Value="{StaticResource TimeGlow}"/>
        </Style>
        
        <Style x:Key="DateText" TargetType="TextBlock">
            <Setter Property="FontFamily" Value="Consolas"/>
            <Setter Property="Foreground" Value="#00FFFF"/>
            <Setter Property="FontSize" Value="16"/>
            <Setter Property="Effect" Value="{StaticResource DateGlow}"/>
        </Style>
    </Window.Resources>

    <Border Name="MainBorder" CornerRadius="10" Margin="10"
            Background="#40000000"
            BorderThickness="0">
        
        <Grid>
            <StackPanel VerticalAlignment="Center" HorizontalAlignment="Center">
                <!-- Time Display -->
                <TextBlock Name="TimeDisplay" Text="00:00:00" Style="{StaticResource TimeText}" HorizontalAlignment="Center"/>
                
                <!-- Date Display -->
                <TextBlock Name="DateDisplay" Text="yyyy/MM/dd dddd" Style="{StaticResource DateText}" HorizontalAlignment="Center" Margin="0,5,0,0"/>
            </StackPanel>
        </Grid>
    </Border>
</Window>
"@

# Parse XAML
$reader = [System.Xml.XmlReader]::Create([System.IO.StringReader]::new($xaml))
$window = [System.Windows.Markup.XamlReader]::Load($reader)

# Get UI Elements
$timeDisplay = $window.FindName("TimeDisplay")
$dateDisplay = $window.FindName("DateDisplay")

# Position function
function Set-WindowPosition {
    $screenWidth = [System.Windows.Forms.Screen]::PrimaryScreen.WorkingArea.Width
    
    # Position: Bottom Right (above taskbar usually)
    # Adjust these values as needed relative to other widgets
    $window.Left = $screenWidth - $window.Width - 20
    $window.Top = 150 # Below the System Monitor widget (approx position)
}

# Try to position (requires Forms assembly for Screen class, if not loaded)
try {
    Add-Type -AssemblyName System.Windows.Forms
    Set-WindowPosition
}
catch {
    # Fallback default
    $window.Left = 100
    $window.Top = 100
}

# Enable window dragging
$window.Add_MouseLeftButtonDown({
        $window.DragMove()
    })

# Close on Escape
$window.Add_KeyDown({
        if ($_.Key -eq "Escape") {
            $window.Close()
        }
    })

# 右クリックでは閉じない（常時表示用）

# Update Function
function Update-Clock {
    $now = Get-Date
    $timeDisplay.Text = $now.ToString("HH:mm:ss")
    $dateDisplay.Text = $now.ToString("yyyy/MM/dd dddd")
}

# Timer Setup (1 second)
$timer = [System.Windows.Threading.DispatcherTimer]::new()
$timer.Interval = [TimeSpan]::FromSeconds(1)
$timer.Add_Tick({ Update-Clock })

# Updates
Update-Clock
$timer.Start()

# Run
$window.ShowDialog() | Out-Null
$timer.Stop()
