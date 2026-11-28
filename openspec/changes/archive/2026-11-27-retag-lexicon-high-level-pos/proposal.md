# Proposal

## Why

The Anki import correctly left mixed/topic decks as `pos: unspecified` (~321 cards), so worksheets and filters only see profile-typed nouns/verbs. Learners care about high-level parts of speech (noun, verb, modal verb, adjective, adverb, …), not Anki note types—so we need a separate, reviewable classification pass over `vocabulary.json`.

## What Changes

- Define a **high-level root POS taxonomy** (`noun`, `verb`, `adjective`, `adverb`, …) and require every lexeme to land in it when classification is confident.
- Represent **modal verbs as a verb subclass** (`pos: verb` + `verb-class:modal`), not a root POS.
- Treat Anki note type / source deck as **hints**, not the sole authority, for a post-import retag pass.
- Add an **idempotent Node retag tool** that updates `pos`, flat tags, and noun enrichment (article/gender/lemma/plural only when inferable—**never invent plurals**).
- Emit a **review report** of ambiguous/leftover entries for spot-checking; those may remain `unspecified` until resolved.
- After retag, noun worksheets (and app filters) can mean “all classified nouns,” not only noun-profile notes.
- Does **not** silently change the original Anki importer’s conservative first-pass rules; this is an explicit second pipeline.

## Capabilities

### New Capabilities
- `lexicon-pos-classification`: Offline classification/retag of lexicon entries into high-level parts of speech, with enrichment and an ambiguity report.

### Modified Capabilities
- `vocabulary-lexicon`: Allow (and describe) a post-import classification pass that may assign high-level POS from entry content; keep import-time mixed-deck behavior as the first pass only; document modal as verb subclass tagging.

## Impact

- Updates `GermanAppV2/vocabulary.json` (and tags) when the tool is run.
- New script under `tools/` (Node, preferred).
- Downstream: regenerate noun worksheets after retag; vocabulary viewer tag filter gains more `pos:*` coverage.
- Out of scope: LLM-only classification without a deterministic rules baseline; inventing missing plurals; redesigning Anki decks.
