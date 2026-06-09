# MinerU Open API Notes

## Tool Choice

Use `mineru-open-api extract` for final translation work. It requires authentication but preserves assets and supports Markdown/JSON/HTML and formula/table recognition.

Use `mineru-open-api flash-extract` only for quick previews. It is no-auth and small-file friendly, but it may replace images, tables, and formulas with placeholders, so it is not acceptable as the sole source for a final translated standard.

## Installation

Windows PowerShell installer:

```powershell
irm https://cdn-mineru.openxlab.org.cn/open-api-cli/install.ps1 | iex
```

Typical executable path:

```text
C:\Users\<user>\.mineru\bin\mineru-open-api.exe
```

If PATH has not refreshed, call the executable by absolute path.

## Authentication

Run:

```powershell
mineru-open-api auth
```

or:

```powershell
& "C:\Users\<user>\.mineru\bin\mineru-open-api.exe" auth
```

Do not print or persist API tokens in project files. A successful auth creates:

```text
C:\Users\<user>\.mineru\config.yaml
```

## Precision Extraction Defaults

For Russian standards:

```powershell
mineru-open-api extract "source.pdf" -o "mineru_out" -f md,json,html --language east_slavic --formula --table --timeout 1800
```

Useful options:

- `--language east_slavic`: Russian-oriented OCR/language handling.
- `--language cyrillic`: fallback if `east_slavic` performs poorly.
- `--pages 1-10,15`: parse a sample or debug range.
- `--ocr`: force OCR for scanned or garbled PDFs.
- `--model vlm`: try when layout/formulas are poor and token budget/time allow.
- `--model pipeline`: try when VLM output is unstable or slower than needed.

## Parse Acceptance Criteria

Do not continue to final translation until these are checked:

- Major section headings and numbering are present.
- Tables are not collapsed into random line breaks.
- Formula blocks are captured near the correct surrounding text.
- Image references point to existing assets when images are needed.
- Appendices and bibliography/index sections are present.
- First 3-5 pages, a table-heavy page, and a formula-heavy page are manually inspected.
