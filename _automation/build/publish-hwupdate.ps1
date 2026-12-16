#Requires -Version 7.5
[CmdletBinding(SupportsShouldProcess)]
param([string] $ProjectRoot)

$ErrorActionPreference = 'Stop'
$PSNativeCommandUseErrorActionPreference = $false
try {
    Import-Module (Join-Path $PSScriptRoot '..\core\Build.Automation.psm1') -Force
    $context = New-HwBuildContext -ProjectRoot $ProjectRoot
    $target = Get-HwDeployTarget -Context $context
    if ($target.Transport -ne 'Linux') { throw 'Configure Transport = ''Linux'' em deploy.local.psd1 para liberar a versão.' }

    $zip = "$($target.Server):$($target.OutputPath.TrimEnd('/'))/$($target.Version).zip"
    if (-not $PSCmdlet.ShouldProcess($zip, "Gerar e publicar o ZIP do Hw Update a partir de $($target.WorkPath)")) { exit 0 }
    $ssh = (Get-Command ssh.exe -CommandType Application -TotalCount 1).Source
    # Os caminhos e a versão passaram pela validação de configuração antes de compor o comando remoto.
    $command = "bash -- '$($target.ReleaseScript)' '$($target.Version)' '$($target.WorkPath)' '$($target.OutputPath)'"
    Write-Host "Liberando $zip"
    & $ssh -t $target.Server $command
    if ($LASTEXITCODE -ne 0) { throw "A liberação no Linux falhou (código $LASTEXITCODE)." }
    exit 0
}
catch { [Console]::Error.WriteLine($_.Exception.Message); exit 1 }
