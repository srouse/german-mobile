# example-sentence-repository Specification

## Purpose

Provides a bundled, versioned repository of bilingual German–English example sentences linked to lexicon entries and tagged by grammar and complexity, so translation and listening features can filter and reuse curated sentences instead of inventing them at runtime.

## Requirements

### Requirement: Repository is a versioned sentence document
The bundled example-sentence repository MUST be a single JSON document that names its schema version and a list of sentence records. The document MUST be loadable independently of the vocabulary lexicon document.

#### Scenario: Document declares version and sentences
- **WHEN** the repository is produced or updated
- **THEN** the document records a schema version and contains the sentence list for that version

#### Scenario: Load without lexicon rewrite
- **WHEN** the app loads the example-sentence repository
- **THEN** loading does not modify or replace the bundled vocabulary lexicon file

### Requirement: Each sentence is a bilingual pair with stable identity
Every sentence record MUST have a stable unique id, a non-empty German text field, and a non-empty English text field. Text MUST be plain text without markup.

#### Scenario: Pair stored together
- **WHEN** a sentence is stored
- **THEN** its German and English strings are both present on the same record and neither is blank or whitespace-only

#### Scenario: Ids are unique
- **WHEN** the repository contains more than one sentence
- **THEN** each sentence id appears exactly once in the document

### Requirement: Sentences link to lexicon entries
Every sentence MUST list one or more lexicon entry ids that the sentence is meant to illustrate. Each linked id MUST refer to an existing entry in the current bundled lexicon. A sentence MAY illustrate more than one linked entry when those words co-occur naturally.

#### Scenario: Verb-focused sentence
- **WHEN** a sentence is created to practice a specific verb entry
- **THEN** that verb’s lexicon entry id is included in the sentence’s linked entry ids

#### Scenario: Unknown lexicon id is rejected
- **WHEN** a candidate sentence references a lexicon entry id absent from the current lexicon
- **THEN** validation MUST fail for that sentence and it MUST NOT be written into the published repository

### Requirement: Sentences carry category tags from a fixed taxonomy
Every sentence MUST include one or more category tags drawn only from the repository’s published taxonomy. The taxonomy MUST cover at least: complexity tiers (`simple`, `compound`, `complex`), tense/mood foci (`present`, `past`, `future`, `imperative`, `modal`, `hypothetical`, `passive`), and conjunction foci (`coordinating-conjunction`, `subordinating-conjunction`). Tags outside the taxonomy MUST NOT appear on published sentences.

#### Scenario: Future-tense filter candidate
- **WHEN** a sentence is tagged `future`
- **THEN** that tag is one of the published taxonomy values and callers can select the sentence by that tag

#### Scenario: Unknown category rejected
- **WHEN** a candidate sentence includes a category tag not in the published taxonomy
- **THEN** validation MUST fail for that sentence

### Requirement: Complexity tiers describe sentence shape
A sentence tagged `simple` MUST be a single independent clause (optionally with one prepositional phrase). A sentence tagged `compound` MUST join clauses with coordinating structure. A sentence tagged `complex` MUST include subordinate-clause structure. A sentence MAY carry at most one complexity tier tag.

#### Scenario: Simple practice sentence
- **WHEN** a sentence is tagged `simple`
- **THEN** it is a single independent clause suitable for early practice

### Requirement: Noun and verb coverage targets
For every lexicon entry whose part of speech is `noun` or `verb`, the repository MUST contain at least twelve and at most sixteen sentences that list that entry among their linked ids. Coverage for other parts of speech is optional in this capability.

#### Scenario: Verb meets minimum coverage
- **WHEN** coverage is checked for a verb lexicon entry
- **THEN** at least twelve published sentences link that entry id

#### Scenario: Verb does not exceed maximum
- **WHEN** coverage is checked for a verb lexicon entry
- **THEN** at most sixteen published sentences link that entry id

#### Scenario: Noun meets minimum coverage
- **WHEN** coverage is checked for a noun lexicon entry
- **THEN** at least twelve published sentences link that entry id

### Requirement: Category variety across a lemma’s examples
For each noun or verb entry that meets the coverage target, the set of linked sentences MUST include at least one sentence tagged `present`, at least one tagged `past`, and at least one tagged `future`, and MUST use at least five distinct category tags from the tense/mood or conjunction foci (not counting complexity tiers alone).

#### Scenario: Core tense foci are present
- **WHEN** a verb has twelve or more linked sentences
- **THEN** those sentences collectively include the tags `present`, `past`, and `future`

#### Scenario: Spread across grammar foci
- **WHEN** a verb has twelve or more linked sentences
- **THEN** those sentences collectively include at least five distinct tags from `present`, `past`, `future`, `imperative`, `modal`, `hypothetical`, `passive`, `coordinating-conjunction`, or `subordinating-conjunction`

#### Scenario: Passive filter candidate
- **WHEN** a sentence is tagged `passive`
- **THEN** that tag is one of the published taxonomy values and callers can select the sentence by that tag

### Requirement: App loads the repository and reports failure clearly
On launch the app MUST attempt to load the bundled example-sentence repository. When loading succeeds, callers MUST be able to obtain the sentence list and count. When the file is missing or invalid for the declared schema version, the load state MUST report failure without crashing.

#### Scenario: Successful load
- **WHEN** the bundled repository loads
- **THEN** callers can read the sentence count from the loaded document

#### Scenario: Load failure
- **WHEN** the repository is missing or not valid for its schema version
- **THEN** the load state reports failure and does not expose a partial sentence list as success

### Requirement: Callers can filter by category and by lexicon entry
Given a loaded repository, the system MUST return the subset of sentences that include a requested category tag, and MUST return the subset that link a requested lexicon entry id. Combining both filters MUST return only sentences that satisfy both.

#### Scenario: Filter by future
- **WHEN** a caller requests sentences with category `future`
- **THEN** every returned sentence includes the `future` category tag

#### Scenario: Filter by lexicon entry
- **WHEN** a caller requests sentences for a specific lexicon entry id
- **THEN** every returned sentence lists that id among its linked entry ids

#### Scenario: Combined filter
- **WHEN** a caller requests sentences for one lexicon entry id and category `past`
- **THEN** every returned sentence links that id and includes the `past` tag

### Requirement: Repository is not a scored study record
The example-sentence repository MUST NOT store ease, interval, due dates, repetition counts, or other scheduling/score fields. It is a content source for other features to pull from.

#### Scenario: No scheduling fields on publish
- **WHEN** a sentence is published in the repository
- **THEN** the record contains no review-scheduling or score fields

### Requirement: Tooling can validate and report coverage
A repository update path MUST validate schema, taxonomy tags, non-empty bilingual text, unique ids, and lexicon-id references, and MUST emit a coverage report listing noun and verb entry ids below the minimum or above the maximum linked-sentence count.

#### Scenario: Under-covered verb appears in report
- **WHEN** a verb entry has fewer than twelve linked sentences after a build
- **THEN** the coverage report lists that entry id as under-covered

#### Scenario: Invalid tag fails validation
- **WHEN** a build includes a sentence with a non-taxonomy category tag
- **THEN** validation fails and the published repository is not updated with that invalid record
