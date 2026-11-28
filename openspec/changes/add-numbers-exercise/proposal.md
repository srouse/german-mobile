# Proposal

## Why

The app needs freestanding practice modules linked from home. The first is a numbers drill: hear a number in one language, answer in the other, get instant right/wrong feedback without AI, and keep a simple daily record of attempts—usable with headphones even when the screen is locked.

## What Changes

- Add a home navigation entry to a standalone Numbers exercise screen (same back-navigation pattern as Vocabulary).
- Run sets of 10 prompts in either English→German or German→English.
- Speak each prompt with on-device TTS; capture the answer with STT; score deterministically after normalizing STT quirks (spaces, commas, punctuation, digit vs word forms).
- Persist lightweight time-stamped results (per item and per set) so the user can see right/wrong counts and sets completed per day.
- Support a hands-free set loop over headphones (auto prompt → listen → score → next; announce when the set is finished), including while the phone screen is locked, via the app’s audio session—not a separate always-on assistant.
- Extend shared on-device speech so callers can speak and transcribe in English as well as German (required for both drill directions).

## Capabilities

### New Capabilities
- `numbers-exercise`: Freestanding numbers practice from home—set selection, bilingual prompt/answer loop, deterministic scoring, local progress, and headphone-friendly set completion.

### Modified Capabilities
- `on-device-speech`: Callers can request English (as well as German) for speak and transcribe; speech audio can continue a practice loop while the screen is locked when an exercise keeps the audio session active.

## Impact

- New Numbers UI and session controller; home `NavigationLink` beside Vocabulary.
- Shared `SpeechServices` gains locale-aware speak/recognize and a play-and-record session suitable for locked-screen / Bluetooth headphone use; project may need background audio capability.
- New local persistence for attempt/set stats (no cloud).
- No Anki/lexicon dependency for number content (built-in 0–999 mappings).
- Out of scope: AI grading, number ranges beyond 0–999, multi-exercise shared “hub” UI, widgets, Watch, or wake-word listening when the app is fully quit.
