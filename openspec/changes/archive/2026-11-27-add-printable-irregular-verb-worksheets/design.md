# Design

## Context

See proposal.md for motivation. Noun worksheets already ship via `tools/worksheets/generate_noun_sheets.mjs`, `worksheets/nouns-gender-plural/{practice,answers}.html`, and `tools/worksheets/serve.mjs`. The lexicon has **53** entries with `verb.verbClass == "irregular"`; all 53 include `german.display` (infinitive), `verb.present` as three singular strings (often including the pronoun), and `verb.participle` (Partizip II). Plural present is not stored on these profiles.

## Goals / Non-Goals

**Goals:**
- Generator: lexicon → practice + answer HTML for the top 40 irregulars.
- Same order on practice and answer sheets (aligned like the noun pair).
- Printable, no ellipsis truncation; fit ~40 rows on one Letter page when practical.
- Discoverable via existing worksheets index/README.

**Non-Goals:**
- Plural present, past simple, or full paradigm tables.
- Changing lexicon schema or inventing conjugations.
- iOS UI; merging into the noun generator as a single CLI (separate script is fine).
- Replacing Anki as the upstream source of conjugations.

## Decisions

### 1. Reuse HTML + print CSS pattern from noun sheets
**Choice:** Static HTML with `@page` Letter, table or grid rows, browser print / Save as PDF.  
**Why:** Already proven in-repo; no new tooling.  
**Alternatives:** PDF libraries (heavier); Word templates (hard to regenerate).

### 2. Separate generator script, parallel folder
**Choice:**
- `tools/worksheets/generate_irregular_verb_sheets.mjs`
- `worksheets/irregular-verbs-singular-participle/practice.html` + `answers.html`  
**Why:** Keeps noun generator stable; serve.mjs already indexes any worksheet subfolder with those filenames.  
**Alternatives:** One mega-generator with flags (fine later; not needed now).

### 3. “Top 40” = first 40 complete irregulars in lexicon order
**Choice:** Filter `verb.verbClass === "irregular"` with infinitive + ≥3 present forms + participle; take the first 40 in `entries` array order (currently starts `sein`, `haben`, `werden`, … — curriculum-front verbs).  
**Why:** Deterministic, matches how the deck was authored; no external frequency list in-repo.  
**Alternatives:** Hand-curated allowlist file; frequency ranking (deferred unless user supplies a list).

### 4. Row / column layout
**Choice:** Columns: **Infinitiv** (shown) | **ich** | **du** | **er/sie/es** | **Partizip II**. Practice: underlines/blanks in the last four columns. Answers: filled forms in the same grid so keys line up with practice.  
**Why:** Matches the requested singular-only drill; headers make person clear.  
**Form text:** Strip leading `ich ` / `du ` / `er/sie/es ` from lexicon `present[]` when placing under those headers so cells are `bin` / `sehe fern`, not duplicated pronouns. Partizip II uses `verb.participle` as-is. Do **not** use ellipsis/`max-width` truncation.

### 5. No Swift / no npm deps
**Choice:** Node `.mjs` + `fs` / `JSON.parse` only, same as noun sheets.

## Risks / Trade-offs

- [“Top 40” ≠ someone’s preferred frequency list] → Mitigation: document lexicon-order rule in README; easy to swap to an allowlist later.
- [Wide five-column rows vs one page] → Mitigation: compact type, tight margins; prefer readable over forced single page if needed.
- [Pronoun-stripping edge cases] → Mitigation: only strip the three known prefixes; leave remainder intact (covers separable `sehe fern`).
- [Capability not yet in main `openspec/specs/`] → Mitigation: delta targets `printable-worksheets` introduced by the noun-worksheet change; archive order should land noun sheets first or merge both deltas thoughtfully.

## Migration Plan

- Add generator + HTML outputs; update `worksheets/README.md` with regenerate command.
- Rollback: delete the new folder/script and README section.

## Open Questions

- None blocking; Letter remains the default `@page` size consistent with noun sheets.
