#Requires -Version 7.0
<#
.SYNOPSIS
    lab 10: live system data + messy staff csv -> clean csv and html report by department.
.EXAMPLE
    pwsh ./scripts/Get-FleetReport.ps1
#>
[CmdletBinding()]
param(
    [string]$StaffCsv = (Join-Path (Split-Path $PSScriptRoot -Parent) 'staff.csv'),
    [string]$OutDir   = (Join-Path (Split-Path $PSScriptRoot -Parent) 'output')
)

$ErrorActionPreference = 'Stop'

if (-not (Test-Path -LiteralPath $StaffCsv)) {
    throw "staff csv not found: $StaffCsv (put staff.csv from canvas in the lab folder or pass -StaffCsv)"
}
New-Item -ItemType Directory -Force -Path $OutDir | Out-Null

# 47. live data
function Get-LiveData {
    if ($IsWindows) {
        $os     = Get-CimInstance -ClassName Win32_OperatingSystem
        $cs     = Get-CimInstance -ClassName Win32_ComputerSystem
        $osName = "$($os.Caption) $($os.Version)"
        $memGB  = [math]::Round($cs.TotalPhysicalMemory / 1GB, 1)
        $uptime = (Get-Date) - $os.LastBootUpTime
        $drive  = Get-PSDrive -Name ($env:SystemDrive.TrimEnd(':'))
        $freeGB = [math]::Round($drive.Free / 1GB, 1)
    }
    else {
        $osName = [System.Runtime.InteropServices.RuntimeInformation]::OSDescription
        $memGB  = [math]::Round([GC]::GetGCMemoryInfo().TotalAvailableMemoryBytes / 1GB, 1)
        $uptime = [TimeSpan]::FromMilliseconds([Environment]::TickCount64)
        $freeGB = [math]::Round(([System.IO.DriveInfo]::new('/')).AvailableFreeSpace / 1GB, 1)
    }
    [pscustomobject]@{
        Hostname     = [Environment]::MachineName
        OSVersion    = $osName
        MemoryGB     = $memGB
        FreeDiskGB   = $freeGB
        UptimeHours  = [math]::Round($uptime.TotalHours, 1)
        LoggedOnUser = [Environment]::UserName
    }
}
$live = Get-LiveData

# 48-49. import and clean. rules come from what the input really looked like
$deptMap = @{
    'it' = 'IT'; 'information technology' = 'IT'
    'finance' = 'Finance'; 'fin' = 'Finance'
    'hr' = 'HR'; 'human resources' = 'HR'
    'sales' = 'Sales'
    'logistics' = 'Logistics'
}
$dateFormats = [string[]]@('yyyy-MM-dd', 'dd.MM.yyyy')
$invariant   = [System.Globalization.CultureInfo]::InvariantCulture

$raw  = @(Import-Csv -Path $StaffCsv -Encoding utf8)
$seen = [System.Collections.Generic.HashSet[string]]::new()
$duplicatesRemoved = 0

$rows = foreach ($r in $raw) {
    $id = "$($r.EmployeeId)".Trim()
    if ($id -ne '' -and -not $seen.Add($id)) {
        $duplicatesRemoved++
        continue
    }

    $problems = [System.Collections.Generic.List[string]]::new()

    if ($id -eq '') { $problems.Add('missing EmployeeId') }

    $name = ("$($r.FullName)" -replace '\s+', ' ').Trim()
    if ($name -eq '') { $problems.Add('missing FullName') }

    $deptKey = ("$($r.Department)".Trim().ToLower() -replace '\.', '')
    $dept = ''
    if ($deptKey -eq '') { $problems.Add('missing Department') }
    elseif ($deptMap.ContainsKey($deptKey)) { $dept = $deptMap[$deptKey] }
    else { $problems.Add("unknown Department: $($r.Department)") }

    $email = "$($r.Email)".Trim().ToLower()

    $hostName = "$($r.Hostname)".Trim()
    if ($hostName -eq '') { $problems.Add('missing Hostname') }
    elseif ($hostName -eq 'CHANGE-ME') { $problems.Add('placeholder Hostname: CHANGE-ME'); $hostName = '' }

    $hire = "$($r.HireDate)".Trim()
    $hireIso = ''
    if ($hire -eq '') { $problems.Add('missing HireDate') }
    elseif ($hire -match '^\d{2}/\d{2}/\d{4}$') { $problems.Add("ambiguous date (dd/MM or MM/dd): $hire") }
    else {
        $d = [datetime]::MinValue
        if ([datetime]::TryParseExact($hire, $dateFormats, $invariant, [System.Globalization.DateTimeStyles]::None, [ref]$d)) {
            $hireIso = $d.ToString('yyyy-MM-dd')
        }
        else { $problems.Add("invalid date: $hire") }
    }

    # 50. join with live data by hostname: only the row for this machine gets live columns
    $isThis = ($hostName -ne '' -and $hostName -ieq $live.Hostname)

    [pscustomobject]@{
        EmployeeId   = $id
        FullName     = $name
        Department   = $dept
        Email        = $email
        Hostname     = $hostName
        HireDate     = $hireIso
        Status       = $(if ($problems.Count) { 'FLAGGED' } else { 'OK' })
        Problems     = ($problems -join '; ')
        IsThisMachine = $isThis
        OSVersion    = $(if ($isThis) { $live.OSVersion } else { '' })
        MemoryGB     = $(if ($isThis) { $live.MemoryGB } else { '' })
        FreeDiskGB   = $(if ($isThis) { $live.FreeDiskGB } else { '' })
        UptimeHours  = $(if ($isThis) { $live.UptimeHours } else { '' })
        LoggedOnUser = $(if ($isThis) { $live.LoggedOnUser } else { '' })
    }
}

