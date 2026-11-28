# Design

## Context

See proposal.md — Why. Today `GermanAppV2/vocabulary.json` (~1,026 entries; ~173 verbs, ~331 nouns) stores at most one Anki `examples[{de,en}]` pair per entry with no grammar categories. `LexiconStore` / `VocabularyModels` load that document only. On-device German TTS already exists for listening playback of arbitrary German strings. Volume for 12–16 sentences per noun/verb is roughly 6,000–8,000 lemma links (~1.5–2.5 MB), so the corpus must be a separate versioned asset with offline tooling rather than hand-edited fields on lexicon entries.

## Goals / Non-Goals

**Goals:**
- Separate bundled JSON sentence document + Swift load/query surface.
- Fixed category taxonomy and validation against lexicon ids.
- Node tooling (aligned with worksheets/retag) to generate, merge, validate, and report coverage.
- Publish a first corpus meeting noun/verb 12–16 coverage with core tense depth, passive, and category variety.

**Non-Goals:**
- Translation/listening exercise UI, scoring, or SRS fields.
- Replacing or rewriting Anki `examples` on lexicon entries.
- Pre-recorded audio assets (use existing TTS).
- Guaranteeing every taxonomy tag on every lemma (core floor is present/past/future; variety rule is ≥5 grammar foci per lemma set).
- Full coverage for adjectives, adverbs, prepositions, etc. in this change (optional extras allowed).
- Padding coverage with near-duplicate paraphrases of the same grammar slot.

## Decisions

### 1. Separate document, not inflated lexicon examples
**Choice:** Bundle `GermanAppV2/example-sentences.json` (name flexible) beside `vocabulary.json`, with its own `schemaVersion` and `sentences[]`.  
**Why:** Keeps Anki import/retag stable; supports many-to-many links (one sentence → several entry ids) and category tags without bloating every lexeme.  
**Alternatives:** Embed arrays on each lexicon entry (rejected — hard to share multi-word sentences, muddies import); SQLite (rejected — overkill for a static bundle).

### 2. Record shape
**Choice:** Each sentence roughly:
```json
{
  "id": "uuid-or-stable-slug",
  "de": "…",
  "en": "…",
  "categories": ["simple", "present"],
  "lexiconEntryIds": ["…"]
}
```
Document root: `{ "schemaVersion": 1, "sentences": [ … ] }`. Optional `source` metadata (generator version / notes) allowed but not required by specs.  
**Why:** Mirrors lexicon bilingual plain-text style; filterable without reparsing prose.  
**Alternatives:** Nested `{ text: { de, en } }` (heavier); free-form tag strings (rejected — taxonomy must be closed).

### 3. Category taxonomy (published set)
**Choice:** Closed tag set, multi-select except complexity (at most one of the three complexity tags):

| Group | Tags |
| --- | --- |
| Complexity | `simple`, `compound`, `complex` |
| Tense / mood | `present`, `past`, `future`, `imperative`, `modal`, `hypothetical`, `passive` |
| Conjunction | `coordinating-conjunction`, `subordinating-conjunction` |

Notes:
- `past` covers Präteritum/Perfekt practice without splitting auxiliaries in v1.
- `future` covers werden-future (and clear futurish periphrasis if needed).
- `modal` marks sentences whose teaching focus is a modal construction.
- `hypothetical` covers Konjunktiv II / irrealis practice.
- `passive` covers Vorgangspassiv (*werden* + participle); may co-tag with tense (e.g. `present`).
- Conjunction tags may co-occur with tense/mood tags when both are teaching foci.

**Why:** Matches the requested filter axes without exploding into every textbook label.  
**Alternatives:** Separate fields for tense vs mood (cleaner but more schema); open-ended tags (rejected — breaks reliable filters).

