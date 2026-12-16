#Requires -Version 7.5
<#
.SYNOPSIS
Copia hw.nfe.dx.dll do diretório configurado de build para o destino de publicação.
#>
[CmdletBinding(SupportsShouldProcess)]
param([string] $ProjectRoot, [string] $ConfigPath, [string] $Destination)

$ErrorActionPreference = 'Stop'
try {
    Import-Module (Join-Path $PSScriptRoot '..\core\Build.Automation.psm1') -Force
    $context = New-HwBuildContext -ProjectRoot $ProjectRoot
    $outputDirectory = Get-HwNfeDxOutputDirectory -Context $context -ConfigPath $ConfigPath -RequireConfig:($PSBoundParameters.ContainsKey('ConfigPath'))

    $source = Join-Path $outputDirectory 'hw.nfe.dx.dll'
    $options = @{ WhatIf = $WhatIfPreference }
    if ($PSBoundParameters.ContainsKey('Confirm')) { $options.Confirm = $PSBoundParameters.Confirm }
    Invoke-HwDeployDll -Context $context -Source $source -Destination $Destination @options
    exit 0
}
catch {
    [Console]::Error.WriteLine($_.Exception.Message)
    exit 1
}
