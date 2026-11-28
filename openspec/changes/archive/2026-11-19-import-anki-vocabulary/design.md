# Design

## Context

See proposal.md for why this exists. The app is a small SwiftUI target (`GermanAppV2/`) whose source folder is synchronized into the Xcode project, so a JSON file placed there is bundled as a resource without a project-file edit. Today the only screen is `ContentView`: hello text, a hello button, and an alert (`hello-alert`).

The input package is `source/German Vocabulary-2026-09-01.apkg`. The notes live in zstd-compressed `collection.anki21b` (SQLite). `collection.anki2` is a one-note stub and must not be read. All 1,026 notes use one field layout: Prompt, Answer, Card Label, Prompt Hint, Details, Example, Example Translation, Formality, Stable ID, Source Decks. Note-type counts: term 542, noun profile 183, verb profile 173, grammar 58, sentence 25, preposition 24, conjunction 21. Details and noun answers are HTML (`div.row` label/value pairs, optional tables, `span` classes `masculine` / `feminine` / `neuter`). `revlog` is empty. Stock Anki note types have zero notes.

## Goals / Non-Goals

**Goals:**

- One pretty-printed JSON lexicon, schema version 1, that a Swift `Codable` model can decode and a later prompt can filter by tags.
- Lossless plain-text capture of labeled card details, plus a structured projection for the grammar the cards already state.
- A repeatable importer and a launch-time load that shows the entry count or a failure on the home screen.
- Minimal navigation from home to a Vocabulary list filtered by one flat tag at a time.

**Non-Goals:**

- Generating sentences, review scheduling, multi-tag filters, search, or an entry detail screen.
- Merging term cards into noun or verb profiles.
- Guessing part of speech for mixed decks (conversation, greetings, time, months-and-weekdays, tobe, week-30, week-31).
- Parsing Anki inside the app.
- Rewriting the app in UIKit.

## Decisions

### 1. JSON document, not a database and not a card dump

The app and future AI calls need random access by part of speech, gender, verb class, and topic. A bundled JSON file is enough for 1,026 entries and needs no new app dependency. A SQLite bundle would add a reader for no query the app performs yet. Dumping Anki fields unchanged would keep HTML and hide gender in a CSS class.

Document shape:

```json
{
  "schemaVersion": 1,
  "source": { "filename": "German Vocabulary-2026-09-01.apkg", "noteCount": 1026 },
  "entries": []
}
```

`schemaVersion` other than `1` is a load failure.

### 2. Three entry kinds, one shared header

`kind` is `lexeme`, `sentence`, or `paradigm`.

Shared fields: `id` (Stable ID), `kind`, `pos`, `posSource` (`note-type`, `source-deck`, or `unspecified`), `english.prompt` (full plain-text prompt), `english.glosses` (see below), `german.display`, `formality` omitted when the card leaves it blank, `topics` (source-deck slugs), `examples` (omitted when both sides are empty; a one-sided example is kept with the missing side omitted), `details` (every label/value row and, for paradigms, not a substitute for rows), `tags`.

Kind-specific objects are omitted when they do not apply:

- `lexeme` + `noun`: `gender`, `article`, `lemma`, `plural`, `usage` (`plural-only` only when the card says so). `german.display` is the article plus lemma. `lemma` is the display with a leading `der`/`die`/`das` removed.
- `lexeme` + `verb`: `verbClass`, `present` (strings split on ` · `), `pastPerfect` (raw card value), `auxiliary` and `participle` only when `pastPerfect` starts with `haben` or `sein`, `prefix` when the card has a Prefix row.
- `lexeme` + `preposition`: `objectCase` as stated (`dative`, `accusative`, `genitive`, `dative-or-accusative`, `usually-accusative`), plus `directionExample` when those rows exist.
- `lexeme` + `conjunction`: `wordOrder` (`coordinating` or `subordinating`).
- `sentence`: `german.display` is the German sentence. No `lemma`, `noun`, `verb`, `preposition`, or `conjunction` object.
- `paradigm`: `case` from the Case row, `rows` as `{ "label", "forms" }` with forms split on ` · `. No per-cell entries.

`english.glosses` splits the prompt on `;` and `/`, trims whitespace, and drops empties. It also splits on commas when the prompt has no `.!?` and every piece is four words or fewer. `english.prompt` always keeps the original string, so a bad split does not lose the card.

Gender comes from the answer's span class. The article comes from the leading `der`/`die`/`das` after tags are stripped. If a noun answer has no class, gender is omitted.

### 3. Part of speech and tags

Note type wins: noun, verb, preposition, conjunction, sentence, paradigm, with `posSource: note-type`.

