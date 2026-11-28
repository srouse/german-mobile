# vocabulary-viewer Specification

## Purpose

Lets the user leave the home screen for a minimal vocabulary list filtered by one lexicon tag at a time, so the imported tags can be checked in the app.

## Requirements

### Requirement: Home can open the vocabulary list
The home screen MUST provide a navigation action that opens the vocabulary list. Returning from that list MUST restore the home screen with the hello button still available.

#### Scenario: Open vocabulary from home
- **WHEN** the user chooses the vocabulary navigation action on the home screen
- **THEN** the vocabulary list is shown

#### Scenario: Return to home
- **WHEN** the user navigates back from the vocabulary list
- **THEN** the home screen is shown and the hello button remains available

### Requirement: List shows lexicon entries
When the lexicon has loaded, the vocabulary list MUST show each matching entry's German display text and English prompt. The list MUST NOT open an entry detail screen in this change.

#### Scenario: Entries appear as rows
- **WHEN** the vocabulary list is open and the lexicon loaded successfully
- **THEN** each visible row shows that entry's German text and English prompt

### Requirement: Filter by one tag at a time
The vocabulary list MUST offer a single-tag filter whose choices are All plus every distinct flat tag present in the loaded lexicon. Choosing All MUST show every entry. Choosing one tag MUST show only entries whose flat tags include that tag.

#### Scenario: Show all entries
- **WHEN** the filter is All
- **THEN** the list includes every loaded lexicon entry

#### Scenario: Filter to one tag
- **WHEN** the user selects one tag from the filter
- **THEN** the list includes only entries that carry that tag

### Requirement: Empty and failed states are visible
When a selected tag matches no entries, the vocabulary list MUST show that nothing matched. When the lexicon failed to load, the vocabulary list MUST show that the lexicon is unavailable and MUST NOT present a tag filter as if entries were loaded.

#### Scenario: No matches for a tag
- **WHEN** the selected tag is not present on any entry
- **THEN** the list shows that no entries matched

#### Scenario: Lexicon unavailable on the list
- **WHEN** the vocabulary list is open and the lexicon failed to load
- **THEN** the screen reports that the lexicon is unavailable and does not offer a working tag filter over loaded entries

### Requirement: Vocabulary rows can speak German
Each vocabulary list row MUST provide a control that speaks that entry's German display text using the shared on-device text-to-speech path with German as the language.

#### Scenario: Speak a row
- **WHEN** the user activates the speak control on a vocabulary row and speech is ready
- **THEN** the device plays audio for that row's German display text

#### Scenario: Speak while speech is busy
- **WHEN** the user activates the speak control while speech is already busy speaking or recording
- **THEN** the control does not start a second overlapping speak until the current speech work finishes or fails visibly
