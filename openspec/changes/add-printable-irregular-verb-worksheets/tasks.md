# Tasks

## 1. Generator scaffolding

- [x] 1.1 Add `tools/worksheets/generate_irregular_verb_sheets.mjs` that loads `GermanAppV2/vocabulary.json`, selects the first 40 complete irregular verbs (infinitive + ≥3 present + participle), and verify it prints a selection count of 40 with `sein` first
- [x] 1.2 Document the regenerate command and top-40 lexicon-order rule in `worksheets/README.md` (and root README if it lists worksheet CLIs), and verify the documented command path matches the script

## 2. Practice and answer HTML

- [x] 2.1 Emit `worksheets/irregular-verbs-singular-participle/practice.html` with columns Infinitiv | ich | du | er/sie/es | Partizip II, infinitive filled and four blanks per row, no plural columns, no ellipsis truncation, and verify a browser open shows exactly 40 rows without conjugation answers filled in
- [x] 2.2 Emit matching `answers.html` in the same order with pronoun prefixes stripped from present cells and Partizip II filled, and verify order matches practice for the first/last rows and a separable example such as `fernsehen` keeps forms like `sehe fern`
- [x] 2.3 Tune dense Letter `@page` layout for forty five-column rows aiming for one readable page, and verify print preview does not clip or ellipsize cell text

## 3. Preview index check

- [x] 3.1 Re-run the generator and verify both HTML files overwrite cleanly and `node tools/worksheets/serve.mjs` lists the new worksheet folder with practice and answer links

## Workflow follow-up

- Archive the change after review with `/opsx-archive` (prefer archiving `add-printable-noun-worksheets` first so `printable-worksheets` lands in main specs before this delta).