Term cards (`German Vocabulary · Term`) get a deck part of speech only when every POS-bearing source deck agrees:

| Source deck slug | pos |
| --- | --- |
| `adjectives`, `adjectives-3` | `adjective` |
| `adverbs`, `adverbs-3` | `adverb` |
| `numbers`, `numbers-to-twenty` | `numeral` |
| `question-words` | `interrogative` |

Any other term deck does not vote. A term with no agreeing vote has `pos: unspecified`. Card Label is not a part-of-speech source; a handful of term labels are free text (`noun`, `Adjective`, …) and disagree with the note type used for the other 535 term cards.

A prefix does not change `verbClass`. The class stays whatever the Type row says (`regular`, `irregular`, `separable`, `modal`).

Flat `tags` are derived after the structured fields are filled, using these prefixes: `pos:`, `formality:`, `gender:`, `noun-usage:`, `verb-class:`, `case:`, `word-order:`, `topic:`, plus `has-example`, `has-plural`, and `has-prefix` when those values exist. Topics are the Source Decks field, split on commas. If that field is empty, use `source::` Anki tags with the prefix removed. Do not emit `german-vocabulary` or `type::` as topics.

### 4. Importer is a Python script; the app only decodes JSON

`tools/import_anki_vocabulary.py` unzips the package, decompresses `collection.anki21b` with the `zstandard` package, and reads SQLite with the standard library. It writes `GermanAppV2/vocabulary.json` (UTF-8, `ensure_ascii: false`, two-space indent, trailing newline). The app does not take a Python dependency. `zstandard` is an importer-only install, not a project package.

The script exits non-zero unless all of these hold for this package: 1,026 entries; unique ids; no `<` in any string; 183 noun genders; verb classes 83 regular, 53 irregular, 30 separable, 7 modal; 24 preposition cases; 21 conjunction word orders; 25 sentences; 58 paradigms; every `pos:unspecified` entry is a term from a non-voting deck.

### 5. Shared lexicon load; home still shows the count

Add a small `Codable` model and a loader that reads `vocabulary.json` from the main bundle once and shares the result with home and the Vocabulary list. Home shows the entry count under the existing hello text when decode succeeds and `schemaVersion` is 1. Otherwise it shows a short failure line and no count. The hello button and alert stay on home.

### 6. SwiftUI navigation that mirrors UIKit push patterns

Wrap the app in a `NavigationStack`. Home remains the root (hello text, count or failure, hello button, and a `NavigationLink` titled Vocabulary). The Vocabulary screen is a pushed list, not a tab or modal.

The Vocabulary screen:

- Builds the filter choices as `All` plus the sorted unique values from every entry's `tags` array.
- Uses a `Picker` (menu style is fine) for one selected tag at a time.
- Shows a `List` of matching rows: `german.display` as the primary text, `english.prompt` as the secondary text.
- Does not push a detail destination.
- On load failure, shows an unavailable message and omits the working filter/list of entries.
- When a tag is selected and no rows match, shows a short empty message.

Alternatives considered: UIKit `UINavigationController` (rejected for this minimal pass; the app is already SwiftUI), tab bar (rejected; only two screens and home should stay the smoke-test root), multi-select chips (rejected as out of scope).

## Risks / Trade-offs

- [Detail HTML drifts from `div.row` / `th`/`td`] → Importer fails if any `<` survives, and the count checks above catch a dropped noun gender or verb class.
- [Comma gloss splits are sometimes senses and sometimes not] → `english.prompt` is the unmodified string; glosses are a convenience.
- [Term and profile duplicates both ship] → Callers that want one row per lemma must dedupe later. Identity stays the stable id.
- [`adjectives-3` / `adverbs-3` are batch decks, not named in the spec's short list] → They carry the same part of speech as `adjectives` / `adverbs`. A card whose voting decks disagree stays `unspecified`.
- [JSON in git will churn on the next Anki export] → Regeneration is one script run; schema version stays 1 until a field is removed or renamed.
- [Hundreds of distinct flat tags make a long picker] → Acceptable for a smoke viewer; later work can group by prefix (`pos:`, `topic:`, …).

## Migration Plan

1. Run the importer against the current package and commit `GermanAppV2/vocabulary.json`.
2. Ship the loader, home count, navigation, and Vocabulary list with the app.
3. Rollback is removing the JSON, the loader, the Vocabulary screen, and the count/link lines. No stored user data depends on the file.

## Open Questions

None. Re-running the importer on a newer package may change `noteCount`; the schema stays version 1 as long as the fields above are still present.
