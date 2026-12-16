#Requires -Version 7.5
[CmdletBinding(SupportsShouldProcess)]
param(
    [string] $ProjectRoot,
    [ValidateSet('Debug', 'Release')] [string] $Configuration = 'Release',
    [string] $DelphiBin = (Join-Path ${env:ProgramFiles(x86)} 'Embarcadero\Studio\20.0\bin')
)

$ErrorActionPreference = 'Stop'
try {
    Import-Module (Join-Path $PSScriptRoot '..\core\Build.Automation.psm1') -Force
    $context = New-HwBuildContext -ProjectRoot $ProjectRoot
    $projectPath = Join-Path $context.ProjectRoot 'Utilitario\HW.UTILS.DX\hw.utils.dx.dproj'
    if (-not (Test-Path -LiteralPath $projectPath -PathType Leaf)) { throw "Projeto da DLL não encontrado: $projectPath" }
    $dllFile = Join-Path $context.BplRoot 'hw.utils.dx.dll'
    if (-not $PSCmdlet.ShouldProcess($dllFile, "Compilar hw.utils.dx.dll ($Configuration/Win32)")) { exit 0 }

    $rsVarsFile = (Get-Item -LiteralPath (Join-Path $DelphiBin 'rsvars.bat')).FullName
    $delphiRoot = Split-Path -Parent (Split-Path -Parent $rsVarsFile)
    $rioLibrary = Join-Path $delphiRoot 'lib\win32\release'
    if ($rsVarsFile.Contains('%') -or -not (Test-Path -LiteralPath (Join-Path $rioLibrary 'System.dcu') -PathType Leaf)) {
        throw "Instalação do Delphi Rio/Win32 inválida: $DelphiBin"
    }

    $ideRoot = 'HKCU:\Software\Embarcadero\BDS\20.0'
    $ideSearchPath = ''
    $ideVariables = $null
    try {
        $ideSearchPath = Get-ItemPropertyValue -LiteralPath "$ideRoot\Library\Win32" -Name 'Search Path' -ErrorAction Stop
        $ideVariables = Get-ItemProperty -LiteralPath "$ideRoot\Environment Variables" -ErrorAction Stop
    }
    catch { Write-Verbose "Configuração de bibliotecas da IDE: $($_.Exception.Message)" }
    $variables = @{
        BDS = $delphiRoot
        BDSLIB = Join-Path $delphiRoot 'lib'
        BDSCOMMONDIR = Join-Path ([Environment]::GetFolderPath('CommonDocuments')) 'Embarcadero\Studio\20.0'
        Platform = 'Win32'
        Config = $Configuration
    }
    $libraryPaths = @($rioLibrary) + @($ideSearchPath -split ';' | ForEach-Object {
        [regex]::Replace($_.Trim(), '\$\(([A-Za-z_][A-Za-z0-9_]*)\)', {
            param($reference)
            $name = $reference.Groups[1].Value
            if ($variables.ContainsKey($name)) { return [string]$variables[$name] }
            if ($ideVariables -and $ideVariables.PSObject.Properties[$name]) { return [string]$ideVariables.$name }
            return [Environment]::GetEnvironmentVariable($name) ?? $reference.Value
        })
    } | Where-Object { $_ })

    [void][IO.Directory]::CreateDirectory($context.BplRoot)
    $build = [Diagnostics.ProcessStartInfo]::new($env:ComSpec)
    $build.WorkingDirectory = $context.ProjectRoot
    $build.UseShellExecute = $false
    $build.Environment['HWDESKTOP_UTILS_RSVARS'] = $rsVarsFile
    $build.Environment['HWDESKTOP_UTILS_CONFIG'] = $Configuration
    $build.Environment['DelphiLibraryPath'] = ($libraryPaths | Select-Object -Unique) -join ';'
    $build.Arguments = '/d /v:off /c call "%HWDESKTOP_UTILS_RSVARS%" && msbuild.exe Utilitario\HW.UTILS.DX\hw.utils.dx.dproj /t:Build /p:Config=%HWDESKTOP_UTILS_CONFIG% /p:Platform=Win32 /p:DCC_ForceExecute=true /nologo /v:minimal'

    Write-Host "Compilando hw.utils.dx.dll ($Configuration/Win32) em $($context.ProjectRoot)"
    $process = [Diagnostics.Process]::Start($build)
    try {
        $process.WaitForExit()
        $buildExitCode = $process.ExitCode
    }
    finally { $process.Dispose() }
    if ($buildExitCode -ne 0) { throw "A compilação de hw.utils.dx.dll falhou (código $buildExitCode)." }
    if (-not (Test-Path -LiteralPath $dllFile -PathType Leaf)) { throw "O build terminou sem gerar a DLL esperada: $dllFile" }

    Write-Host "DLL compilada: $dllFile"
    exit 0
}
catch { [Console]::Error.WriteLine($_.Exception.Message); exit 1 }
