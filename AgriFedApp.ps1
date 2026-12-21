Add-Type -AssemblyName PresentationFramework
$ErrorActionPreference = "Stop"

$xamlPath = "D:\Projects\AgriFed\AgriFedWindow.xaml"
$xamlText = [System.IO.File]::ReadAllText($xamlPath, [System.Text.Encoding]::UTF8)
$reader = [System.Xml.XmlReader]::Create((New-Object System.IO.StringReader($xamlText)))
$window = [Windows.Markup.XamlReader]::Load($reader)
if ($null -eq $window) { throw "XamlReader returned null." }

$bgFile = "D:\Projects\AgriFed\assets\tractor-working-green-field.jpg"
if (Test-Path $bgFile) {
    $bytes = [System.IO.File]::ReadAllBytes($bgFile)
    $ms = New-Object System.IO.MemoryStream(,$bytes)
    $bmp = New-Object System.Windows.Media.Imaging.BitmapImage
    $bmp.BeginInit(); $bmp.CacheOption = [System.Windows.Media.Imaging.BitmapCacheOption]::OnLoad; $bmp.StreamSource = $ms; $bmp.EndInit(); $bmp.Freeze()
    $brush = New-Object System.Windows.Media.ImageBrush($bmp)
    $brush.Stretch = [System.Windows.Media.Stretch]::UniformToFill
    $root = $window.FindName("RootGrid")
    if ($root) { $root.Background = $brush } else { $window.Background = $brush }
}

$CropBox = $window.FindName("CropBox"); $SoilPhBox = $window.FindName("SoilPhBox")
$RainfallBox = $window.FindName("RainfallBox"); $NitrogenBox = $window.FindName("NitrogenBox")
$TempBox = $window.FindName("TempBox"); $PhosphorusBox = $window.FindName("PhosphorusBox")
$HumidityBox = $window.FindName("HumidityBox"); $PotassiumBox = $window.FindName("PotassiumBox")
$FertilizerBox = $window.FindName("FertilizerBox"); $AreaBox = $window.FindName("AreaBox")
$PredictBtn = $window.FindName("PredictBtn"); $ResetBtn = $window.FindName("ResetBtn")
$PresetRiceBtn = $window.FindName("PresetRiceBtn"); $PresetWheatBtn = $window.FindName("PresetWheatBtn")
$PresetMaizeBtn = $window.FindName("PresetMaizeBtn")
$YieldValue = $window.FindName("YieldValue"); $DeltaText = $window.FindName("DeltaText")
$SummaryText = $window.FindName("SummaryText"); $BenchmarksGrid = $window.FindName("BenchmarksGrid")
$StatusText = $window.FindName("StatusText"); $LatencyText = $window.FindName("LatencyText")

$metricsPath = "D:\Projects\AgriFed\ml_models\saved_models\metrics_summary.json"
if (Test-Path $metricsPath) {
    $comp = (Get-Content $metricsPath -Raw | ConvertFrom-Json).comparison
    $BenchmarksGrid.ItemsSource = foreach ($prop in $comp.PSObject.Properties) {
        [PSCustomObject]@{ Model = $prop.Name; R2 = "{0:N3}" -f [double]$prop.Value.r2; RMSE = "{0:N2}" -f [double]$prop.Value.rmse }
    }
}

function Set-Preset($idx, $ph, $rain, $n, $t, $p, $h, $k, $fert, $area) {
    $CropBox.SelectedIndex = $idx; $SoilPhBox.Text = $ph; $RainfallBox.Text = $rain; $NitrogenBox.Text = $n
    $TempBox.Text = $t; $PhosphorusBox.Text = $p; $HumidityBox.Text = $h; $PotassiumBox.Text = $k
    $FertilizerBox.Text = $fert; $AreaBox.Text = $area
}
$ResetBtn.Add_Click({ Set-Preset 0 "6.5" "180" "85" "27.5" "42" "72" "40" "120" "2.4" })
$PresetRiceBtn.Add_Click({ Set-Preset 0 "6.5" "180" "85" "27.5" "42" "72" "40" "120" "2.4" })
$PresetWheatBtn.Add_Click({ Set-Preset 1 "6.8" "110" "95" "21.0" "48" "58" "45" "135" "3.2" })
$PresetMaizeBtn.Add_Click({ Set-Preset 2 "6.2" "140" "110" "25.0" "52" "65" "50" "150" "4.0" })

$script:lastPred = $null; $script:proc = $null; $script:timer = $null; $script:sw = $null
$PredictBtn.Add_Click({
    if ($script:proc -and -not $script:proc.HasExited) { return }
    try {
        $crop = $CropBox.SelectedItem.Content.ToString()
        $payload = @{
            soil_ph = [double]$SoilPhBox.Text; nitrogen = [double]$NitrogenBox.Text; phosphorus = [double]$PhosphorusBox.Text
            potassium = [double]$PotassiumBox.Text; rainfall = [double]$RainfallBox.Text; temperature = [double]$TempBox.Text
            humidity = [double]$HumidityBox.Text; fertilizer_usage = [double]$FertilizerBox.Text; cultivated_area = [double]$AreaBox.Text
            crop_type = $crop
        } | ConvertTo-Json -Compress
        [System.IO.File]::WriteAllText("D:\Projects\AgriFed\.agrifed_payload.json", $payload, [System.Text.Encoding]::UTF8)
        $PredictBtn.IsEnabled = $false; $StatusText.Text = "Predicting..."; $script:sw = [System.Diagnostics.Stopwatch]::StartNew()
        $psi = New-Object System.Diagnostics.ProcessStartInfo("wsl.exe", "-e /bin/bash /mnt/d/Projects/AgriFed/scripts/run_predict.sh")
        $psi.UseShellExecute = $false; $psi.RedirectStandardOutput = $true; $psi.RedirectStandardError = $true; $psi.CreateNoWindow = $true
        $script:proc = [System.Diagnostics.Process]::Start($psi)
        $script:timer = New-Object System.Windows.Threading.DispatcherTimer
        $script:timer.Interval = [TimeSpan]::FromMilliseconds(120)
        $script:timer.Add_Tick({
            if (-not $script:proc.HasExited) { return }
            $script:timer.Stop(); $script:sw.Stop(); $LatencyText.Text = "$($script:sw.ElapsedMilliseconds) ms"
            $out = $script:proc.StandardOutput.ReadToEnd(); $script:proc.Dispose(); $script:proc = $null
            $line = ($out -split "`r?`n" | Where-Object { $_.Trim().StartsWith("{") } | Select-Object -Last 1)
            if ($line) {
                $res = $line | ConvertFrom-Json
                if ($res.ok) {
                    $val = [math]::Round([double]$res.pred, 4)
                    $script:lastPred = $val; $YieldValue.Text = "$val t/ha"; $StatusText.Text = "Ready"
                } else { $StatusText.Text = "Error"; [System.Windows.MessageBox]::Show($res.error, "AgriFed Daemon Error") }
            }
            $PredictBtn.IsEnabled = $true
        })
        $script:timer.Start()
    } catch { $StatusText.Text = "Input Error"; $PredictBtn.IsEnabled = $true; [System.Windows.MessageBox]::Show($_.Exception.Message, "Input Error") }
})

$null = $window.ShowDialog()