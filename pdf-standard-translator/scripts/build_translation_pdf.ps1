param(
    [Parameter(Mandatory = $true)]
    [string]$MarkdownPath,

    [string]$HtmlPath = "",
    [string]$PdfPath = "",
    [string]$CssPath = "",
    [string]$Title = "Translated Standard"
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

$MarkdownPath = (Resolve-Path -LiteralPath $MarkdownPath).Path
$baseDir = Split-Path -Parent $MarkdownPath
$stem = [System.IO.Path]::GetFileNameWithoutExtension($MarkdownPath)

if ([string]::IsNullOrWhiteSpace($HtmlPath)) {
    $HtmlPath = Join-Path $baseDir "$stem.html"
}
if ([string]::IsNullOrWhiteSpace($PdfPath)) {
    $PdfPath = Join-Path $baseDir "$stem.pdf"
}
if ([string]::IsNullOrWhiteSpace($CssPath)) {
    $CssPath = Join-Path $baseDir "print.css"
}

$HtmlPath = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($HtmlPath)
$PdfPath = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($PdfPath)
$CssPath = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($CssPath)

if (-not (Test-Path -LiteralPath $CssPath)) {
    @"
@page { size: A4; margin: 18mm 16mm; }
body { font-family: "Noto Serif CJK SC", "Microsoft YaHei", "SimSun", "Times New Roman", serif; font-size: 10.5pt; line-height: 1.55; color: #111; }
h1, h2, h3, h4 { break-after: avoid; line-height: 1.25; }
h1 { font-size: 20pt; text-align: center; }
h2 { font-size: 15pt; border-bottom: 1px solid #999; padding-bottom: 3pt; }
h3 { font-size: 12.5pt; }
p { margin: 0 0 7pt; }
table { width: 100%; border-collapse: collapse; margin: 8pt 0 11pt; font-size: 9pt; break-inside: avoid; }
th, td { border: 0.8pt solid #333; padding: 4pt 5pt; vertical-align: top; }
th { font-weight: 700; text-align: center; }
img { max-width: 100%; height: auto; }
.formula { font-family: "Cambria Math", "Times New Roman", serif; white-space: nowrap; }
.display-formula { font-family: "Cambria Math", "Times New Roman", serif; text-align: center; margin: 9pt 0; break-inside: avoid; }
code { font-family: Consolas, monospace; font-size: 9pt; }
pre { white-space: pre-wrap; border: 1px solid #bbb; padding: 6pt; }
"@ | Set-Content -LiteralPath $CssPath -Encoding UTF8
}

$pandoc = Get-Command pandoc -ErrorAction SilentlyContinue
if (-not $pandoc) {
    throw "Pandoc not found. Install Pandoc or convert Markdown to HTML another way, then run Chrome/Edge headless for PDF."
}

& $pandoc.Source $MarkdownPath -s --metadata "title=$Title" --css $CssPath --from markdown+raw_html --to html5 -o $HtmlPath
if ($LASTEXITCODE -ne 0) {
    throw "Pandoc failed with exit code $LASTEXITCODE"
}

$browserCandidates = @(
    "$env:ProgramFiles\Google\Chrome\Application\chrome.exe",
    "${env:ProgramFiles(x86)}\Google\Chrome\Application\chrome.exe",
    "$env:ProgramFiles\Microsoft\Edge\Application\msedge.exe",
    "${env:ProgramFiles(x86)}\Microsoft\Edge\Application\msedge.exe"
)
$browser = $browserCandidates | Where-Object { Test-Path -LiteralPath $_ } | Select-Object -First 1
if (-not $browser) {
    throw "Chrome or Edge not found for headless PDF rendering."
}

$htmlUri = (New-Object System.Uri($HtmlPath)).AbsoluteUri
& $browser --headless --disable-gpu --print-to-pdf="$PdfPath" $htmlUri
if ($LASTEXITCODE -ne 0) {
    throw "Browser PDF rendering failed with exit code $LASTEXITCODE"
}

Write-Host "HTML:"
Write-Host $HtmlPath
Write-Host "PDF:"
Write-Host $PdfPath
