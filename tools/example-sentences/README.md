# Example sentence repository

Offline tools and taxonomy for `GermanAppV2/example-sentences.json`.

## Category taxonomy

Closed tag set. Each sentence may include multiple tags, but **at most one** complexity tag.

### Complexity (pick ≤1)

| Tag | Meaning |
| --- | --- |
| `simple` | One independent clause (optional single prepositional phrase) |
| `compound` | Coordinating clause join |
| `complex` | Subordinate-clause structure |

### Tense / mood

| Tag | Meaning |
| --- | --- |
| `present` | Present-tense teaching focus |
| `past` | Präteritum or Perfekt (not split in v1) |
| `future` | werden-future (or clear futurish periphrasis) |
| `imperative` | Imperative mood |
| `modal` | Modal construction is the teaching focus |
| `hypothetical` | Konjunktiv II / irrealis (may be `simple` or `complex`) |
| `passive` | Vorgangspassiv (*werden* + participle); may co-tag with tense |

### Conjunction

| Tag | Meaning |
| --- | --- |
| `coordinating-conjunction` | Coordinating conjunction focus |
| `subordinating-conjunction` | Subordinating conjunction focus |

Conjunction tags may co-occur with tense/mood tags when both are teaching foci.

## Coverage (nouns & verbs)

- **12–16** linked sentences per noun/verb lexicon entry
- Must include **`present`**, **`past`**, and **`future`**
- At least **5** distinct tense/mood/conjunction tags across the set (including `passive` where generated)
- Prefer distinct grammar slots over near-duplicate paraphrases

## Commands (from repo root)

```bash
node tools/example-sentences/validate.mjs
node tools/example-sentences/coverage.mjs
node tools/example-sentences/merge.mjs path/to/candidates.json
node tools/example-sentences/generate.mjs          # verbs + nouns
node tools/example-sentences/generate.mjs --pos verb
node tools/example-sentences/generate.mjs --pos noun
node tools/example-sentences/filter_check.mjs      # filter semantics smoke
```

`validate` checks schema, unique ids, non-empty `de`/`en`, taxonomy, one complexity tag max, and lexicon id existence.

`coverage` writes `tools/reports/example-sentence-coverage.json`.

`merge` upserts candidates by `id` into `GermanAppV2/example-sentences.json` without wiping unrelated rows.
