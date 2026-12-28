param(
    [Parameter(Mandatory = $true)]
    [ValidateSet('Ligar', 'Desligar')]
    [string]$Acao,

    [string]$Repositorio = (Get-Location).Path
)

$ErrorActionPreference = 'Stop'

$diretorio = git -C $Repositorio rev-parse --path-format=absolute --git-path hooks
if ($LASTEXITCODE -ne 0) {
    throw "Nao foi possivel localizar os hooks de $Repositorio."
}

$ativar = $Acao -eq 'Ligar'
$blocoCrg = '(?ms)^# >>> code-review-graph (?:pre-commit|sync) hook >>>\r?\n.*?^# <<< code-review-graph (?:pre-commit|sync) hook <<<[ \t]*(?:\r?\n|$)'

$alteracoes = foreach ($nome in @('pre-commit', 'post-checkout', 'post-merge', 'post-rewrite')) {
    $ativo = Join-Path $diretorio $nome
    $desativado = "$ativo.disabled"

    if ((Test-Path -LiteralPath $ativo) -and (Test-Path -LiteralPath $desativado)) {
        throw "Existem duas copias de $nome. Confira os arquivos antes de continuar."
    }

    $origem = if ($ativar) { $desativado } else { $ativo }
    $destino = if ($ativar) { $ativo } else { $desativado }
    if (-not (Test-Path -LiteralPath $origem -PathType Leaf)) {
        continue
    }

    $texto = Get-Content -LiteralPath $origem -Raw
    $resto = [regex]::Replace($texto, $blocoCrg, '').Trim()
    if ([regex]::Matches($texto, $blocoCrg).Count -ne 1 -or $resto -ne '#!/bin/sh') {
        throw "O arquivo $origem nao e exclusivo do Code Review Graph."
    }

    [pscustomobject]@{
        Origem = $origem
        NomeDestino = Split-Path -Leaf $destino
    }
}

if (-not $alteracoes) {
    Write-Output 'Nenhum hook precisou mudar.'
    return
}

foreach ($arquivo in $alteracoes) {
    Rename-Item -LiteralPath $arquivo.Origem -NewName $arquivo.NomeDestino
    Write-Output "$Acao | $($arquivo.NomeDestino)"
}