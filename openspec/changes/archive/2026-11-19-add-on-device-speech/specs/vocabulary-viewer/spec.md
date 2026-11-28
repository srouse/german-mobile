# Spec Delta

## ADDED Requirements

### Requirement: Vocabulary rows can speak German
Each vocabulary list row MUST provide a control that speaks that entry's German display text using the shared on-device text-to-speech path with German as the language.

#### Scenario: Speak a row
- **WHEN** the user activates the speak control on a vocabulary row and speech is ready
- **THEN** the device plays audio for that row's German display text

#### Scenario: Speak while speech is busy
- **WHEN** the user activates the speak control while speech is already busy speaking or recording
- **THEN** the control does not start a second overlapping speak until the current speech work finishes or fails visibly