# sort and filter
$sorted  = @($rows | Sort-Object Department, FullName)
$ok      = @($sorted | Where-Object Status -eq 'OK')
$flagged = @($sorted | Where-Object Status -eq 'FLAGGED')

# 51. export 1: clean csv (all kept rows, with status, nothing dropped silently)
$csvPath = Join-Path $OutDir 'fleet-clean.csv'
$sorted | Export-Csv -Path $csvPath -Encoding utf8

# export 2: html report grouped by department
$enc = { param($s) [System.Net.WebUtility]::HtmlEncode([string]$s) }
$sb = [System.Text.StringBuilder]::new()
[void]$sb.AppendLine('<h1>Fleet report</h1>')
[void]$sb.AppendLine("<p>generated $(Get-Date -Format 'yyyy-MM-dd HH:mm'), rows ok: $($ok.Count), flagged: $($flagged.Count), duplicates removed: $duplicatesRemoved</p>")
[void]$sb.AppendLine('<h2>This machine (live data)</h2>')
[void]$sb.AppendLine(($live | ConvertTo-Html -Fragment -As List) -join "`n")
foreach ($g in ($ok | Group-Object Department | Sort-Object Name)) {
    [void]$sb.AppendLine("<h2>$(& $enc $g.Name) ($($g.Count))</h2>")
    $table = $g.Group | Select-Object EmployeeId, FullName, Email, Hostname, HireDate, IsThisMachine | ConvertTo-Html -Fragment
    [void]$sb.AppendLine($table -join "`n")
}
if ($flagged.Count) {
    [void]$sb.AppendLine("<h2>Needs attention ($($flagged.Count))</h2>")
    $table = $flagged | Select-Object EmployeeId, FullName, Department, Hostname, HireDate, Problems | ConvertTo-Html -Fragment
    [void]$sb.AppendLine($table -join "`n")
}
$css = 'body{font-family:sans-serif;margin:2em}table{border-collapse:collapse;margin-bottom:1em}td,th{border:1px solid #999;padding:4px 8px;text-align:left}'
$htmlPath = Join-Path $OutDir 'fleet-report.html'
ConvertTo-Html -Title 'Fleet report' -Head "<meta charset=`"utf-8`"><style>$css</style>" -Body $sb.ToString() |
    Set-Content -Path $htmlPath -Encoding utf8

# summary for the console (counted, not silent)
Write-Host "rows read:          $($raw.Count)"
Write-Host "duplicates removed: $duplicatesRemoved"
Write-Host "rows kept:          $($sorted.Count)"
Write-Host "rows ok:            $($ok.Count)"
Write-Host "rows flagged:       $($flagged.Count)"
$flagged | ForEach-Object { $_.Problems -split '; ' } |
    ForEach-Object { $_ -replace ':.*$', '' } | Group-Object | Sort-Object Name |
    ForEach-Object { Write-Host ("  {0}: {1}" -f $_.Name, $_.Count) }
Write-Host "written: $csvPath"
Write-Host "written: $htmlPath"
