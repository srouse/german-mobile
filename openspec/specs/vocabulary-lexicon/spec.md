# vocabulary-lexicon Specification

## Purpose

Turns the working Anki vocabulary export into a bundled lexicon of tagged German entries the app can load and later features can query for study and sentence generation.

## Requirements

### Requirement: Lexicon is a versioned document of entries
The bundled lexicon MUST be a single JSON document that names its schema version, the source package filename, and the list of entries produced from that package.

#### Scenario: Current export is converted
- **WHEN** the lexicon is produced from `source/German Vocabulary-2026-09-01.apkg`
- **THEN** the document records that filename, a schema version, and exactly one entry for each of the 1,026 German Vocabulary notes

#### Scenario: Stock Anki note types are ignored
- **WHEN** the package also contains unused Basic, Cloze, or Image Occlusion note types with no notes
- **THEN** those note types do not add entries

### Requirement: Each entry keeps its stable identity
Every entry MUST keep the note's stable id, and those ids MUST be unique in the document. Term cards and noun or verb profiles MUST remain separate entries even when the German surface form matches.

#### Scenario: Duplicate surface forms stay distinct
- **WHEN** a noun profile and a term card share the same German spelling
- **THEN** the lexicon contains both entries, each with its own stable id

### Requirement: Card text is plain text
Prompt, answer, details, and examples MUST be stored as plain text. Anki HTML and CSS classes MUST NOT appear in entry text.

#### Scenario: Noun article markup is removed
- **WHEN** a noun answer is stored in the deck as a colored article span such as `die Hausaufgaben`
- **THEN** the entry text contains the words without tags or class names

### Requirement: Shared lexical fields
Each word or phrase entry MUST include the English prompt, the German form, formality when the card states one (`formal`, `informal`, or `neutral`), topic tags from the note's source decks, and any example sentence with its English translation. An empty example MUST be omitted rather than stored as a blank string.

#### Scenario: Example pair is kept together
- **WHEN** a note has both an example and an example translation
- **THEN** the entry stores them as one pair

#### Scenario: Multiple source decks become topics
- **WHEN** a note lists more than one source deck
- **THEN** the entry includes each of those decks as a topic

### Requirement: Profile note types set part of speech
A noun, verb, preposition, or conjunction profile MUST use that part of speech. A sentence note MUST be a sentence. A grammar note MUST be a paradigm. No other signal may override the note type.

#### Scenario: Noun profile is a noun
- **WHEN** the note type is a noun profile
- **THEN** the entry part of speech is noun

#### Scenario: Grammar note is a paradigm
- **WHEN** the note type is a grammar note
- **THEN** the entry part of speech is paradigm

### Requirement: Unambiguous term decks set part of speech
A term card MUST take its part of speech from its source deck only when every part-of-speech deck on that card agrees. Adjective decks map to adjective, adverb decks to adverb, number decks to numeral, and the question-words deck to interrogative.

#### Scenario: Adjective deck assigns adjective
- **WHEN** a term card comes from the adjectives source deck and no other deck assigns a different part of speech
- **THEN** its part of speech is adjective

#### Scenario: Conflicting decks stay unspecified
- **WHEN** a term card's source decks would assign two different parts of speech
- **THEN** its part of speech is unspecified

### Requirement: Mixed term decks stay unspecified
At **import** time, a term card whose source decks are not in the unambiguous set MUST receive an unspecified part of speech. Topic tags from those decks MUST still be stored. A later classification pass MAY replace that unspecified value per `lexicon-pos-classification` rules.

#### Scenario: Conversation term is not guessed
- **WHEN** a term card belongs only to a source deck that mixes parts of speech, such as conversation or greetings
- **THEN** at import its part of speech is unspecified and its topic tags are still present

#### Scenario: Import unspecified may be classified later
- **WHEN** import has set part of speech to unspecified for a mixed-deck term
- **THEN** a subsequent classification pass is allowed to assign a high-level part of speech when its rules match confidently

### Requirement: Post-import high-level classification is allowed
After the Anki import pass, a separate classification pass MAY assign or refine high-level `pos` values using entry content and documented rules. That pass MUST NOT demote a profile note type’s part of speech (noun, verb, preposition, conjunction, sentence, paradigm) to a weaker type. Modal verbs remain `pos: verb` with a modal verb-class marker.

