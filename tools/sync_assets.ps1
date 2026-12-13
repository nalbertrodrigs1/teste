#requires -Version 5.1
<#
.SYNOPSIS
Sincroniza os PNGs gerados pelo Forge2D com o jogo.

.DESCRIPTION
Le exports/manifest.json do Forge2D, valida dimensoes e SHA-256 de cada PNG,
copia os arquivos para assets/procedural/ e confere os hashes no destino.
Falha se o manifesto divergir dos arquivos gerados. O manifest.json tambem
vai para assets/procedural/ para rastrear a versao dos assets.

.PARAMETER ForgePath
Raiz do projeto NoctAssetsForge2D. Padrao: C:\Users\Nalbert\Documents\NoctAssetsForge2D

.PARAMETER GamePath
Raiz do jogo. Padrao: pasta pai deste script (tools/ -> raiz do repo).

.PARAMETER CheckOnly
Nao copia nada; apenas valida exports/ e assets/procedural/ contra o manifesto.

.EXAMPLE
powershell -ExecutionPolicy Bypass -File tools/sync_assets.ps1

.EXAMPLE
powershell -ExecutionPolicy Bypass -File tools/sync_assets.ps1 -CheckOnly
#>
[CmdletBinding()]
param(
    [string]$ForgePath = "C:\Users\Nalbert\Documents\NoctAssetsForge2D",
    [string]$GamePath = "",
    [switch]$CheckOnly
)

$ErrorActionPreference = "Stop"

if ([string]::IsNullOrWhiteSpace($GamePath)) {
    $GamePath = Split-Path -Parent $PSScriptRoot
}

function Get-Sha256Hex {
    param([Parameter(Mandatory = $true)][string]$Path)

    $stream = [System.IO.File]::OpenRead($Path)
    try {
        $sha = [System.Security.Cryptography.SHA256]::Create()
        try {
            $hash = $sha.ComputeHash($stream)
        }
        finally {
            $sha.Dispose()
        }
    }
    finally {
        $stream.Dispose()
    }
    return (-join ($hash | ForEach-Object { $_.ToString("x2") }))
}

function Get-PngSize {
    param([Parameter(Mandatory = $true)][string]$Path)

    $bytes = [System.IO.File]::ReadAllBytes($Path)
    if ($bytes.Length -lt 24) {
        throw "PNG invalido (curto demais): $Path"
    }
    if ($bytes[0] -ne 0x89 -or $bytes[1] -ne 0x50 -or $bytes[2] -ne 0x4E -or $bytes[3] -ne 0x47) {
        throw "Assinatura PNG invalida: $Path"
    }
    if ($bytes[12] -ne 0x49 -or $bytes[13] -ne 0x48 -or $bytes[14] -ne 0x44 -or $bytes[15] -ne 0x52) {
        throw "Cabecalho IHDR ausente: $Path"
    }

    $width = ([int]$bytes[16] * 16777216) + ([int]$bytes[17] * 65536) + ([int]$bytes[18] * 256) + [int]$bytes[19]
    $height = ([int]$bytes[20] * 16777216) + ([int]$bytes[21] * 65536) + ([int]$bytes[22] * 256) + [int]$bytes[23]
    return [pscustomobject]@{ Width = $width; Height = $height }
}

$manifestPath = Join-Path $ForgePath "exports\manifest.json"
$sourceDir = Join-Path $ForgePath "exports"
$destDir = Join-Path $GamePath "assets\procedural"

if (-not (Test-Path -LiteralPath $ForgePath)) {
    throw "Forge2D nao encontrado em: $ForgePath"
}
if (-not (Test-Path -LiteralPath $manifestPath)) {
    throw "Manifesto nao encontrado: $manifestPath. Rode forge_2d.gd primeiro."
}
if (-not (Test-Path -LiteralPath $destDir)) {
    throw "Pasta de destino nao encontrada: $destDir"
}

$manifest = Get-Content -LiteralPath $manifestPath -Raw -Encoding UTF8 | ConvertFrom-Json
if ($null -eq $manifest.assets) {
    throw "Manifesto sem a lista 'assets': $manifestPath"
}
if ([int]$manifest.schema -ne 1) {
    throw "Schema de manifesto nao suportado: $($manifest.schema) (esperado: 1)"
}

