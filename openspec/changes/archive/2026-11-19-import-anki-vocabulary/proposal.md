# Proposal

## Why

The working vocabulary lives in an Anki package (`source/German Vocabulary-2026-09-01.apkg`, 1,026 notes) whose fields are HTML cards, not a lexicon the app or a later sentence generator can query. We need one structured JSON document, with part-of-speech and grammar tags taken from those notes, and a minimal in-app list so those tags can be checked before study or AI sentence features are built.

## What Changes

- Add a repeatable importer that reads that `.apkg` (the zstd `collection.anki21b` database, not the empty legacy `collection.anki2` stub) and writes a versioned vocabulary JSON file.
- Normalize each German Vocabulary note into a lexicon entry: stable id, English glosses, German form, part of speech, formality, topic tags, examples, and the morphology the card already stores (gender and plural, verb class and principal parts, preposition case, conjunction word order, grammar paradigms).
- Strip Anki HTML into plain text. Do not invent gender, plural, or conjugations that the note does not contain. Leave part of speech unspecified when neither the note type nor an unambiguous source deck supplies it.
- Bundle the JSON in the app and load it at startup. The home screen shows how many entries loaded. The existing hello button and alert stay as they are.
- Add minimal SwiftUI navigation that mirrors UIKit push patterns: keep the current home screen, and push a Vocabulary list that can filter by one flat tag at a time (or show all).
- Keep sentence generation, review scheduling, multi-tag filters, and an entry detail screen out of this change.

Assumption: term cards and the richer noun/verb profiles stay separate entries. Overlap is small (a handful of nouns, no verbs), and merging them would hide which record came from which card.

Assumption: the app stays SwiftUI (`NavigationStack` / `List` / `Picker`). “UIKit best practices” here means standard navigation-bar push/pop and a selectable filter, not a UIKit rewrite.

## Capabilities

### New Capabilities
- `vocabulary-lexicon`: Bundled, tagged German vocabulary decoded from the Anki export and loaded by the app
- `vocabulary-viewer`: Minimal navigation from home to a tag-filterable list of lexicon entries

### Modified Capabilities
- (none)

## Impact

- New importer under `tools/` (Python; the package is zstd-compressed SQLite plus HTML, which the Swift app should not parse)
- New `GermanAppV2/vocabulary.json`, picked up by the folder-synchronized app target
- New Swift model and loader; entry count on the home screen; a Vocabulary list screen with a one-tag filter
- No new app dependencies. Importer depends on a local Python environment that can decompress zstd and read SQLite
- `hello-alert` behavior is unchanged on the home screen
- Anki review state is ignored (`revlog` is empty in this export)
