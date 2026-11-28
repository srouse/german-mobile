# Spec Delta

## Purpose

Provides freestanding numbers flashcard practice from home: sets of ten, produce-German and recognize-German modes, additive answer reveal with self-scored hit/miss, and local daily progress.

## ADDED Requirements

### Requirement: Home can open the numbers exercise
The home screen MUST provide a navigation action that opens the numbers exercise. Returning from that exercise MUST restore the home screen with existing home controls still available.

#### Scenario: Open numbers from home
- **WHEN** the user chooses the numbers navigation action on the home screen
- **THEN** the numbers exercise screen is shown

#### Scenario: Return to home from numbers
- **WHEN** the user navigates back from the numbers exercise
- **THEN** the home screen is shown and existing home controls remain available

### Requirement: User can start a set of ten in either mode
The numbers exercise MUST let the user choose produce-German or recognize-German and start a set of exactly ten prompts drawn from whole numbers 0 through 999 inclusive, using a stratified random mix across ones, teens/tens, and three-digit bands rather than a flat shuffle of the full range.

#### Scenario: Start produce-German set
- **WHEN** the user starts a set with produce-German selected
- **THEN** the exercise begins a set of ten cards that show a numeral first and expect the learner to produce the German form

#### Scenario: Start recognize-German set
- **WHEN** the user starts a set with recognize-German selected
- **THEN** the exercise begins a set of ten cards that play German audio first and later add the numeral when revealed

### Requirement: Produce-German reveal keeps numeral and adds German phrase
In produce-German mode, before reveal the card MUST show the numeral and MUST NOT show the German answer phrase. After the user reveals, the numeral MUST remain visible and the standard German spoken form MUST be added. Revealing MUST also speak that German phrase with on-device TTS, and MUST offer a control to replay it while the answer is showing. The exercise MUST NOT require microphone capture or speech recognition to reveal the answer.

#### Scenario: Before reveal shows numeral only
- **WHEN** a produce-German card is presented before reveal
- **THEN** the numeral for the current prompt is visible and the German phrase is not yet shown as the answer

#### Scenario: Reveal keeps numeral and adds German
- **WHEN** the user reveals a produce-German card
- **THEN** the numeral remains visible and the standard German phrase for that number is also shown

#### Scenario: Reveal speaks German
- **WHEN** the user reveals a produce-German card
- **THEN** the German phrase for that number plays automatically via TTS

#### Scenario: Replay available after produce reveal
- **WHEN** a produce-German card’s answer is revealed
- **THEN** the user can replay the German phrase

### Requirement: Recognize-German reveal keeps replay and adds numeral
In recognize-German mode, presenting a card MUST automatically speak the German phrase for the number with on-device TTS, and MUST offer a control to replay that audio. After the user reveals, the replay control MUST remain available and the numeral MUST be added. The exercise MUST NOT require the learner to speak into the microphone for this mode.

#### Scenario: Auto-play on card present
- **WHEN** a recognize-German card is presented before reveal
- **THEN** the German phrase for that number plays automatically via TTS

#### Scenario: Replay available before and after reveal
- **WHEN** a recognize-German card is showing, whether or not the answer is revealed
- **THEN** the user can replay the German phrase

#### Scenario: Reveal adds numeral
- **WHEN** the user reveals a recognize-German card
- **THEN** the numeral for that number is shown in addition to the existing front controls

### Requirement: Learner self-scores hit or miss after reveal
After a card’s answer is revealed, the exercise MUST require the learner to mark the item as a hit or a miss before advancing. Scoring MUST use that explicit choice; the exercise MUST NOT auto-grade from speech recognition.

#### Scenario: Hit advances
- **WHEN** the user marks a revealed card as a hit
- **THEN** the item is recorded as correct and the set advances to the next card or finishes

#### Scenario: Miss advances
- **WHEN** the user marks a revealed card as a miss
- **THEN** the item is recorded as incorrect and the set advances to the next card or finishes

#### Scenario: Cannot score before reveal
- **WHEN** a card’s answer is not yet revealed
- **THEN** hit and miss scoring actions are not available

### Requirement: Primary actions are phone-safe
Flip/Reveal, Hit, Miss, and Replay controls MUST use large touch targets suitable for one-handed phone use. Hit and Miss MUST be visually and spatially distinct so they are hard to activate by accident, and MUST NOT share the same control cluster as Flip/Reveal in a way that invites mis-taps.

#### Scenario: Large primary actions
- **WHEN** a set is active
- **THEN** Flip/Reveal, Hit, Miss, and Replay (when shown) are presented as large, easy-to-hit controls

#### Scenario: Scoring separated from reveal
- **WHEN** the answer is revealed
- **THEN** Hit and Miss appear in a separate action area from Flip/Reveal and are spaced to reduce accidental taps

### Requirement: Card layout stays stable across reveal
The numbers exercise layout MUST reserve space for the answer region so revealing an answer does not shift the primary prompt content or primary action controls in a jarring way.

#### Scenario: Reveal does not jump the prompt
- **WHEN** the user reveals the answer on a card
- **THEN** the primary prompt content and primary action controls remain in place without a large layout jump

### Requirement: Set completion returns control to the learner
When the tenth item of a set is scored, the exercise MUST show that the set is finished with the set’s hit count and MUST leave the user able to start another set from the numbers screen.

#### Scenario: Finish shows summary
- **WHEN** the tenth item in a set is scored
- **THEN** the exercise shows that the set is finished including how many hits out of ten and offers a way to start another set

### Requirement: Progress is stored locally by time
The app MUST record each scored item and each completed set with a timestamp, mode, and hit/miss outcome so the user can see how many sets were completed on a calendar day and their right/wrong counts.

#### Scenario: Completed set appears in daily summary
- **WHEN** the user finishes a set on a given local calendar day
- **THEN** that day’s summary includes that set and updated right/wrong counts

#### Scenario: Progress survives relaunch
- **WHEN** the user relaunches the app after completing sets
- **THEN** previously recorded daily set counts and right/wrong totals remain available on the numbers exercise screen

### Requirement: Each card records elapsed time until scored
For each card, the exercise MUST measure elapsed time from when the card is presented until the learner marks hit or miss, and MUST store that duration with the scored item record.

#### Scenario: Duration stored with attempt
- **WHEN** the user marks hit or miss on a revealed card
- **THEN** the recorded attempt includes the elapsed time from that card’s presentation to the score
