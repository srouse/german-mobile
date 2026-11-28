# Tasks

## 1. Generator scaffolding

- [x] 1.1 Add `tools/worksheets/generate_noun_sheets.mjs` that loads `GermanAppV2/vocabulary.json` and filters `pos == noun` entries with a `noun.lemma`, and verify it prints a count matching the lexicon (~180+)
- [x] 1.2 Create `worksheets/` with a short README describing how to run the Node generator and print/Save as PDF from the browser, and verify the README paths match the script

## 2. Practice and answer HTML

- [x] 2.1 Emit `worksheets/nouns-gender-plural.html` with multi-column print CSS and rows `blank + lemma + blank` in stable lemma-sorted order, and verify a browser open shows all noun lemmas without answer article/plural filled in
- [x] 2.2 Emit `worksheets/nouns-gender-plural-answers.html` with the same order and filled article + plural (plural-only marked when present), and verify it matches practice order for a sample of nouns
- [x] 2.3 Tune dense Letter `@page` layout aiming for one practice page at readable size (allow page 2 only if needed), and verify a print preview of the practice sheet for overflow vs readability

## 3. Regeneration check

- [x] 3.1 Re-run the generator and verify both HTML files are overwritten cleanly and still open/print

## Workflow follow-up

- Archive the change after review with `/opsx-archive`.
