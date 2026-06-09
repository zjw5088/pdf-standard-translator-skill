param(
    [switch]$SkipInstall
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

$exe = Join-Path $env:USERPROFILE ".mineru\bin\mineru-open-api.exe"

if (-not (Test-Path -LiteralPath $exe) -and -not $SkipInstall) {
    Write-Host "Installing MinerU Open API CLI..."
    irm https://cdn-mineru.openxlab.org.cn/open-api-cli/install.ps1 | iex
}

if (-not (Test-Path -LiteralPath $exe)) {
    throw "mineru-open-api.exe not found. Expected path: $exe"
}

Write-Host "MinerU CLI:"
& $exe version

$config = Join-Path $env:USERPROFILE ".mineru\config.yaml"
if (Test-Path -LiteralPath $config) {
    $item = Get-Item -LiteralPath $config
    Write-Host "Auth config exists: $($item.FullName)"
    Write-Host "Last updated: $($item.LastWriteTime)"
} else {
    Write-Host "Auth config not found."
    Write-Host "Run this once for precision extraction:"
    Write-Host "& `"$exe`" auth"
}

Write-Host "Executable path for automation:"
Write-Host $exe
