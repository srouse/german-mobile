# Spec Delta

## ADDED Requirements

### Requirement: Numbers screen shows today’s average card time
The numbers exercise screen MUST show today’s average elapsed card time computed from scored attempts that have a recorded duration, alongside the existing daily sets and right/wrong summary.

#### Scenario: Average time appears when timed attempts exist
- **WHEN** the user has completed at least one timed card attempt on the current local calendar day
- **THEN** the numbers exercise screen shows today’s average card time derived from those attempts

#### Scenario: No average when no timed attempts today
- **WHEN** there are no timed card attempts for the current local calendar day
- **THEN** the numbers exercise screen does not present a misleading average time as if data existed

## MODIFIED Requirements

### Requirement: User can start a set of ten in either mode
The numbers exercise MUST let the user choose produce-German or recognize-German and start a set of exactly ten prompts drawn from whole numbers 0 through 999 inclusive. Sets MUST be skewed toward three-digit numbers (100–999) so the majority of prompts in each set are three-digit, and MUST NOT include single-digit values (0–9). Remaining non-three-digit slots, if any, MUST come from 10–99.

#### Scenario: Start produce-German set
- **WHEN** the user starts a set with produce-German selected
- **THEN** the exercise begins a set of ten cards that show a numeral first and expect the learner to produce the German form

#### Scenario: Start recognize-German set
- **WHEN** the user starts a set with recognize-German selected
- **THEN** the exercise begins a set of ten cards that play German audio first and later add the numeral when revealed

#### Scenario: Set majority is three-digit
- **WHEN** the user starts a set
- **THEN** at least seven of the ten prompts are values from 100 through 999 inclusive

#### Scenario: No single-digit prompts
- **WHEN** the user starts a set
- **THEN** none of the ten prompts are values from 0 through 9 inclusive

### Requirement: Set completion returns control to the learner
When the tenth item of a set is scored, the exercise MUST return the numbers screen to its idle/default state (mode selection and summary available, no active card chrome for the last item) and MUST leave the user able to start another set. The exercise MUST still communicate the set’s hit count (for example via a status line) without keeping the last card visible as the primary content.

#### Scenario: Finish shows summary
- **WHEN** the tenth item in a set is scored
- **THEN** the exercise communicates that the set is finished including how many hits out of ten and offers a way to start another set

#### Scenario: Finish returns to idle default
- **WHEN** the tenth item in a set is scored
- **THEN** the numbers screen shows the idle/default layout without the last card as the primary content

