<#
.SYNOPSIS
    Deletes files in the current user's temp folder that are older than a set number of days.
.DESCRIPTION
    Files in use are skipped. Run with -WhatIf first to see what would be deleted.
.EXAMPLE
    .\Clear-OldTempFiles.ps1 -WhatIf
    .\Clear-OldTempFiles.ps1 -Days 14
#>
[CmdletBinding(SupportsShouldProcess)]
param(
    [int]$Days = 7
)

$cutoff = (Get-Date).AddDays(-$Days)
$files  = Get-ChildItem -Path $env:TEMP -File -Recurse -Force -ErrorAction SilentlyContinue |
    Where-Object { $_.LastWriteTime -lt $cutoff }

$freed = 0
foreach ($file in $files) {
    if ($PSCmdlet.ShouldProcess($file.FullName, 'Delete')) {
        try {
            $size = $file.Length
            Remove-Item -Path $file.FullName -Force -ErrorAction Stop
            $freed += $size
        } catch {
            Write-Verbose "Skipped (in use): $($file.FullName)"
        }
    }
}

"Freed {0:N1} MB from {1}" -f ($freed / 1MB), $env:TEMP
