# Proposal

## Why

The bundled lexicon has at most one optional Anki example per entry (about half of entries have none), so translation and listening practice cannot reliably draw natural German–English sentences for a given word or grammar focus. We need a durable, filterable sentence corpus built from the study vocabulary so the app can mine bilingual examples by lemma and by category (tense, mood, conjunction type, complexity) without generating sentences on the fly.

## What Changes

- Add a versioned **example-sentence repository** (JSON) separate from `vocabulary.json`, with German + English pairs, grammar/complexity category tags, and links to lexicon entry ids.
- Define a fixed **category taxonomy** covering complexity tiers, tenses/moods (present, past, future, imperative, modal, hypothetical, passive), and conjunction patterns (coordinating and subordinating), so callers can request e.g. “future tense”, “passive”, or “subordinate conjunction” sets.
- Produce **dense coverage for content vocabulary**—especially every noun and verb—targeting **12–16 examples per target lemma** with depth by category (present/past/future, passive, plus other foci), not paraphrase padding.
- Add offline **generate / validate / update tooling** so the corpus can be rebuilt or extended when the lexicon grows, without changing Anki import fidelity.
- Teach the app to **load the repository and query** by category and/or linked lexicon entry for later translation and listening features (reuse existing on-device German TTS for listening; no scoring in this change).

## Capabilities

### New Capabilities
- `example-sentence-repository`: Versioned bilingual sentence corpus linked to lexicon entries, categorized for filtering, with load/query behavior and tooling to create and update the document.

### Modified Capabilities
- (none) — Anki-sourced `examples` on lexicon entries stay as-is; this corpus does not replace or rewrite `vocabulary-lexicon` import rules. Listening continues to use existing `on-device-speech` TTS with no new speech requirements.

## Impact

- New bundled JSON asset (order of ~6k–8k lemma links given ~173 verbs + ~331 nouns × 12–16; roughly 1.5–2.5 MB).
- New Swift models/store (or extension of load path) for the sentence document; query helpers for category and lexicon-id filters.
- New tools under `tools/` for generation, validation, coverage reports, and incremental updates.
- Downstream: translation (DE↔EN) and listening UIs can consume the repository later; those exercise screens and any scoring are out of scope here.
