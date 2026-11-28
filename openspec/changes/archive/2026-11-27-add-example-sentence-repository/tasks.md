# Tasks

## 1. Schema and bundle scaffold

- [x] 1.1 Add `GermanAppV2/example-sentences.json` with `schemaVersion: 1` and an empty `sentences` array, and confirm the file is included in the app target resources beside `vocabulary.json`
- [x] 1.2 Document the closed category taxonomy (`simple`/`compound`/`complex`, tense/mood tags, conjunction tags) in `tools/example-sentences/README.md` and verify the listed tags match design.md Decision 3

## 2. Swift models, load, and filters

- [x] 2.1 Add Codable models for the example-sentence document and sentence records (`id`, `de`, `en`, `categories`, `lexiconEntryIds`) and verify decode succeeds for the scaffold JSON
- [x] 2.2 Add an `ExampleSentenceStore` (or equivalent) that loads the bundled document, exposes success/failure state and sentence count, and verify a missing/invalid file reports failure without crashing
- [x] 2.3 Implement filter helpers for category tag, lexicon entry id, and combined filters, and verify unit tests cover each filter scenario from the spec
- [x] 2.4 Wire store construction so the app can obtain a loaded repository at launch (without changing lexicon load behavior), and verify lexicon entry count display still works when both assets load

## 3. Validation and coverage tooling

- [x] 3.1 Add `tools/example-sentences/validate.mjs` that checks schema version, unique ids, non-empty `de`/`en`, taxonomy membership, at most one complexity tag, and lexicon id existence against `vocabulary.json`, and verify it exits non-zero on a deliberately invalid fixture
- [x] 3.2 Add `tools/example-sentences/coverage.mjs` that reports noun/verb linked counts (12–16 bounds), missing core foci (`present`/`past`/`future`), and grammar-focus variety (≥5), writing `tools/reports/example-sentence-coverage.json`, and verify an empty corpus lists all nouns/verbs as under-covered
- [x] 3.3 Add merge helper that upserts candidate sentences by stable id into the working JSON without wiping unrelated rows, and verify a second merge for one verb leaves other sentences intact

## 4. Corpus generation for nouns and verbs

- [x] 4.1 Generate and merge example batches for all `pos === "verb"` entries (12–16 linked sentences each, including `present`/`past`/`future`/`passive` and ≥5 grammar-focus tags per set), run validate + coverage, and verify the coverage report shows zero under-covered, zero over-covered, and zero missing-core-foci verbs
- [x] 4.2 Generate and merge example batches for all `pos === "noun"` entries with the same coverage rules, run validate + coverage, and verify the coverage report shows zero under-covered, zero over-covered, and zero missing-core-foci nouns
- [x] 4.3 Spot-check a sample of sentences (including a separable/modal verb and a plural-only noun) for plain-text DE/EN quality and correct links/tags, and verify any fixes re-pass validate

## 5. Integration check

- [x] 5.1 Confirm the published `example-sentences.json` loads in the app store and that filtering by `future` and by a known verb lexicon id returns only matching rows
- [x] 5.2 Confirm the repository records contain no scheduling/score fields and that `vocabulary.json` Anki `examples` were not rewritten by generation

## Workflow follow-up

- Archive the change after review when ready (`/opsx-archive` or equivalent).
- Follow-up changes can add translation (DE↔EN) and listening exercise UIs on top of this repository.
