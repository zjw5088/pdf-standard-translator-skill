# Translation and Rendering Quality

## Translation Standard

For technical standards, translate in a precise technical register:

- Preserve legal/normative force: "shall/should/may" equivalents must remain distinct.
- Preserve numbers, equations, units, tolerances, table values, references, and appendix labels exactly.
- Keep original section/table/figure numbering.
- Prefer established Chinese engineering terminology over loose paraphrase.
- Keep Russian abbreviations or symbols when they are normative identifiers, adding a Chinese explanation on first occurrence if helpful.

## Required Translation Passes

1. Analyze document type, field, terminology, structure, and high-risk sections.
2. Build a glossary for recurring terms and symbols.
3. Translate chunk by chunk while preserving Markdown structure.
4. Review against the source for omissions and terminology drift.
5. Polish only for clarity; do not soften, summarize, or invent.

## Formula Rendering Rules

PDF generation must not rely on unverified raw TeX. Prefer stable HTML/Unicode for simple engineering formulas:

- Use `<sub>` and `<sup>` for variables and exponents.
- Use Unicode units: `m³/h`, `m²`, `°C`.
- Use `·`, `×`, `√`, `≤`, `≥`, `±` where appropriate.
- Wrap inline formulas in `<span class="formula">...</span>`.
- Wrap display formulas in `<div class="display-formula">...</div>`.

Flag and fix these before final PDF:

```text
<eq>
$...$
\mathrm
\mathcal
\frac
\sqrt
_ {
^ {
{3}/h
```

## Table Rendering Rules

- Keep table headers translated but preserve symbols and units.
- Use HTML tables when Markdown pipe tables are too fragile.
- Avoid text wrapping that separates a variable from its unit.
- In CSS, use collapsed borders, small but readable font, and `break-inside: avoid` for tables where possible.

## Final PDF Checks

At minimum, visually inspect:

- Cover/title page.
- First table page.
- First formula page.
- Appendix formula page.
- Bibliography or index page.

The final answer to the user should state the output PDF path, whether formula audit passed, and any remaining uncertainty.
