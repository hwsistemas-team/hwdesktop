#Requires -Version 7.5
[CmdletBinding(SupportsShouldProcess)]
param([string] $ProjectRoot, [string[]] $Items)

$ErrorActionPreference = 'Stop'
$PSNativeCommandUseErrorActionPreference = $false
try {
    Import-Module (Join-Path $PSScriptRoot '..\core\Build.Automation.psm1') -Force
    $context = New-HwBuildContext -ProjectRoot $ProjectRoot
    $target = Get-HwDeployTarget -Context $context
    if ($target.Transport -ne 'Linux') { throw 'Configure Transport = ''Linux'' em deploy.local.psd1 para baixar os binários.' }

    $options = @(
        [pscustomobject]@{ Id = 'BPLs'; Item = 'Todas as BPLs do catálogo de compilação' }
        [pscustomobject]@{ Id = 'hw.next.dll'; Item = 'Next' }
        [pscustomobject]@{ Id = 'hw.nfe.dx.dll'; Item = 'ACBr DFe' }
        [pscustomobject]@{ Id = 'hw.utils.dx.dll'; Item = 'HW Utils' }
    )
    $selected = @($Items -split ',' | Where-Object { $_ } | ForEach-Object { $_.Trim() } | Where-Object { $_ })
    if ($selected.Count -eq 0) {
        if ($WhatIfPreference -or [Console]::IsInputRedirected -or -not (Get-Command Out-GridView -ErrorAction SilentlyContinue)) {
            throw 'Informe -Items com BPLs, hw.next.dll, hw.nfe.dx.dll ou hw.utils.dx.dll para baixar sem a janela de seleção.'
        }
        $selected = @($options | Out-GridView -Title "Binários da versão $($target.Version) (Ctrl+clique para selecionar vários)" -PassThru | Select-Object -ExpandProperty Id)
        if ($selected.Count -eq 0) { exit 0 }
    }
    $unknown = @($selected | Where-Object { $_ -notin $options.Id })
    if ($unknown.Count) { throw "Itens desconhecidos: $($unknown -join ', ')." }

    $binaries = @(
        if ('BPLs' -in $selected) {
            foreach ($package in Get-HwBuildPackages -Context $context) {
                [pscustomobject]@{ Name = "$($package.Name).bpl"; Directory = $context.BplRoot }
            }
        }
        foreach ($option in $options | Where-Object { $_.Id -ne 'BPLs' -and $_.Id -in $selected }) {
            $destination = $context.BplRoot
            if ($option.Id -eq 'hw.nfe.dx.dll') { $destination = Get-HwNfeDxOutputDirectory -Context $context }
            [pscustomobject]@{ Name = $option.Id; Directory = $destination }
        }
    )
    if (-not $PSCmdlet.ShouldProcess($target.Destination, "Baixar $($binaries.Count) binários para $($context.ProjectRoot)")) { exit 0 }

    $ssh = (Get-Command ssh.exe -CommandType Application -TotalCount 1).Source
    $remotePath = "$($target.WorkPath)/software"
    $remoteProgram = @'
import json
import os
import shutil
import sys
from zipfile import ZipFile

directory, *names = sys.argv[1:]
available = {name.lower(): [] for name in names}
with os.scandir(directory) as files:
    for file in files:
        key = file.name.lower()
        if file.name.isascii() and key in available and file.is_file(follow_symlinks=False):
            available[key].append(file.name)

manifest = {}
with ZipFile(sys.stdout.buffer, "w") as bundle:
    for name in names:
        candidates = available[name.lower()]
        if len(candidates) != 1:
            manifest[name] = {"candidates": sorted(candidates)}
            continue
        print("Recebendo " + name, file=sys.stderr, flush=True)
        with open(os.path.join(directory, candidates[0]), "rb") as source:
            modified_ticks = os.fstat(source.fileno()).st_mtime_ns // 100
            with bundle.open(name, "w", force_zip64=True) as entry:
                shutil.copyfileobj(source, entry)
        manifest[name] = {"modifiedTicks": modified_ticks}
    bundle.writestr("manifest.json", json.dumps(manifest))
'@
    $encodedProgram = [Convert]::ToBase64String([Text.Encoding]::UTF8.GetBytes($remoteProgram))
    $names = ($binaries.Name | ForEach-Object { "'$_'" }) -join ' '
    $command = "python3 -c 'import base64,sys; exec(base64.b64decode(sys.argv.pop(1)))' '$encodedProgram' '$remotePath' $names"

    $missing = 0
    $conflicts = 0
    $failed = 0
    $copied = 0
    $temporary = [IO.Directory]::CreateTempSubdirectory('hwdesktop-download-')
    $bundlePath = Join-Path $temporary.FullName 'binarios.zip'
    try {
        Write-Host "Origem: $($target.Destination)"
        Write-Host "Baixando os binários selecionados da versão $($target.Version)..."
        & $ssh -T $target.Server $command > $bundlePath
        if ($LASTEXITCODE -ne 0) { throw "Falha ao baixar os binários via SSH (código $LASTEXITCODE)." }

        $bundle = [IO.Compression.ZipFile]::OpenRead($bundlePath)
        try {
            $manifestEntry = $bundle.GetEntry('manifest.json')
            if (-not $manifestEntry) { throw 'O lote recebido não contém o manifesto de binários.' }
            $reader = [IO.StreamReader]::new($manifestEntry.Open())
            try { $manifest = $reader.ReadToEnd() | ConvertFrom-Json -AsHashtable }
            finally { $reader.Dispose() }

            foreach ($binary in $binaries) {
                $result = $manifest[$binary.Name]
                if (-not $result) { throw "O manifesto não contém o resultado para $($binary.Name)." }
                if ($result.ContainsKey('candidates')) {
                    if ($result.candidates.Count -eq 0) {
                        Write-Host "[AUSENTE] $($binary.Name)" -ForegroundColor Yellow
                        $missing++
                    }
                    else {
                        Write-Host "[CONFLITO] $($binary.Name): $($result.candidates -join ', ')" -ForegroundColor Yellow
                        $conflicts++
                    }
                    continue
                }

                $destination = Join-Path $binary.Directory $binary.Name
                $staged = $null
                try {
                    $entry = $bundle.GetEntry($binary.Name)
                    if (-not $entry -or -not $result.ContainsKey('modifiedTicks')) { throw 'A entrada ou a data de modificação está ausente no lote.' }
                    $lastWriteTime = [datetime]::UnixEpoch.AddTicks([long]$result.modifiedTicks)
                    [void][IO.Directory]::CreateDirectory($binary.Directory)
                    $staged = Join-Path $binary.Directory ('.hwdownload-' + [guid]::NewGuid().ToString('N') + '.tmp')
                    [IO.Compression.ZipFileExtensions]::ExtractToFile($entry, $staged)
                    [IO.File]::SetLastWriteTimeUtc($staged, $lastWriteTime)
                    [IO.File]::Move($staged, $destination, $true)
                    Write-Host "[OK] $destination"
                    $copied++
                }
                catch {
                    Write-Host "[ERRO] ${destination}: $($_.Exception.Message)" -ForegroundColor Red
                    $failed++
                }
                finally { if ($staged) { [IO.File]::Delete($staged) } }
            }
        }
        finally { $bundle.Dispose() }
    }
    finally {
        [IO.File]::Delete($bundlePath)
        $temporary.Delete()
    }

    Write-Host "Copiados: $copied | Ausentes: $missing | Conflitos: $conflicts | Falhas locais: $failed"
    if ($missing + $conflicts + $failed -gt 0) { exit 1 }
    exit 0
}
catch { [Console]::Error.WriteLine($_.Exception.Message); exit 1 }
