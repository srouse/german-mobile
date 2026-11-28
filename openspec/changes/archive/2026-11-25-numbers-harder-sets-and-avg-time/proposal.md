# Proposal

## Why

The numbers drill still wastes reps on trivial values (e.g. single digits) even though the goal is complex number practice, and finishing a set leaves a useless last-card screen with no visible timing feedback despite already recording durations.

## What Changes

- **BREAKING** (prompt mix): Re-skew set generation so most of each set of ten is three-digit (100–999); stop guaranteeing single-digit (0–9) prompts such as “five.”
- After the tenth card is scored, return the Numbers screen to its idle/default state (mode picker + summary) instead of lingering on the last card.
- Surface today’s average card time (from stored `durationSeconds`) on the Numbers summary line; keep a full detailed stats page out of scope for now.

## Capabilities

### New Capabilities
- (none)

### Modified Capabilities
- `numbers-exercise`: Harder three-digit-heavy set composition; idle return after set completion; daily average time shown on the exercise screen.

## Impact

- `NumberPromptPicker` band weights (and possibly filler pool).
- `NumbersExerciseSession` finish → idle instead of finished-with-last-card.
- `NumbersProgressStore.summary` (or view helpers) to compute average duration; `NumbersExerciseView` summary UI.
- Out of scope: dedicated analytics page, changing set size from 10, Mac/iCloud progress sync (tracked separately), removing duration recording itself.
