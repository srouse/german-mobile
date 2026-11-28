# Proposal

## Why

Paper drills for irregular present singular + Partizip II are the next worksheet after noun gender/plural. The lexicon already stores structured conjugations for 53 irregular verbs; we need a printable practice + aligned answer key for the top 40 without touching the iOS app.

## What Changes

- Add a second worksheet pair under `worksheets/`: **irregular verbs — singular present + Partizip II** (practice blanks + matching answer key).
- Add a Node generator that selects the top 40 irregular verb entries from `GermanAppV2/vocabulary.json` and emits print-ready HTML in the same folder/index pattern as the noun sheets.
- Reuse the existing worksheets preview server and README conventions so the new sheets appear alongside nouns.
- No iOS/UI changes; no lexicon schema changes.

## Capabilities

### New Capabilities
- (none)

### Modified Capabilities
- `printable-worksheets`: Extend offline worksheet generation to include a top-40 irregular-verb conjugation practice sheet and a matching answer key (infinitive shown; 1st/2nd/3rd singular present and Partizip II as write-in fields). Capability was introduced in `add-printable-noun-worksheets` and is not yet archived into main specs.

## Impact

- New generator `tools/worksheets/generate_irregular_verb_sheets.mjs` and outputs under `worksheets/irregular-verbs-singular-participle/` (practice + answers).
- Depends on existing lexicon `verb.verbClass == irregular`, `german.display` (infinitive), `verb.present` (three singular forms), and `verb.participle`.
- Docs: `worksheets/README.md` (and optionally root README) gain regenerate/preview notes for the new sheet.
- Out of scope: plural present forms, full paradigms, modal-only sheets, in-app worksheet UI, inventing conjugations not in the lexicon.
