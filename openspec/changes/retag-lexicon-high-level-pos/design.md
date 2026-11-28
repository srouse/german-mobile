# Design

## Context

See proposal.md. Import (`tools/import_anki_vocabulary.py`) already produces `GermanAppV2/vocabulary.json` with profile POS and many `unspecified` mixed-deck terms. Worksheets filter `pos === "noun"` (~183). ~148 unspecified displays look like `der/die/das + lemma`. User wants high-level POS as the product surface, not Anki fidelity.

## Goals / Non-Goals

**Goals:**
- Deterministic Node retag tool + review report.
- Root taxonomy: `noun`, `verb`, `adjective`, `adverb`, `numeral`, `preposition`, `conjunction`, `interrogative`, `sentence`, `paradigm`; leftovers `unspecified`.
- Modals are **not** a root POS: `pos: verb` plus `verb.class` / flat `verb-class:modal`.
- Safe noun enrichment; no invented plurals.
- Idempotent; preserve entry ids; do not demote profile POS.

**Non-Goals:**
- Replacing the Anki importer’s conservative first pass.
- LLM-as-sole-classifier (optional later assist only).
- Guaranteeing 0 unspecified without human review.
- Changing worksheet layout in this change (regenerate after retag is enough).

## Decisions

### 1. Separate tool, not silent importer rewrite
**Choice:** `tools/retag_lexicon_pos.mjs` (name flexible) reads/writes vocabulary.json and writes `tools/reports/lexicon-pos-review.json` (or `.md`).  
**Why:** Keeps import reproducible from `.apkg`; classification is an explicit, re-runnable step.  
**Alternatives:** Bake guesses into import (harder to audit; fights current specs).

### 2. Modal verbs are a verb subclass, not root POS
**Choice:** Keep `pos: verb`; ensure `verb.verbClass` (or equivalent) is `modal` and flat tag `verb-class:modal` for können/müssen/dürfen/sollen/wollen/mögen.  
**Why:** Modal is not a sibling of noun/verb/adjective in the root taxonomy; filters can still target `verb-class:modal`.  
**Alternatives:** Root `modal-verb` (rejected — pollutes top-level POS).

### 3. Classification precedence
**Choice:**  
1) Preserve profile POS (noun/verb/prep/conj/sentence/paradigm).  
2) For verbs (or unspecified modal heads), set modal class/tag when headword matches the modal list.  
3) Keep already-confident deck POS (adjective/adverb/numeral/interrogative) unless conflicting.  
4) For `unspecified`: article+lemma → noun; then other heuristics; else leave + report.  
**Why:** Avoids fighting curated profiles while scrubbing conversation/time cards.

### 4. Noun enrichment
**Choice:** Parse `^(der|die|das)\s+(.+)$` → article, gender map, lemma; copy plural only from existing `noun.plural` / details label Plural.  
**Why:** Matches worksheet needs without lying about plurals.

### 5. Flat tags
**Choice:** Rebuild or patch `pos:*` tag to match final `pos`; leave unrelated tags intact.  
**Why:** Viewer filters depend on flat tags.

### 6. Node, not Python
**Choice:** Node `.mjs` (user preference; matches worksheets tooling).  
**Why:** One CLI language for offline tools going forward.

## Risks / Trade-offs

- [False noun positives from article phrases] → Mitigation: require simple article+single-head patterns; flag multiword / sentence-like for review.
- [Duplicate noun profile + term card] → Mitigation: keep both ids; classification may mark both noun (already allowed by lexicon).
- [Incomplete coverage vs 400–500 expectation] → Mitigation: report counts; human review list; optional second pass later.
- [Modal filter confusion] → Mitigation: document `pos:verb` + `verb-class:modal`; existing verb profiles already use `verbClass: modal`.

## Migration Plan

1. Run retag tool → update vocabulary.json + review report.  
2. Spot-check report; optional manual JSON fixes; re-run.  
3. Regenerate noun worksheets.  
4. Archive change after syncing lexicon specs.

## Open Questions

- Whether sein/haben/werden should be plain `verb` or a future `auxiliary` bucket (default: `verb`).
- Exact review report format (JSON vs Markdown table)—default JSON + short console summary.