#### Scenario: Conversation noun can be classified later
- **WHEN** import left a conversation term unspecified and classification confidently detects a definite-article noun form
- **THEN** the lexicon entry’s part of speech MAY become `noun` after the classification pass

#### Scenario: Noun profile is not demoted
- **WHEN** an entry was imported as a noun profile
- **THEN** the classification pass MUST keep it as `noun`

### Requirement: Flat tags mirror structured fields
Every entry MUST include a flat list of tags derived from its structured fields so a later prompt can filter without reparsing the card. The list MUST include part of speech, each topic, formality when present, and any grammar feature the entry stores (gender, verb class, governed case, conjunction word order). The flat list MUST NOT introduce a feature the structured fields do not have.

#### Scenario: Noun tags match gender
- **WHEN** a noun entry records feminine gender
- **THEN** its flat tags include the noun part of speech and feminine gender

### Requirement: Noun morphology is copied from the card
A noun entry MUST record grammatical gender and the definite article when the answer marks masculine, feminine, or neuter, the lemma without that article, and the plural when the card states one. A plural-only usage note MUST be recorded when present.

#### Scenario: Gender and plural are kept
- **WHEN** a noun card answers `der Tag` and states the plural `die Tage`
- **THEN** the entry records masculine gender, the article `der`, the lemma `Tag`, and that plural

### Requirement: Verb morphology is copied from the card
A verb entry MUST record the verb class stated on the card, the present-tense forms, the perfect auxiliary and participle when the card states them, and the prefix when the card states one. A prefix alone MUST NOT change the stated verb class.

#### Scenario: Separable verb keeps class and prefix
- **WHEN** a verb card states class `separable` and prefix `auf`
- **THEN** the entry records both the separable class and the prefix `auf`

#### Scenario: Prefix does not imply separable
- **WHEN** a verb card states a prefix and a class other than separable
- **THEN** the entry keeps the stated class and is not retagged as separable

### Requirement: Prepositions record governed case
A preposition entry MUST record the object case stated on the card, including two-way case (`dative-or-accusative`). A direction example on the card MUST be stored separately from the location example pair.

#### Scenario: Two-way preposition
- **WHEN** a preposition card states object case `dative-or-accusative` and gives a direction example
- **THEN** the entry records that case and the direction example

### Requirement: Conjunctions record word order
A conjunction entry MUST record whether the card says the conjunction is coordinating or subordinating.

#### Scenario: Subordinating conjunction
- **WHEN** a conjunction card states word order `subordinating`
- **THEN** the entry records subordinating word order

### Requirement: Sentences are not lemmas
A sentence note MUST be an entry whose German and English fields are the sentence pair itself. It MUST NOT be given a lemma, gender, or verb class.

#### Scenario: Greeting sentence
- **WHEN** a sentence card prompts `Hello!` and answers `Hallo!`
- **THEN** the entry stores that pair as a sentence and includes the card's formality

### Requirement: Grammar notes are paradigms
A grammar note MUST be stored as a paradigm: the prompt, the case stated on the card, and each table row as a label plus forms. It MUST NOT be split into one lexical entry per table cell.

#### Scenario: Pronoun table stays one entry
- **WHEN** a grammar card is a personal-pronoun table for one case
- **THEN** the lexicon has one paradigm entry containing every row of that table and the stated case

### Requirement: Missing grammar is left empty
The lexicon MUST NOT fill in gender, plural, verb class, auxiliary, participle, case, or word order that the source note does not state. Review scheduling fields (interval, ease, due date, repetition counts) MUST NOT be copied.

#### Scenario: Term without a plural
- **WHEN** a term card has no plural or gender field
- **THEN** the entry omits plural and gender

### Requirement: App loads the lexicon and reports the count
On launch the app MUST load the bundled lexicon. When loading succeeds, the main screen MUST show the number of entries. The existing hello button and its alert MUST remain available.

#### Scenario: Successful load
- **WHEN** the bundled lexicon loads
- **THEN** the main screen shows the entry count from that document and the hello button is still visible

#### Scenario: Load failure
- **WHEN** the bundled lexicon is missing or is not valid for the declared schema version
- **THEN** the main screen shows that the lexicon failed to load and does not show an entry count
