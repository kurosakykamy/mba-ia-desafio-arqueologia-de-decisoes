<#
.SYNOPSIS
    Varre arquivo(s) Markdown em busca de hashes de commit e caminhos de arquivo
    citados entre crases, e confere cada um contra o git — as mesmas checagens
    que o avaliador do desafio roda.

.PARAMETER Caminho
    Arquivo ou pasta a varrer. Pode ser passado mais de uma vez.

.NOTES
    Compatível com Windows PowerShell 5.1 (sem ??, sem ternário, sem -AsHashtable).
    Uso:
        powershell -File verificar-evidencias.ps1 -Caminho docs/adrs
        powershell -File verificar-evidencias.ps1 -Caminho docs/adrs/_trabalho/mapa-de-evidencias.md
#>
param(
    [Parameter(Mandatory = $true)]
    [string[]] $Caminho,

    [string] $RepoPath = (Get-Location).Path
)

$ErrorActionPreference = "Stop"

# Textos entre crases que o regex de hash/caminho capturaria por engano.
# Hash: 7-40 caracteres hex. Caminho: contém "/" ou termina em extensão conhecida.
$Excecoes = @(
    'clinica_<slug>',
    '/api/v1',
    '/api/v2',
    'GET /anexos/{id}',
    'DELETE /api/v1/agendamentos/{id}',
    'POST /api/v1/auth/token',
    'withoutGlobalScopes',
    'DB::table',
    'verificar-evidencias.ps1',
    'tymon/jwt-auth',
    'sentry/sentry-laravel',
    'league/flysystem-aws-s3-v3',
    'adobe/s3mock:4.7.0'
)

function Get-ArquivosAlvo {
    param([string[]] $Caminhos)
    $arquivos = @()
    foreach ($c in $Caminhos) {
        if ([System.IO.Path]::IsPathRooted($c)) {
            $full = $c
        }
        else {
            $full = Join-Path $RepoPath $c
        }
        if (Test-Path $full -PathType Container) {
            $arquivos += Get-ChildItem -Path $full -Filter "ADR-*.md" -File -ErrorAction SilentlyContinue
            $readme = Join-Path $full "README.md"
            if (Test-Path $readme) { $arquivos += Get-Item $readme }
            $mapa = Join-Path $full "mapa-de-evidencias.md"
            if (Test-Path $mapa) { $arquivos += Get-Item $mapa }
        }
        elseif (Test-Path $full -PathType Leaf) {
            $arquivos += Get-Item $full
        }
        else {
            Write-Warning "Caminho nao encontrado: $full"
        }
    }
    return $arquivos
}

function Invoke-GitQuiet {
    # git nativo escrevendo em stderr, sob $ErrorActionPreference = Stop, vira
    # NativeCommandError terminante no PS 5.1 mesmo com "2>$null". Abaixa a
    # preferencia so' para esta chamada e restaura depois.
    param([string[]] $GitArgs)
    $prev = $ErrorActionPreference
    $ErrorActionPreference = "SilentlyContinue"
    try {
        $saida = & git -C $RepoPath @GitArgs 2>$null
        return @{ Saida = $saida; Codigo = $LASTEXITCODE }
    }
    finally {
        $ErrorActionPreference = $prev
    }
}

function Test-Hash {
    param([string] $Hash)
    if ($Excecoes -contains $Hash) { return $null }
    if ($Hash -notmatch '^[0-9a-f]{7,40}$') { return $null }
    $r = Invoke-GitQuiet -GitArgs @("cat-file", "-e", "$Hash^{commit}")
    if ($r.Codigo -eq 0) { return $true } else { return $false }
}

function Test-Caminho {
    param([string] $CaminhoOriginal)
    if ($Excecoes -contains $CaminhoOriginal) { return $null }

    # Rastros citam "arquivo:linha" ou "arquivo:linhaA-linhaB"; git log nao
    # entende o sufixo de linha, entao descasca antes de testar o caminho.
    $Caminho = $CaminhoOriginal -replace ':\d+(-\d+)?$', ''

    # precisa parecer caminho de arquivo: tem "/" OU termina em extensao conhecida
    $pareceArquivo = ($Caminho -match '/') -or ($Caminho -match '\.(php|md|ya?ml|json|env|puml|ps1|sql|conf|ini)$')
    if (-not $pareceArquivo) { return $null }
    # descarta coisas obviamente nao-caminho: rotas com chaves, wildcards de rota
    if ($Caminho -match '\{|\*|^https?://') { return $null }
    $r = Invoke-GitQuiet -GitArgs @("log", "main", "--oneline", "--", $Caminho)
    if ($r.Saida) { return $true } else { return $false }
}

$arquivos = Get-ArquivosAlvo -Caminhos $Caminho
if (-not $arquivos -or $arquivos.Count -eq 0) {
    Write-Error "Nenhum arquivo encontrado em: $($Caminho -join ', ')"
    exit 2
}

$totalFalhas = 0
$hashesVistos = New-Object System.Collections.Generic.HashSet[string]
$caminhosVistos = New-Object System.Collections.Generic.HashSet[string]

foreach ($arquivo in $arquivos) {
    Write-Output "=== $($arquivo.FullName) ==="
    $conteudo = Get-Content -Path $arquivo.FullName -Raw -Encoding UTF8
    # Blocos cercados por tres crases (``` ... ```, diagramas ASCII, mermaid,
    # exemplos de prompt) nao sao citacao de evidencia; removidos antes do
    # regex de crase simples, senao o par mais proximo de crases do bloco
    # cercado e' lido como uma unica citacao gigante.
    $conteudo = [regex]::Replace($conteudo, '(?s)```.*?```', '')

    $matches = [regex]::Matches($conteudo, '`([^`]+)`')
    foreach ($m in $matches) {
        $texto = $m.Groups[1].Value

        $resultadoHash = Test-Hash -Hash $texto
        if ($null -ne $resultadoHash) {
            if (-not $hashesVistos.Contains($texto)) {
                $hashesVistos.Add($texto) | Out-Null
                if ($resultadoHash) {
                    Write-Output "OK    hash  $texto"
                }
                else {
                    Write-Output "FALHA hash  $texto  (nao existe no repositorio)"
                    $totalFalhas++
                }
            }
            continue
        }

        $resultadoCaminho = Test-Caminho -Caminho $texto
        if ($null -ne $resultadoCaminho) {
            if (-not $caminhosVistos.Contains($texto)) {
                $caminhosVistos.Add($texto) | Out-Null
                if ($resultadoCaminho) {
                    Write-Output "OK    path  $texto"
                }
                else {
                    Write-Output "FALHA path  $texto  (sem historico em main)"
                    $totalFalhas++
                }
            }
        }
    }
}

Write-Output ""
Write-Output "Hashes verificados: $($hashesVistos.Count)"
Write-Output "Caminhos verificados: $($caminhosVistos.Count)"
Write-Output "FALHAS: $totalFalhas"

if ($totalFalhas -gt 0) { exit 1 } else { exit 0 }
