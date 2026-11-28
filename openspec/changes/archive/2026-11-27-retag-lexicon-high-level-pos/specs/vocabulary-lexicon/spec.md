# Spec Delta

## ADDED Requirements

### Requirement: Post-import high-level classification is allowed
After the Anki import pass, a separate classification pass MAY assign or refine high-level `pos` values using entry content and documented rules. That pass MUST NOT demote a profile note type’s part of speech (noun, verb, preposition, conjunction, sentence, paradigm) to a weaker type. Modal verbs remain `pos: verb` with a modal verb-class marker.

#### Scenario: Conversation noun can be classified later
- **WHEN** import left a conversation term unspecified and classification confidently detects a definite-article noun form
- **THEN** the lexicon entry’s part of speech MAY become `noun` after the classification pass

#### Scenario: Noun profile is not demoted
- **WHEN** an entry was imported as a noun profile
- **THEN** the classification pass MUST keep it as `noun`

## MODIFIED Requirements

### Requirement: Mixed term decks stay unspecified
At **import** time, a term card whose source decks are not in the unambiguous set MUST receive an unspecified part of speech. Topic tags from those decks MUST still be stored. A later classification pass MAY replace that unspecified value per `lexicon-pos-classification` rules.

#### Scenario: Conversation term is not guessed
- **WHEN** a term card belongs only to a source deck that mixes parts of speech, such as conversation or greetings
- **THEN** at import its part of speech is unspecified and its topic tags are still present

#### Scenario: Import unspecified may be classified later
- **WHEN** import has set part of speech to unspecified for a mixed-deck term
- **THEN** a subsequent classification pass is allowed to assign a high-level part of speech when its rules match confidently
