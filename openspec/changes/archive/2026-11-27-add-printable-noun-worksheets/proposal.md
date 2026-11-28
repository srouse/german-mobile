# Proposal

## Why

Paper practice still beats the phone for gender/plural drills. The lexicon already has structured noun gender, article, lemma, and plural (~183 nouns); we need a small offline worksheet pipeline that turns that data into printable practice + answer sheets without touching the iOS app.

## What Changes

- Add a repo `worksheets/` area for generated printables and a small generator that reads `GermanAppV2/vocabulary.json`.
- First worksheet pair: **noun gender + plural** — practice sheet with blanks before (article/gender) and after (plural) each lemma; matching **answer key** with the filled forms.
- Layout targets a dense US Letter (or A4) multi-column page so all current nouns fit on one practice page when possible; spill to a second page only if type would become unreadably small.
- No iOS/UI changes; worksheets are opened in a browser and printed (or saved as PDF via the system print dialog).

## Capabilities

### New Capabilities
- `printable-worksheets`: Offline generation of print-ready practice and answer sheets from the vocabulary lexicon, starting with noun gender/plural.

### Modified Capabilities
- (none — lexicon data is consumed as-is; no requirement changes to `vocabulary-lexicon`)

## Impact

- New `worksheets/` outputs and a Node generator at `tools/worksheets/generate_noun_sheets.mjs`.
- Depends on existing `vocabulary.json` noun profiles (`noun.article`, `noun.lemma`, `noun.plural`, `noun.gender`).
- Out of scope for this change: in-app worksheet UI, other worksheet types (verbs, sentences), cloud sync, or redesigning the lexicon schema.
