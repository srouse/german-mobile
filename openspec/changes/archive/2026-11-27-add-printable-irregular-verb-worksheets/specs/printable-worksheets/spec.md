# Spec Delta

## ADDED Requirements

### Requirement: Top irregular-verb conjugation practice sheet is generated from the lexicon
The worksheet generator MUST read the project vocabulary lexicon and produce a practice sheet for exactly forty irregular verbs. Selection MUST take the first forty lexicon entries whose verb class is irregular and that record an infinitive, three singular present forms, and a Partizip II, in lexicon order. Each row MUST show the infinitive and blanks for first-person singular, second-person singular, third-person singular present, and Partizip II. Plural present forms MUST NOT appear.

#### Scenario: Practice rows omit conjugation answers
- **WHEN** the irregular-verb practice sheet is generated
- **THEN** each selected verb row shows the infinitive and four write-in blanks for 1sg, 2sg, 3sg present and Partizip II, and MUST NOT print those conjugated answers in the blanks

#### Scenario: Exactly forty irregular verbs appear
- **WHEN** the lexicon contains more than forty complete irregular verb entries
- **THEN** the practice sheet includes exactly forty rows, corresponding to the first forty complete irregular entries in lexicon order

#### Scenario: Plurals are excluded
- **WHEN** the irregular-verb practice sheet is generated
- **THEN** no plural present columns or blanks are included on the sheet

### Requirement: Matching irregular-verb answer key is generated
The generator MUST also produce an answer key that lists the same forty verbs in the same order as the practice sheet, with 1sg, 2sg, 3sg present forms and Partizip II filled from the lexicon.

#### Scenario: Answer key mirrors practice order
- **WHEN** practice and answer sheets are generated from the same lexicon snapshot
- **THEN** the answer key uses the same verb order as the practice sheet and shows each verb’s singular present forms and Partizip II from the lexicon

#### Scenario: Separable present forms stay intact
- **WHEN** a selected irregular verb’s lexicon present form includes a separable particle (for example `sehe fern`)
- **THEN** the answer key shows that full singular form under the matching person column

### Requirement: Irregular-verb sheets are print-ready under worksheets/
Generated irregular-verb practice and answer outputs MUST be written under a `worksheets/` subdirectory in the project as files that open in a browser and print cleanly via the system print dialog (including Save as PDF), using page-oriented layout for US Letter or A4, with practice and answer rows aligned in the same visual order.

#### Scenario: Regenerate overwrites irregular-verb worksheet outputs
- **WHEN** the irregular-verb generator is run again after lexicon changes
- **THEN** the irregular-verb worksheet files under `worksheets/` are updated to match the current top-forty irregular selection

#### Scenario: Dense layout for forty conjugation rows
- **WHEN** forty irregular verbs are rendered with five columns (infinitive + four answer fields)
- **THEN** the layout aims to fit the practice sheet on one page at a still-readable size without truncating infinitives or answer forms with ellipses
