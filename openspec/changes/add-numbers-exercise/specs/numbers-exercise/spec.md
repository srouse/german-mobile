# Spec Delta

## Purpose

Provides a freestanding numbers practice exercise linked from home: sets of spoken prompts, spoken answers, deterministic scoring, local progress, and a headphone-friendly loop that can finish a set with the screen locked.

## ADDED Requirements

### Requirement: Home can open the numbers exercise
The home screen MUST provide a navigation action that opens the numbers exercise. Returning from that exercise MUST restore the home screen with existing home controls still available.

#### Scenario: Open numbers from home
- **WHEN** the user chooses the numbers navigation action on the home screen
- **THEN** the numbers exercise screen is shown

#### Scenario: Return to home from numbers
- **WHEN** the user navigates back from the numbers exercise
- **THEN** the home screen is shown and existing home controls remain available

### Requirement: User can start a set of ten in either direction
The numbers exercise MUST let the user choose English→German or German→English and start a set of exactly ten prompts drawn from whole numbers 0 through 999 inclusive, using a stratified random mix across ones, teens/tens, and three-digit bands rather than a flat shuffle of the full range.

#### Scenario: Start English to German set
- **WHEN** the user starts a set with English→German selected
- **THEN** the exercise begins a set of ten prompts spoken in English expecting German answers

#### Scenario: Start German to English set
- **WHEN** the user starts a set with German→English selected
- **THEN** the exercise begins a set of ten prompts spoken in German expecting English answers

### Requirement: Each item speaks then listens then scores
For each item in an active set, the exercise MUST speak the prompt in the prompt language, capture a spoken answer in the answer language, and report whether the answer is correct before moving on.

#### Scenario: Correct answer advances
- **WHEN** the user gives a spoken answer that matches the expected number after normalization
- **THEN** the item is marked correct and the set advances to the next item or finishes

#### Scenario: Incorrect answer advances
- **WHEN** the user gives a spoken answer that does not match the expected number after normalization
- **THEN** the item is marked incorrect and the set advances to the next item or finishes

### Requirement: Answer matching is deterministic after normalization
Scoring MUST compare the recognized answer to the expected number without using a generative model. Normalization MUST ignore spaces, commas, and punctuation differences and MUST accept digit forms and the corresponding spoken-word forms in the answer language for 0–999.

#### Scenario: Digits with commas or spaces match
- **WHEN** the expected value is 100 and recognition returns a digit string with commas or spaces that normalizes to 100
- **THEN** the answer is scored correct

#### Scenario: Spoken word form matches
- **WHEN** the expected value is 21 and recognition returns the standard spoken form for twenty-one in the answer language (including common German compound forms such as "einundzwanzig")
- **THEN** the answer is scored correct

#### Scenario: Unrelated text fails
- **WHEN** recognition returns text that does not normalize to the expected number
- **THEN** the answer is scored incorrect

### Requirement: Set completion is announced
When the tenth item of a set is scored, the exercise MUST announce that the set is finished and MUST leave the user able to start another set from the numbers screen.

#### Scenario: Finish announces completion
- **WHEN** the tenth item in a set is scored
- **THEN** the exercise announces that the set is finished and offers a way to start another set

### Requirement: Hands-free set works with headphones and locked screen
While a set is active, the exercise MUST advance through speak → listen → score → next without requiring the user to tap between items, and MUST continue that loop when audio is routed to headphones and when the device screen is locked, as long as the app remains the foreground audio session owner (app not force-quit).

#### Scenario: Auto-advance without taps between items
- **WHEN** a set is active and an item’s speak completes
- **THEN** listening for the answer starts without requiring a tap

#### Scenario: Continues with screen locked
- **WHEN** a set is active and the user locks the screen while headphones are connected
- **THEN** remaining prompts, listening, scoring feedback, and the finished announcement still play through audio until the set ends or the app is terminated

### Requirement: Progress is stored locally by time
The app MUST record each scored item and each completed set with a timestamp, direction, and correct/incorrect outcome so the user can see how many sets were completed on a calendar day and their right/wrong counts.

#### Scenario: Completed set appears in daily summary
- **WHEN** the user finishes a set on a given local calendar day
- **THEN** that day’s summary includes that set and updated right/wrong counts

#### Scenario: Progress survives relaunch
- **WHEN** the user relaunches the app after completing sets
- **THEN** previously recorded daily set counts and right/wrong totals remain available on the numbers exercise screen