### 4. Coverage strategy
**Choice:** Primary targets = `pos === "noun"` and `pos === "verb"`. Aim **12–16** linked sentences per id. Enforce depth for exercise filters: at least one `present`, one `past`, and one `future` in each lemma’s set, plus ≥5 distinct tense/mood/conjunction tags overall (fill remaining slots with `imperative` / `modal` / `hypothetical` / `passive` / conjunction foci and extra distinct contexts—not paraphrases of the same slot). Prefer reusing a sentence across multiple linked ids when natural (e.g. noun + verb in one simple sentence) to reduce total unique rows while still counting toward each lemma’s coverage.  
**Why:** Exercise mining needs enough items per filter (e.g. “future for this verb” or “passive”) without ballooning into a full tag matrix or noisy clones.  
**Alternatives:** 5–10 with ≥3 foci (rejected — too thin for drills); exactly one sentence per category per lemma (rejected — combinatorial explosion); flat 20 paraphrases (rejected — noise).

### 5. Generation and update tooling
**Choice:** Node tools under `tools/example-sentences/`:
1. `validate` — schema, unique ids, non-empty de/en, taxonomy, lexicon id existence, complexity-tag cardinality.
2. `coverage` — per noun/verb linked counts + variety; write `tools/reports/example-sentence-coverage.json`.
3. `generate` / `merge` — produce candidate batches keyed by lexicon entry (deterministic ids preferred: hash of de+primary entry id), merge into working JSON, then validate before publishing into the app bundle.

Generation may be LLM-assisted offline or templated; published output MUST pass validate. Prefer incremental merge so regenerating one verb does not wipe the corpus.  
**Why:** Same language as retag/worksheets; audit via reports.  
**Alternatives:** Python-only (split stack); generate inside the iOS app (rejected — huge bundle build, no review).

### 6. App load and query
**Choice:** `ExampleSentenceStore` (name flexible) parallel to `LexiconStore`: decode schemaVersion 1, expose `sentences`, `count`, and filter helpers `byCategory(_:)`, `byLexiconEntryId(_:)`, and combined. No home-screen count requirement beyond successful load for callers (lexicon can keep showing lexicon count).  
**Why:** Specs require load + filter; UI exercises come later.  
**Alternatives:** Fold into `LexiconStore` (tighter coupling); lazy load on first filter only (acceptable optimization later).

### 7. Listening path
**Choice:** No new speech APIs; consumers pass `sentence.de` to existing German TTS.  
**Why:** Specs omit speech changes; on-device speech already speaks arbitrary German.

## Risks / Trade-offs

- [LLM/template quality errors] → Mitigation: validate + spot-check report; reject blank/duplicate de strings; human review list for odd lemmas (separable verbs, plural-only nouns).
- [Corpus size / bundle weight] → Mitigation: cross-link sentences; cap 16 per lemma; plain text only.
- [Near-duplicate noise] → Mitigation: coverage prefers distinct grammar slots/contexts; spot-check rejects paraphrase padding.
- [Tag ambiguity (past vs perfect, future vs present+adverb)] → Mitigation: document tag intent in tooling README; keep v1 coarse.
- [Lexicon retag/id churn] → Mitigation: validate against current `vocabulary.json` before publish; coverage report flags orphans.
- [Under-coverage for rare/abstract words] → Mitigation: allow slightly generic but grammatical sentences; report leftovers instead of inventing fake morphology.

## Migration Plan

1. Add schema + empty/minimal JSON + Swift models/store + filters.
2. Land validate/coverage tools; run against empty corpus to baseline under-covered nouns/verbs.
3. Generate/merge in batches (verbs, then nouns); validate after each batch.
4. Bundle the published JSON; confirm app load + filter smoke checks.
5. Archive after specs sync; later changes can add exercise UIs on top.

## Open Questions

- Whether `past` should later split into `preterite` / `perfect` without breaking v1 clients (default: keep coarse `past` until a schema bump).
- Whether a minimal debug list UI is worth adding in apply for manual inspection (default: store + unit/filter tests only unless apply discovers a need).
