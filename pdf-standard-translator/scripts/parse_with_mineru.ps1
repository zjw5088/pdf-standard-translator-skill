param(
    [Parameter(Mandatory = $true)]
    [string]$InputPath,

    [string]$OutputDir = "mineru_out",
    [string]$Formats = "md,json,html",
    [string]$Language = "east_slavic",
    [string]$Model = "auto",
    [string]$Pages = "",
    [int]$Timeout = 1800,
    [switch]$Ocr,
    [switch]$Flash
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

$exe = $env:MINERU_OPEN_API_EXE
if ([string]::IsNullOrWhiteSpace($exe)) {
    $exe = Join-Path $env:USERPROFILE ".mineru\bin\mineru-open-api.exe"
}
if (-not (Test-Path -LiteralPath $exe)) {
    throw "mineru-open-api.exe not found. Run scripts/install_mineru_open_api.ps1 first."
}

$isUrl = $InputPath -match '^https?://'
if (-not $isUrl) {
    $InputPath = (Resolve-Path -LiteralPath $InputPath).Path
}

$OutputDir = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($OutputDir)
New-Item -ItemType Directory -Path $OutputDir -Force | Out-Null

if ($Flash) {
    $args = @("flash-extract", $InputPath, "-o", $OutputDir, "--language", $Language, "--timeout", "$Timeout", "--formula", "--table")
} else {
    $args = @("extract", $InputPath, "-o", $OutputDir, "-f", $Formats, "--language", $Language, "--model", $Model, "--formula", "--table", "--timeout", "$Timeout")
}

if (-not [string]::IsNullOrWhiteSpace($Pages)) {
    $args += @("--pages", $Pages)
}
if ($Ocr) {
    $args += "--ocr"
}

Write-Host "Running MinerU:"
Write-Host "$exe $($args -join ' ')"
& $exe @args
if ($LASTEXITCODE -ne 0) {
    throw "MinerU extraction failed with exit code $LASTEXITCODE"
}

Write-Host "MinerU output directory:"
Write-Host $OutputDir
Get-ChildItem -LiteralPath $OutputDir -Recurse -File | Select-Object FullName, Length, LastWriteTime
