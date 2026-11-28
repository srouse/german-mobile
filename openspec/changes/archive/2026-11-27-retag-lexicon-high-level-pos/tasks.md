# Tasks

## 1. Retag tool

- [x] 1.1 Add `tools/retag_lexicon_pos.mjs` that loads `GermanAppV2/vocabulary.json`, applies precedence rules (preserve profiles; modal list; classify unspecified article-nouns; refresh `pos:` tags), and verify a dry-run/console summary prints before/after POS counts
- [x] 1.2 Implement safe noun enrichment (article/gender/lemma from display; never invent plural) and verify a sample like `die Minute` gains noun fields without a guessed plural when none exists
- [x] 1.3 Write `tools/reports/lexicon-pos-review.json` (or equivalent) listing remaining `unspecified` / low-confidence entries with id + German text, and verify the file is non-empty if leftovers exist

## 2. Apply to lexicon

- [x] 2.1 Run the tool for real against `GermanAppV2/vocabulary.json`, re-run once to confirm idempotence, and verify noun count rises above the prior ~183 profile-only set
- [x] 2.2 Spot-check the review report for obvious misclassifications and note any manual follow-ups in the report or README snippet

## 3. Downstream refresh

- [x] 3.1 Document the retag command in the root `README.md` commands list and verify the documented command runs
- [x] 3.2 Regenerate noun worksheets with `node tools/worksheets/generate_noun_sheets.mjs` and verify the practice sheet noun count matches classified nouns with lemmas

## Workflow follow-up

- Archive with `/opsx-archive` after review; sync `vocabulary-lexicon` main specs on archive.
