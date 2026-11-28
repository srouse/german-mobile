# Design

## Context

See proposal.md for motivation. Home already navigates to Vocabulary via `NavigationLink`. Shared `SpeechServices` today prepares a German voice and a `de-DE` recognizer; `speak(locale:)` still prefers the German voice, and `stopRecordingAndTranscribe(locale:)` ignores the locale. There is no local practice-history store yet. Locked-screen / headphone use needs a continuous `AVAudioSession` play-and-record path plus the project’s background audio capability—not a separate background agent.

## Goals / Non-Goals

**Goals:**
- Freestanding Numbers screen with direction picker, set runner, and simple daily stats UI.
- Deterministic number lexicon and answer normalizer for 0–999 (EN + DE word and digit forms).
- Extend `SpeechServices` for English speak/recognize and a practice-safe audio session that survives screen lock with headphones.
- Persist item and set results locally with timestamps for daily aggregates.

**Non-Goals:**
- Shared multi-exercise hub beyond a home link.
- Ranges above 100, ordinals, decimals, or currency.
- Cloud sync, accounts, or spaced-repetition scheduling.
- Wake-word / listening after the user force-quits the app.
- AI or fuzzy LLM grading.

## Decisions

### 1. Number content is a built-in table, not the Anki lexicon
**Choice:** Static mapping `Int` ↔ English phrase ↔ German phrase for 0…999, plus digit-string forms and reverse lookup caches. Sets use stratified sampling across 0–9 / 10–20 / 21–99 / 100–199 / 200–999 and avoid recent prompts.  
**Why:** Lexicon tags are POS/topic oriented; numbers need canonical spoken forms and bidirectional lookup for scoring; flat shuffle over-weights three-digit values.  
**Alternatives:** Filter Anki for “numbers” tags (incomplete/noisy); generate with AI at runtime (non-deterministic, offline-hostile).

### 2. Deterministic normalizer before compare
**Choice:** Pipeline: lowercase → strip punctuation/commas/spaces → map known word forms to `Int` → compare to expected `Int`. Accept raw digits and canonical EN/DE spellings (including German compounds like `einundzwanzig`). Reject anything that does not resolve to exactly one integer in range.  
**Why:** STT regularly inserts commas/spaces; integer equality is enough for this drill.  
**Alternatives:** Levenshtein on strings (false positives); LLM judge (out of scope).

### 3. Session controller owns the set loop
**Choice:** A small `NumbersExerciseSession` (or equivalent) drives: pick 10 unique random ints → for each: speak prompt → auto-start listen → stop on end-of-utterance / short silence timeout or max listen window → score → speak brief feedback → next → speak “finished”. UI binds to session state; headphones mode is the default loop, not a separate product.  
**Why:** Keeps SwiftUI thin and makes locked-screen behavior testable without UI taps.  
**Alternatives:** View-driven `Task`s only (harder to pause/cancel cleanly).

### 4. Extend SpeechServices for locale + practice session
**Choice:** Resolve EN and DE voices/recognizers at prepare; honor `locale` on speak and record/transcribe; add an explicit “practice session” audio configuration (`playAndRecord`, Bluetooth HFP/A2DP as available, mix-with-others off) that stays active for the set. Enable `UIBackgroundModes` `audio` so synthesis/recognition can continue while locked.  
**Why:** Specs require English and locked-screen continuation; one shared service avoids duplicating AVAudioSession rules per exercise.  
**Alternatives:** Separate English-only helper (duplication); ignore background mode and require screen on (fails the headphone goal).

### 5. Local persistence with SwiftData (or file-backed store if lighter)
**Choice:** Prefer SwiftData models: `NumbersAttempt` (timestamp, direction, expected, heard, correct) and `NumbersSetSummary` (timestamp, direction, correctCount, total). Daily UI aggregates by local calendar day. If wiring SwiftData into the existing app entry is heavier than needed, fall back to a single JSON file in Application Support with the same shapes—same API surface either way.  
**Why:** Time-based queries and relaunch durability without a server.  
**Alternatives:** UserDefaults only (awkward for lists); Core Data manually (more boilerplate).

### 6. Headphones / lock-screen complexity
**Judgment:** Not too complicated for this loop if we keep it audio-session based: app stays running as the audio owner, screen can lock, headphones keep working; when the set ends, TTS says finished and the session releases. What we are *not* building: Continuity after swipe-kill, Lock Screen controls beyond system audio, or starting a new set from Control Center.

## Risks / Trade-offs

- [STT noise / wrong language model] → Mitigation: set recognizer locale per direction; normalize aggressively; allow a short max listen window then score empty as incorrect with audio feedback.
- [iOS suspends recognition when locked] → Mitigation: keep `AVAudioSession` active for the whole set; declare background audio; verify on device with screen lock + AirPods early.
- [German number orthography variants] → Mitigation: accept a small alias list (e.g. `ein und zwanzig` after space strip → compound form) rather than open-ended fuzzy match.
- [SwiftData adoption cost] → Mitigation: abstract a `NumbersProgressStore` protocol; ship JSON file first if model container friction blocks the rest.

## Migration Plan

- Ship behind the new home link only; no data migration.
- Existing German-only speech callers keep defaulting to `de-DE`.
- Rollback: remove Numbers link/screen and revert speech locale/session additions if needed; delete progress store file/container.

## Open Questions

- Exact listen end signal (silence timeout vs fixed window vs both)—tune on device during apply without changing specs.
- Whether brief spoken feedback says the correct answer after a miss (default: yes, short TTS of the expected form).
