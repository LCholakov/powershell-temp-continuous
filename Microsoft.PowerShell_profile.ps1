# inspired by inphosys https://www.reddit.com/r/microsoft/comments/1akkkgb/how_can_i_see_my_cpu_temp_without_apps/
# but removed table view, removed Fahrentheit and Kalvin, 
# added argument -t for continuous run
# added color coding for temp change
# save to Documents/WindowsPowerShell/Microsoft.PowerShell_profile.ps1


function temp {
    [CmdletBinding()]
    param(
        [Alias('t')][switch]$Continuous,
        [ValidateRange(0,86400)][int]$Interval = 1,
        [double]$Threshold = 0.10   # change in °C that counts as a change (e.g., 0.10°C)
    )

    $cel = [char]0x2103   # '℃' single glyph; avoids any space between degree and C
    $prev = @()           # previous readings per zone

    do {
        # Read all zones
        $rows = Get-CimInstance -Namespace root/wmi -ClassName MSAcpi_ThermalZoneTemperature
        $curr = @()
        foreach ($r in $rows) {
            $c = ($r.CurrentTemperature / 10) - 273.15
            $curr += [math]::Round($c, 2)
        }

        # Print each zone, color if changed vs previous
        for ($i = 0; $i -lt $curr.Count; $i++) {
            $val   = $curr[$i]
            $label = if ($curr.Count -gt 1) { " [$($i+1)]" } else { "" }
            $text  = 'CPU temp{0} = {1:F2}{2}' -f $label, $val, $cel

            if ($i -lt $prev.Count) {
                $diff = $val - $prev[$i]
                if ([math]::Abs($diff) -ge $Threshold) {
                    if ($diff -gt 0) { Write-Host $text -ForegroundColor Red   } # hotter
                    else             { Write-Host $text -ForegroundColor Green } # cooler
                } else {
                    Write-Host $text
                }
            } else {
                Write-Host $text   # first sample for this zone
            }
        }

        $prev = $curr

        if (-not $Continuous) { break }
        Start-Sleep -Seconds $Interval
    } while ($true)
}