$assets = @($manifest.assets)
if ($assets.Count -ne [int]$manifest.count) {
    throw "manifest.count=$($manifest.count) mas assets=$($assets.Count)"
}

$sourceFiles = @(Get-ChildItem -LiteralPath $sourceDir -Filter "*.png" -File | Sort-Object Name)
if ($sourceFiles.Count -ne $assets.Count) {
    throw "O manifesto lista $($assets.Count) PNGs, mas exports/ tem $($sourceFiles.Count). Rode o gerador de novo."
}

$manifestNames = @{}
$validated = 0
foreach ($asset in $assets) {
    $name = [string]$asset.file
    if ($name -notmatch "^[a-z0-9_]+\.png$") {
        throw "Nome de asset invalido no manifesto: '$name'"
    }
    if ($manifestNames.ContainsKey($name)) {
        throw "Asset duplicado no manifesto: $name"
    }
    $manifestNames[$name] = $true

    $sourcePath = Join-Path $sourceDir $name
    if (-not (Test-Path -LiteralPath $sourcePath)) {
        throw "PNG listado no manifesto nao existe em exports/: $name"
    }

    $size = Get-PngSize $sourcePath
    if ($size.Width -ne [int]$asset.width -or $size.Height -ne [int]$asset.height) {
        throw ("Dimensao divergente em {0}: manifesto {1}x{2}, arquivo {3}x{4}" -f `
            $name, $asset.width, $asset.height, $size.Width, $size.Height)
    }

    $expectedHash = ([string]$asset.sha256).ToLowerInvariant()
    if ($expectedHash -notmatch "^[0-9a-f]{64}$") {
        throw "SHA-256 invalido no manifesto para $name"
    }
    $actualHash = Get-Sha256Hex $sourcePath
    if ($actualHash -ne $expectedHash) {
        throw ("SHA-256 divergente em {0}: manifesto {1}, arquivo {2}. Rode o gerador de novo." -f `
            $name, $expectedHash, $actualHash)
    }
    $validated++
}

foreach ($file in $sourceFiles) {
    if (-not $manifestNames.ContainsKey($file.Name)) {
        throw "PNG em exports/ fora do manifesto: $($file.Name). Rode o gerador de novo."
    }
}

Write-Host ("Manifesto OK: {0} assets validados contra exports/." -f $validated)

if (-not $CheckOnly) {
    foreach ($asset in $assets) {
        $name = [string]$asset.file
        Copy-Item -LiteralPath (Join-Path $sourceDir $name) -Destination (Join-Path $destDir $name) -Force
    }
    Copy-Item -LiteralPath $manifestPath -Destination (Join-Path $destDir "manifest.json") -Force
}

$destinationFailures = @()
foreach ($asset in $assets) {
    $name = [string]$asset.file
    $destPath = Join-Path $destDir $name
    if (-not (Test-Path -LiteralPath $destPath)) {
        $destinationFailures += "$name (ausente)"
        continue
    }
    $destHash = Get-Sha256Hex $destPath
    $expectedHash = ([string]$asset.sha256).ToLowerInvariant()
    if ($destHash -ne $expectedHash) {
        $destinationFailures += "$name (hash $destHash)"
    }
}
if ($destinationFailures.Count -gt 0) {
    throw ("Assets do jogo divergem do manifesto:`n  " + ($destinationFailures -join "`n  "))
}

foreach ($file in @(Get-ChildItem -LiteralPath $destDir -Filter "*.png" -File)) {
    if (-not $manifestNames.ContainsKey($file.Name)) {
        Write-Warning "PNG sem manifesto em assets/procedural/: $($file.Name)"
    }
}

$destManifest = Join-Path $destDir "manifest.json"
if (-not (Test-Path -LiteralPath $destManifest)) {
    throw "manifest.json nao foi copiado para $destDir"
}
$sourceManifestHash = Get-Sha256Hex $manifestPath
$destManifestHash = Get-Sha256Hex $destManifest
if ($sourceManifestHash -ne $destManifestHash) {
    throw "manifest.json copiado difere do original"
}

if ($CheckOnly) {
    Write-Host ("CHECK_OK: {0} assets do jogo conferem com o manifesto." -f $validated)
}
else {
    Write-Host ("SYNC_OK: {0} PNGs + manifest.json sincronizados em {1}" -f $validated, $destDir)
}
