# Proposal

## Why

The current numbers exercise relies on speech-to-text auto-scoring, which is unreliable and frustrates practice. Replacing it with a hyperspecific self-scored flashcard loop keeps the useful parts (sets of 10, two directions, local progress) while removing broken recognition and letting the learner honestly mark hit or miss.

## What Changes

- **BREAKING**: Replace the speak→listen→STT-score loop with an additive reveal + self-score flow (hit / miss) after the answer is shown.
- Keep sets of exactly 10 prompts from 0–999 with the existing stratified picker, and keep writing results to the existing local numbers progress store.
- Mode A — **produce German**: front shows the numeral; learner speaks German aloud on their own; reveal **keeps the numeral** and **adds** the German phrase, auto-plays it via TTS, and offers Replay; learner marks hit or miss.
- Mode B — **recognize German**: front auto-plays German TTS (with a replay control); reveal **keeps replay** and **adds** the numeral; learner marks hit or miss.
- Record elapsed time per card from presentation until hit/miss, stored with each attempt.
- Phone-first controls: large Flip / Hit / Miss / Replay targets that are easy to hit and hard to mis-tap; reserved layout so revealing the answer does not jump primary content or actions.
- Remove numbers-exercise dependency on microphone / STT for scoring, live transcript UI, speak-cue beeps, and locked-screen hands-free auto-advance through listening.
- Retain home navigation into Numbers and the daily sets / right / wrong summary on that screen.

## Capabilities

### New Capabilities
- `numbers-exercise`: Freestanding numbers flashcard practice from home—direction choice, sets of ten, produce vs recognize cards with additive reveal, TTS for recognition, self-score hit/miss, and local daily progress.

### Modified Capabilities
- (none — `numbers-exercise` is not yet in main specs; this change defines it. Shared `on-device-speech` TTS behavior is already sufficient for recognition playback.)

## Impact

- Rework `NumbersExerciseView` and `NumbersExerciseSession` around additive reveal + self-score instead of listening/scoring STT.
- Keep `NumberLexicon`, `NumberPromptPicker`, and `NumbersProgressStore` (adapt attempt records so self-scores no longer depend on a heard transcript).
- Use existing `SpeechServices.speak` for German TTS in recognize mode only; numbers UI no longer drives STT.
- Supersedes the unfinished STT-centric scope in the in-flight `add-numbers-exercise` change for product behavior.
- Out of scope: AI grading, changing the 0–999 range, cloud sync, new exercise hubs, widgets, or removing shared STT from other screens.
