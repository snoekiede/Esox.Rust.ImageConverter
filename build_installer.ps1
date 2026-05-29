param(
    [string]$ProjectRoot = $PSScriptRoot
)

$ErrorActionPreference = 'Stop'

$releaseExe = Join-Path $ProjectRoot 'target\release\EsoxConvert.exe'
$installerScript = Join-Path $ProjectRoot 'installer\EsoxConvert.iss'
$installerOutDir = Join-Path $ProjectRoot 'target\installer'

if (-not (Test-Path $releaseExe)) {
    Write-Host 'Building release binary first...'
    Push-Location $ProjectRoot
    cargo build --release
    Pop-Location
}

New-Item -ItemType Directory -Force -Path $installerOutDir | Out-Null

$possibleIsccPaths = @(
    Join-Path $env:LOCALAPPDATA 'Programs\Inno Setup 6\ISCC.exe'
    Join-Path ${env:ProgramFiles(x86)} 'Inno Setup 6\ISCC.exe'
    Join-Path ${env:ProgramFiles} 'Inno Setup 6\ISCC.exe'
)

$iscc = $possibleIsccPaths | Where-Object { $_ -and (Test-Path $_) } | Select-Object -First 1

if (-not $iscc) {
    throw 'Inno Setup compiler not found. Install Inno Setup 6, then rerun this script.'
}

& $iscc $installerScript | Out-Host

if ($LASTEXITCODE -ne 0) {
    throw "Installer build failed with exit code $LASTEXITCODE."
}

Write-Host "Installer written to $installerOutDir"

