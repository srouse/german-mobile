# Tasks

## 1. Importer

- [x] 1.1 Add `tools/import_anki_vocabulary.py` that reads only `collection.anki21b` from `source/German Vocabulary-2026-09-01.apkg`, maps every German Vocabulary note to the schema-version-1 document in `design.md` (kinds, part of speech, morphology, paradigms, glosses, flat tags), and writes `GermanAppV2/vocabulary.json`. Verify the script exits 0 and the JSON file exists with `schemaVersion` 1 and `source.noteCount` 1026.
- [x] 1.2 Make that run fail on a bad export: unique stable ids, no `<` left in any string, 183 noun genders, verb classes 83/53/30/7, 24 preposition cases, 21 conjunction word orders, 25 sentences, 58 paradigms, and fixture entries for `der Tag`, separable `aufstehen`, preposition `in`, conjunction `und`, sentence `Hallo!`, and one nominative personal-pronoun paradigm. Verify a clean run exits 0 and still reports those counts.

## 2. App load

- [x] 2.1 Add a Swift `Codable` model and bundle loader for `vocabulary.json` that rejects a missing file, invalid JSON, or a `schemaVersion` other than 1, and can be shared by home and the Vocabulary screen. Verify the GermanAppV2 target builds with the JSON in the app bundle.
- [x] 2.2 Show the loaded entry count on the home screen under the existing hello text, or a failure line with no count, and leave the hello button and alert in place. Verify the project builds and the button action still presents the hello alert.

## 3. Vocabulary viewer

- [x] 3.1 Wrap the app in a `NavigationStack`, keep home as the root, and add a Vocabulary navigation link that pushes a list screen. Verify the project builds and navigating back restores home with the hello button still available.
- [x] 3.2 On the Vocabulary screen, add a one-tag `Picker` (All plus sorted unique flat tags) and a `List` of matching rows showing German display and English prompt, with empty and load-failure messages as specified. Verify filtering to a known tag such as `pos:noun` shrinks the list, All restores every entry, and no row opens a detail screen.

## 4. Integration

- [x] 4.1 Launch the app and verify: home shows 1026 entries and the hello alert still works; Vocabulary opens from home; All lists entries; one-tag filter narrows the list; back returns to home.

## Workflow follow-up

- After the launch check passes, archive with `/opsx-archive` when ready.
