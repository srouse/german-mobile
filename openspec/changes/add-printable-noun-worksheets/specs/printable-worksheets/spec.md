# Spec Delta

## Purpose

Provides offline, print-ready practice and answer worksheets generated from the vocabulary lexicon so learners can drill grammar on paper without using the phone app.

## ADDED Requirements

### Requirement: Noun gender and plural practice sheet is generated from the lexicon
The worksheet generator MUST read the project vocabulary lexicon and produce a practice sheet that includes every lexicon entry whose part of speech is noun and that records a lemma. Each row MUST show a blank suitable for writing the definite article (or gender cue) before the lemma, the lemma itself, and a blank after the lemma suitable for writing the plural form.

#### Scenario: Practice rows omit answers
- **WHEN** the noun gender/plural practice sheet is generated
- **THEN** each noun row shows a leading blank, the lemma, and a trailing blank, and MUST NOT print the article or plural answers in those blanks

#### Scenario: All noun lemmas appear
- **WHEN** the lexicon contains multiple noun entries with lemmas
- **THEN** the practice sheet includes a row for each of those nouns

### Requirement: Matching answer key is generated
The generator MUST also produce an answer key sheet that lists the same nouns in the same order as the practice sheet, with the definite article (or recorded article) and plural filled in from the lexicon.

#### Scenario: Answer key mirrors practice order
- **WHEN** practice and answer sheets are generated from the same lexicon snapshot
- **THEN** the answer key uses the same noun order as the practice sheet and shows each noun’s article and plural from the lexicon

#### Scenario: Plural-only nouns are labeled clearly
- **WHEN** a noun entry records plural-only usage
- **THEN** the answer key still shows the article and plural forms available on that entry and indicates plural-only when the lexicon records that usage

### Requirement: Sheets are print-ready under worksheets/
Generated practice and answer outputs MUST be written under a `worksheets/` directory in the project as files that open in a browser and print cleanly via the system print dialog (including Save as PDF), using page-oriented layout for US Letter or A4.

#### Scenario: Regenerate overwrites worksheet outputs
- **WHEN** the generator is run again after lexicon changes
- **THEN** the worksheet files under `worksheets/` are updated to match the current lexicon nouns

#### Scenario: Dense single-page goal for current noun count
- **WHEN** the current lexicon noun count is on the order of about two hundred entries
- **THEN** the practice layout uses a dense multi-column print style that aims to fit all rows on one page at a still-readable size, and only continues onto an additional page if a single page would become unreadably small
