# lexicon-pos-classification Specification

## Purpose

Provides an offline, idempotent classification pass that assigns high-level parts of speech to lexicon entries, enriches nouns when safe, and reports entries that still need human review.

## Requirements

### Requirement: High-level POS taxonomy
Classification MUST assign `pos` from this closed root set when confident: `noun`, `verb`, `adjective`, `adverb`, `numeral`, `preposition`, `conjunction`, `interrogative`, `sentence`, `paradigm`. Entries that remain undecided after rules and review MUST keep `unspecified`. Modal verbs MUST use `pos: verb` with a modal verb-class marker (structured and/or flat tag), not a separate root `pos`.

#### Scenario: Modal verb stays under verb
- **WHEN** an entry is classified as a German modal verb
- **THEN** its part of speech is `verb` and it carries a modal verb-class marker such as `verb-class:modal`

#### Scenario: Undecided stays unspecified
- **WHEN** classification rules do not confidently match an entry
- **THEN** the entry’s part of speech remains `unspecified` and it appears in the review report

### Requirement: Idempotent retag tool updates the lexicon file
A Node-based tool MUST read the bundled vocabulary lexicon, apply classification and safe enrichment, rewrite the lexicon in place (or to a documented output path), refresh flat `pos:…` tags to match `pos`, and be safe to run repeatedly with the same result for already-classified entries.

#### Scenario: Re-run does not flip stable classifications
- **WHEN** the tool is run twice on the same lexicon without manual edits
- **THEN** entries that were confidently classified on the first run keep the same `pos` on the second run

### Requirement: Content-based classification of unspecified lexemes
For entries that are still `unspecified` after import, the tool MUST apply deterministic content rules (for example: German display beginning with a definite article and a lemma → noun; known modal infinitives → modal-verb; clear adjective/adverb cues from decks or form) using Anki note type and source decks only as hints.

#### Scenario: Article-form term becomes noun
- **WHEN** an unspecified entry’s German display is a definite article plus a noun lemma and no conflicting classification applies
- **THEN** the tool sets `pos` to `noun` and updates flat tags accordingly

#### Scenario: Known modal is tagged as modal verb class
- **WHEN** an unspecified or verb entry’s German headword is a known modal infinitive (können, müssen, dürfen, sollen, wollen, mögen)
- **THEN** the tool sets `pos` to `verb` and records modal verb-class (e.g. `verb-class:modal`)

### Requirement: Safe noun enrichment without inventing plurals
When an entry is classified as `noun`, the tool MUST populate or complete `noun.article`, `noun.gender`, and `noun.lemma` when those are inferable from the German display or existing fields. The tool MUST NOT invent a plural that is not already present on the entry or clearly stated in its details.

#### Scenario: Article and lemma filled from display
- **WHEN** a newly classified noun displays `die Minute` and lacks a noun profile
- **THEN** the tool records article `die`, feminine gender, and lemma `Minute` without inventing a plural if none is stored

#### Scenario: Missing plural stays missing
- **WHEN** a noun has no plural in structured fields or details
- **THEN** the tool leaves plural absent rather than guessing

### Requirement: Ambiguity review report
The tool MUST write a review report listing entries left `unspecified` or flagged as low-confidence, including enough identity and German/English text for a human to spot-check.

#### Scenario: Leftovers are listed
- **WHEN** classification finishes and some entries remain unspecified
- **THEN** those entries appear in the review report with id and German display text
