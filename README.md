# PDF Standard Translator Skill

[中文说明](README.zh-CN.md)

A Codex skill for turning technical PDF standards into accurate translated Chinese PDFs.

It covers the full workflow:

1. Install and verify MinerU Open API CLI.
2. Authenticate with a personal MinerU API token.
3. Parse PDF files to Markdown/JSON/HTML.
4. Translate technical standards precisely.
5. Audit formulas, tables, units, and raw TeX before rendering.
6. Build HTML and final PDF with Pandoc and Chrome/Edge.

## Install

Copy the skill folder into your Codex skills directory:

```powershell
Copy-Item -Recurse ".\pdf-standard-translator" "$env:USERPROFILE\.codex\skills\"
```

Restart Codex, then invoke:

```text
Use $pdf-standard-translator to parse this PDF with MinerU, translate it accurately, and generate a formatted PDF.
```

## Requirements

- Windows PowerShell
- Python
- Pandoc
- Chrome or Edge
- MinerU Open API CLI
- A personal MinerU API token for precision extraction

Install MinerU Open API CLI:

```powershell
irm https://cdn-mineru.openxlab.org.cn/open-api-cli/install.ps1 | iex
```

Authenticate:

```powershell
& "$env:USERPROFILE\.mineru\bin\mineru-open-api.exe" auth
```

This repository does not include any API token or user config.

## Typical Workflow

Parse a Russian technical PDF:

```powershell
& "$env:USERPROFILE\.codex\skills\pdf-standard-translator\scripts\parse_with_mineru.ps1" `
  -InputPath "D:\work\source.pdf" `
  -OutputDir "D:\work\mineru_out" `
  -Language east_slavic `
  -Formats md,json,html
```

Audit formulas before PDF generation:

```powershell
python "$env:USERPROFILE\.codex\skills\pdf-standard-translator\scripts\audit_formula_rendering.py" `
  "D:\work\translation.md"
```

Build HTML and PDF:

```powershell
& "$env:USERPROFILE\.codex\skills\pdf-standard-translator\scripts\build_translation_pdf.ps1" `
  -MarkdownPath "D:\work\translation.md" `
  -HtmlPath "D:\work\translation.html" `
  -PdfPath "D:\work\translation.pdf"
```

## Quality Notes

For final work, use MinerU Precision Extract rather than Flash Extract. Flash Extract is useful for previews, but it may replace images, formulas, and tables with placeholders.

Before delivering a PDF, visually inspect representative pages:

- Title/cover page
- First table-heavy page
- First formula-heavy page
- Appendix formula page
- Bibliography or index page

The final Markdown and HTML should pass the formula audit without raw `<eq>`, `$...$`, `\frac`, `\sqrt`, or malformed unit exponents.
