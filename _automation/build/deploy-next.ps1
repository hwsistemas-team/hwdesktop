#Requires -Version 7.5
<# .SYNOPSIS
Copia hw.next.dll do clone para o destino de publicação configurado.
#>
[CmdletBinding(SupportsShouldProcess)]
param([string] $ProjectRoot, [string] $Destination)

$ErrorActionPreference = 'Stop'
try {
    Import-Module (Join-Path $PSScriptRoot '..\core\Build.Automation.psm1') -Force
    $context = New-HwBuildContext -ProjectRoot $ProjectRoot
    $source = Join-Path $context.BplRoot 'hw.next.dll'
    $options = @{ WhatIf = $WhatIfPreference }
    if ($PSBoundParameters.ContainsKey('Confirm')) { $options.Confirm = $PSBoundParameters.Confirm }
    Invoke-HwDeployDll -Context $context -Source $source -Destination $Destination @options
    exit 0
}
catch { [Console]::Error.WriteLine($_.Exception.Message); exit 1 }
