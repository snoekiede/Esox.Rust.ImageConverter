param(
    [string]$ProjectRoot = $PSScriptRoot,
    [ValidateSet('user', 'machine')]
    [string]$Scope = 'user',
    [string]$InstallerPath
)

$ErrorActionPreference = 'Stop'

function Test-PathContainsEntry {
    param(
        [string]$PathValue,
        [string]$Entry
    )

    if ([string]::IsNullOrWhiteSpace($PathValue)) {
        return $false
    }

    $needle = ';' + $Entry.ToLowerInvariant().TrimEnd('\\') + ';'
    $haystack = ';' + $PathValue.ToLowerInvariant() + ';'
    return $haystack.Contains($needle)
}

if (-not $InstallerPath) {
    $fileName = if ($Scope -eq 'machine') { 'EsoxConvert-Setup-Machine.exe' } else { 'EsoxConvert-Setup.exe' }
    $InstallerPath = Join-Path $ProjectRoot "target\installer\$fileName"
}

if (-not (Test-Path $InstallerPath)) {
    Write-Host "Installer not found at $InstallerPath. Building it first..."
    & (Join-Path $ProjectRoot 'build_installer.ps1') -ProjectRoot $ProjectRoot -Scope $Scope
}

if (-not (Test-Path $InstallerPath)) {
    throw "Installer still not found after build: $InstallerPath"
}

if ($Scope -eq 'machine') {
    $isAdmin = ([Security.Principal.WindowsPrincipal] [Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
    if (-not $isAdmin) {
        throw 'Machine install requires an elevated PowerShell session. Start PowerShell as Administrator and rerun.'
    }
}

Write-Host "Running installer: $InstallerPath"
$installerLog = Join-Path $ProjectRoot ("target\\installer\\install-{0}.log" -f $Scope)
& $InstallerPath '/VERYSILENT' '/SUPPRESSMSGBOXES' '/NORESTART' '/SP-' '/TASKS="modifypath"' ('/LOG="{0}"' -f $installerLog)

if ($LASTEXITCODE -ne 0) {
    throw "Installer failed with exit code $LASTEXITCODE. See log: $installerLog"
}

$installDir = if ($Scope -eq 'machine') {
    Join-Path $env:ProgramFiles 'EsoxConvert'
} else {
    Join-Path $env:LOCALAPPDATA 'Programs\EsoxConvert'
}

$installedExe = Join-Path $installDir 'EsoxConvert.exe'
if (-not (Test-Path $installedExe)) {
    throw "Installed executable not found: $installedExe"
}

Write-Host "Installed executable found: $installedExe"
$helpOutput = & $installedExe --help 2>&1 | Out-String
if ($LASTEXITCODE -ne 0) {
    throw "Installed executable failed to run --help. Output:`n$helpOutput"
}

$pathValue = if ($Scope -eq 'machine') {
    (Get-ItemProperty 'HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\Environment' -Name Path).Path
} else {
    (Get-ItemProperty 'HKCU:\Environment' -Name Path -ErrorAction SilentlyContinue).Path
}

if (-not (Test-PathContainsEntry -PathValue $pathValue -Entry $installDir)) {
    throw "PATH verification failed. Expected to find '$installDir' in the $Scope PATH entry."
}

Write-Host "PATH contains install directory for $Scope scope."
Write-Host 'Verification passed. Open a new terminal window before running EsoxConvert from arbitrary folders.'

