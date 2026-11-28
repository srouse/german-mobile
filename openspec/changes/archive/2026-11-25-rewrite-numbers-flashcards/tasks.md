# Tasks

## 1. Mode labels and session flashcard API

- [x] 1.1 Retitle `NumberExerciseDirection` display strings to Produce German / Recognize German while keeping Codable raw values, and verify existing progress JSON still decodes
- [x] 1.2 Rewrite `NumbersExerciseSession` to a reveal/self-score state machine (presenting → revealed → next/finished) with no STT/`recordAnswer`/`beginPracticeSession` calls, and verify unit-style or preview-driven flow advances only after Hit/Miss
- [x] 1.3 Wire recognize-mode auto-play + replay through `SpeechServices.speak` for the German phrase (replay remains after reveal), stop speech on card change when possible, and verify audio plays on present and again on Replay without requiring the mic

## 2. Numbers UI rewrite

- [x] 2.1 Replace listening/transcript UI in `NumbersExerciseView` with additive card content (front stays; reserved answer slot), large phone-safe Reveal / Hit / Miss / Replay controls with Hit/Miss separated and unavailable before reveal, and verify layout does not jump on reveal
- [x] 2.2 Keep mode picker, Start Set (size 10 via existing picker), Stop, daily summary, and finished hit-count messaging, and verify a full produce set and a full recognize set each complete with Start Set available again

## 3. Progress persistence

- [x] 3.1 Persist each self-score via `NumbersProgressStore.recordAttempt` with empty or marker `heard` and Hit/Miss as `correct`, call `recordSet` on finish, and verify today’s summary increments and survives app relaunch

## Workflow follow-up

- After apply and review, archive this change (and close out or abandon the obsolete STT-scoped `add-numbers-exercise` change so main specs reflect flashcards only).
