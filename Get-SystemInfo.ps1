<#
.SYNOPSIS
    Collects the basic details of a Windows PC for a support ticket.
.EXAMPLE
    .\Get-SystemInfo.ps1
    .\Get-SystemInfo.ps1 -OutFile "$env:USERPROFILE\Desktop\system-info.txt"
#>
param(
    [string]$OutFile
)

$os   = Get-CimInstance Win32_OperatingSystem
$cpu  = Get-CimInstance Win32_Processor | Select-Object -First 1
$cs   = Get-CimInstance Win32_ComputerSystem
$bios = Get-CimInstance Win32_BIOS

$disks = Get-CimInstance Win32_LogicalDisk -Filter "DriveType=3" | ForEach-Object {
    "{0} {1:N1} GB free of {2:N1} GB" -f $_.DeviceID, ($_.FreeSpace / 1GB), ($_.Size / 1GB)
}

$ips = Get-NetIPAddress -AddressFamily IPv4 -ErrorAction SilentlyContinue |
    Where-Object { $_.IPAddress -notlike '127.*' -and $_.IPAddress -notlike '169.254.*' } |
    ForEach-Object { "$($_.InterfaceAlias): $($_.IPAddress)" }

$uptime = (Get-Date) - $os.LastBootUpTime

$info = [ordered]@{
    'Computer name' = $env:COMPUTERNAME
    'User'          = "$env:USERDOMAIN\$env:USERNAME"
    'Manufacturer'  = $cs.Manufacturer
    'Model'         = $cs.Model
    'Serial number' = $bios.SerialNumber
    'OS'            = "$($os.Caption) (build $($os.BuildNumber))"
    'CPU'           = $cpu.Name.Trim()
    'RAM'           = "{0:N1} GB" -f ($cs.TotalPhysicalMemory / 1GB)
    'Disks'         = $disks -join '; '
    'IP addresses'  = $ips -join '; '
    'Uptime'        = "{0} days {1} hours" -f $uptime.Days, $uptime.Hours
}

$report = $info.GetEnumerator() | ForEach-Object { "{0,-14} {1}" -f ($_.Key + ':'), $_.Value }
$report

if ($OutFile) {
    $report | Set-Content -Path $OutFile -Encoding UTF8
    Write-Host "Saved to $OutFile"
}
