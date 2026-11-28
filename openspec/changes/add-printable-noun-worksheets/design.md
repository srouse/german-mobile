# Design

## Context

See proposal.md for motivation. The iOS app already loads `GermanAppV2/vocabulary.json` (~183 `pos: noun` entries with structured `noun.article`, `noun.gender`, `noun.lemma`, `noun.plural`, optional plural-only usage). No worksheet tooling exists yet. Printables are intentionally offline and separate from SwiftUI.

## Goals / Non-Goals

**Goals:**
- Reproducible generator: lexicon JSON → HTML (print CSS) under `worksheets/`.
- First product: noun gender/plural practice + answer key, same sort order.
- Dense multi-column Letter/A4 layout aimed at one practice page for ~180–200 nouns.
- Simple to re-run after lexicon updates.

**Non-Goals:**
- In-app rendering or sharing from the phone.
- Pixel-perfect proprietary PDF libraries unless HTML print proves insufficient.
- Other worksheet kinds in this change (verbs, cloze sentences, etc.).
- Editing the lexicon schema.

## Decisions

### 1. HTML + print CSS over hand-maintained Word/Pages docs
**Choice:** Generate static HTML with `@page` / column CSS; user prints or “Save as PDF” from the browser.  
**Why:** Diffable, scriptable, no paid tooling, good enough for underline blanks.  
**Alternatives:** reportlab/PDFKit (more code); Markdown (weak column control); checked-in binary `.docx` (painful to regenerate).

### 2. Folder layout
**Choice:**
- `worksheets/` — committed or regenerable outputs (`nouns-gender-plural.html`, `nouns-gender-plural-answers.html`) plus a short README on how to print.
- `tools/worksheets/generate_noun_sheets.mjs` — Node script (stdlib only) that reads `GermanAppV2/vocabulary.json` and writes the HTML files.  
**Why:** Matches the user’s “worksheets folder” ask; Node is preferred over Python for this repo; keeps generators next to other `tools/`.

### 3. Row format
**Choice:** Practice: `____  lemma  ________________` (article blank + lemma + plural blank). Answer: `der  Tag  die Tage` (article + lemma + plural), with a small “plural only” marker when `noun.usage` / details say so. Sort alphabetically by lemma (German locale-aware if easy, else default case-insensitive).  
**Why:** Matches “underline before and after” for gender/article and plural self-test.

### 4. One-page packing
**Choice:** CSS multi-column (e.g. 3 columns), tight margins, ~8–9pt body; measure mentally against ~183 rows. If a dry-run shows overflow at a minimum readable size, allow page 2 rather than unreadable type.  
**Why:** User wants one page; physics may force a second—prefer readable over false “one page” claims.

### 5. No Swift involvement
**Choice:** Plain Node (`.mjs` with `fs` + `JSON.parse` + template strings, no npm deps) so apply doesn’t require Xcode.  
**Why:** Worksheets are not a mobile feature; Node matches maintainer familiarity.

## Risks / Trade-offs

- [~183 nouns vs one page] → Mitigation: dense columns; document “best effort one page”; spill only if needed.
- [Browser print quirks] → Mitigation: keep CSS simple; smoke-print once in Safari/Chrome during apply.
- [Lemma vs display mismatch] → Mitigation: always use structured `noun.*` fields, not free-text `german.display` parsing.
- [Stale HTML if lexicon changes] → Mitigation: README says re-run generator; optional note in worksheet footer with generation timestamp.

## Migration Plan

- Add generator + initial HTML outputs; no app migration.
- Rollback: delete `worksheets/` outputs and the generator script.

## Open Questions

- Prefer US Letter vs A4 as the default `@page` size (default: Letter; easy CSS tweak later).
