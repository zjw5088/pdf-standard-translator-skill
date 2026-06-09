---
name: pdf-standard-translator
description: End-to-end workflow for translating technical PDF standards/specifications into a high-quality Chinese PDF. Use when the user gives a PDF or parsed Markdown and asks to install/configure MinerU Open API, parse PDFs to Markdown/JSON/HTML, translate Russian/technical standards accurately, preserve formulas/tables/numbering, audit formula rendering, convert translated Markdown to HTML, or generate a final formatted PDF.
---

# PDF Standard Translator

## Overview

Use this skill to run the full "PDF standard -> MinerU Markdown -> precise Chinese translation -> checked HTML -> final PDF" workflow. Optimize for technical accuracy, complete coverage, stable formula/table rendering, and a process that a non-technical user can repeat.

For translation quality, use the `baoyu-translate` skill in refined mode when available. For PDF rendering and visual verification, use the `pdf` skill when available.

## Workflow

1. **Prepare MinerU Open API**
   - Run `scripts/install_mineru_open_api.ps1` if `mineru-open-api` is missing.
   - If precision extraction is required and no token is configured, ask the user to run `mineru-open-api auth` or provide a token through the CLI prompt. Never print the token.
   - Use Precision Extract for final work. Flash Extract is only for quick previews because it may replace formulas/tables/images with placeholders.

2. **Parse the PDF**
   - Use `scripts/parse_with_mineru.ps1`.
   - For Russian or Cyrillic standards, default to `--language east_slavic`; retry `cyrillic` if OCR/text quality is poor.
   - Keep formula and table recognition enabled.
   - Output at least `md,json,html` for quality checks.

3. **Inspect the Parse Before Translation**
   - Open the generated Markdown and HTML.
   - Check the first pages, table-heavy pages, formula-heavy pages, and appendices.
   - Confirm heading order, section numbering, table cell alignment, formula capture, image references, and that no chunks are missing.
   - If selectable-text parsing is bad, rerun with OCR. If OCR is bad, try a page range and alternate language.

4. **Translate Precisely**
   - Use refined translation, not quick translation, for standards/specifications.
   - Preserve all section numbers, table numbers, figure numbers, appendix letters, list nesting, units, formulas, cross references, and normative wording.
   - Build a short glossary before translating long documents. Keep terms consistent throughout. For Russian standards, use literal/technical Chinese style, not storytelling style.
   - Translate every paragraph, table caption, note, footnote, bibliography entry, index entry, scanned ad/page text if present, and appendix text unless the user explicitly excludes it.
   - Save final translation as `translation.md` in a dedicated output directory.

5. **Normalize Formulas and Units for PDF Rendering**
   - Before generating PDF, run `scripts/audit_formula_rendering.py translation.md`.
   - Replace fragile raw TeX that Chrome/Pandoc may not render with stable HTML/Unicode when practical:
     - Inline variables: `<span class="formula">D<sub>y</sub></span>`
     - Units: `m³/h`, `m²`, `°C`, `%`
     - Display formulas: `<div class="display-formula">H<sub>κc</sub> = C<sub>ac</sub> · Щ<sub>c</sub>, (Е.1)</div>`
   - Do not leave raw `<eq>`, `$...$`, `\mathrm`, `\mathcal`, `\frac`, `\sqrt`, `_ {`, or `^{...}` in final Markdown unless a working math renderer is explicitly configured and visually verified.

6. **Generate HTML and PDF**
   - Use `scripts/build_translation_pdf.ps1` with `translation.md`.
   - Prefer Pandoc for Markdown -> HTML and Chrome/Edge headless for HTML -> PDF.
   - Use print CSS with stable table borders, page margins, formula styling, and `break-inside: avoid` for tables/figures.

7. **Final Quality Gate**
   - Run formula audit again on `translation.md` and generated HTML.
   - Extract text from the final PDF or visually render representative pages.
   - Verify:
     - No raw formula markers remain.
     - First table/formula page renders correctly.
     - Tables do not overflow or lose headers.
     - Page count and major sections match expectations.
     - Output files are copied or clearly named for the user.

## Common Commands

Install or verify the MinerU online API CLI:

```powershell
& "$env:USERPROFILE\.codex\skills\pdf-standard-translator\scripts\install_mineru_open_api.ps1"
```

Parse a Russian technical PDF:

```powershell
& "$env:USERPROFILE\.codex\skills\pdf-standard-translator\scripts\parse_with_mineru.ps1" `
  -InputPath "D:\standard translation\source.pdf" `
  -OutputDir "D:\standard translation\mineru_out" `
  -Language east_slavic `
  -Formats md,json,html
```

Audit formulas before PDF conversion:

```powershell
python "$env:USERPROFILE\.codex\skills\pdf-standard-translator\scripts\audit_formula_rendering.py" `
  "D:\standard translation\translation.md"
```

Build HTML and PDF:

```powershell
& "$env:USERPROFILE\.codex\skills\pdf-standard-translator\scripts\build_translation_pdf.ps1" `
  -MarkdownPath "D:\standard translation\translation.md" `
  -HtmlPath "D:\standard translation\translation.html" `
  -PdfPath "D:\standard translation\translation.pdf"
```

## References

- Read `references/mineru-open-api.md` when installing, authenticating, or choosing between Flash and Precision extraction.
- Read `references/translation-quality.md` before translating standards or fixing formula/table rendering.
