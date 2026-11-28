# Tasks

## 1. Speech locale and practice audio

- [x] 1.1 Extend `SpeechServices` prepare/speak/record/transcribe to support English and German voices and recognizers by locale, and verify home German STT and vocabulary German speak still work
- [x] 1.2 Add a practice-session audio configuration (play-and-record, Bluetooth-friendly) plus project background audio capability, and verify speak/listen still work with headphones while the screen is locked for a short scripted loop

## 2. Numbers content and scoring

- [x] 2.1 Add a 0–100 English/German number lexicon (digit and spoken forms) and verify lookup for sample values including 0, 21, 100
- [x] 2.2 Implement deterministic answer normalization (strip spaces/commas/punctuation; map words/digits to Int) and verify correct/incorrect cases for EN and DE word and digit inputs

## 3. Progress store

- [x] 3.1 Add a local `NumbersProgressStore` (SwiftData or JSON file) that records attempts and completed sets with timestamps/direction/correctness, and verify data survives app relaunch
- [x] 3.2 Expose today’s set count and right/wrong totals from the store and verify they update after a completed set

## 4. Exercise session and UI

- [x] 4.1 Implement the set session controller (direction, ten unique prompts, speak → auto-listen → score → feedback → next → finished announcement) and verify a full set completes without requiring mid-set taps
- [x] 4.2 Build the Numbers exercise screen (direction picker, start, live progress, daily summary, start another set) and verify navigation from home and back leaves home controls intact
- [x] 4.3 Wire the session to `SpeechServices` and the progress store on the Numbers screen and verify one EN→DE and one DE→EN set each score and persist correctly on device

## 5. Device integration check

- [ ] 5.1 Run a full set over headphones with the screen locked through the finished announcement, then unlock and confirm daily stats match, verifying no mid-set taps were required

## Workflow follow-up

- Archive the change after review with `/opsx-archive`.
