<#
.SYNOPSIS
    Installs a standard set of apps on a new Windows PC with winget.
.DESCRIPTION
    Edit the $Apps list to match your team's standard setup.
    Run with -WhatIf first to see what would be installed.
.EXAMPLE
    .\Install-StandardApps.ps1 -WhatIf
    .\Install-StandardApps.ps1
#>
[CmdletBinding(SupportsShouldProcess)]
param(
    [string[]]$Apps = @(
        'Google.Chrome',
        'Mozilla.Firefox',
        'Microsoft.VisualStudioCode',
        'Zoom.Zoom',
        'SlackTechnologies.Slack',
        '7zip.7zip'
    )
)

if (-not (Get-Command winget -ErrorAction SilentlyContinue)) {
    Write-Error 'winget was not found. Install "App Installer" from the Microsoft Store first.'
    exit 1
}

$results = foreach ($app in $Apps) {
    if ($PSCmdlet.ShouldProcess($app, 'Install')) {
        Write-Host "Installing $app..."
        winget install --id $app --exact --silent --accept-package-agreements --accept-source-agreements | Out-Null
        [pscustomobject]@{ App = $app; ExitCode = $LASTEXITCODE }
    }
}

$results | Format-Table -AutoSize
