# Tasks

## 1. Harder set composition

- [x] 1.1 Update `NumberPromptPicker` bands so each set of ten has at least seven prompts from 100–999, zero prompts from 0–9, and any remainder from 10–99; keep recent-avoid behavior; verify several generated sets meet those counts

## 2. Finish returns to idle

- [x] 2.1 On tenth score, return `NumbersExerciseSession` to idle with a finished hit-count status message (no lingering last-card phase), and verify the Numbers view shows the default/idle chrome with Start Set available again

## 3. Average time on summary

- [x] 3.1 Extend daily summary to compute today’s average `durationSeconds` over timed attempts (omit when none), show it on the Numbers “Today:” line, and verify the average updates after scoring timed cards and hides or stays non-misleading with no timed data
