# Design

## Context

See proposal.md for why this exists. The app already has a `SpeechServices` façade, vocabulary speak buttons, and home dictation UI implemented against WhisperKit + TTSKit. Those backends proved too slow and unnatural for vocab smoke testing. This revision keeps the façade and screens, and swaps the engines to Apple platform speech. Target defaults still set `SWIFT_DEFAULT_ACTOR_ISOLATION` to `MainActor`. Device runs go through `bin/run-device`.

## Goals / Non-Goals

**Goals:**

- Same reusable `SpeechServices` API: `prepare`, `speak`, `startRecording`, `stopRecordingAndTranscribe`, observable `phase` / `lastError`.
- German TTS via `AVSpeechSynthesizer` with a system `de-DE` voice at a normal rate.
- German STT via the Speech framework + `AVAudioEngine` (or equivalent Apple capture path).
- Remove WhisperKit / TTSKit SPM products and the multi-minute model prepare path.
- Keep home keyboard-dismiss behavior already added for the dictation field.

**Non-Goals:**

- FluidAudio / PocketTTS / WhisperKit / TTSKit as optional backends in this change.
- Continuous conversation, pronunciation scoring, or cloud TTS/STT APIs.
- Changing lexicon JSON, importer, or navigation structure.

## Decisions

### 1. Apple engines behind the existing façade

Replace `SpeechWorker` internals only. Call sites in `ContentView`, `VocabularyListView`, and `MyApp` keep using `SpeechServices` via the environment.

Public API cleanup: stop taking `Qwen3Language`; use `Locale` (default `de-DE`) or an equivalent app-owned language argument so Apple types do not leak vendor SDKs.

Alternatives considered: keep TTSKit (rejected after device testing — slow start and slow delivery); PocketTTS (deferred; more native German neural voice, more integration).

### 2. Prepare is authorize + voice resolve, not model download

`prepare()` / `ensurePrepared()`:

1. Resolve `AVSpeechSynthesisVoice(language: "de-DE")` (prefer enhanced if present, else any German voice).
2. Request speech-recognition authorization when needed for STT.
3. Set `phase` to `.ready` or `.failed` with `lastError`.

No Hugging Face download, no Neural Engine compile wait. Preparing should be brief.

### 3. TTS with AVSpeechSynthesizer

- Build `AVSpeechUtterance` with the German text, `voice` = resolved `de-DE` voice, `rate` near `AVSpeechUtteranceDefaultSpeechRate` (not the slowed “careful” feel).
- Await utterance finish via synthesizer delegate / continuation.
- Stop recording before speaking if both share the audio session.

### 4. STT with Speech + AVAudioEngine

- Use `SFSpeechRecognizer(locale: Locale(identifier: "de-DE"))` (or newer Speech APIs equivalent on iOS 27 if already in use in the codebase at apply time — prefer the simplest supported path).
- Install a tap, feed buffers into `SFSpeechAudioBufferRecognitionRequest`, return best transcription on stop.
- Fail clearly when mic or speech-recognition permission is denied.
- Keep sequential use with TTS (stop recognition before speak).

### 5. Session and UI

Keep models/engines warm for the process after prepare. Vocab speak button and home record/stop stay as they are; drop UI copy that implies long “Preparing speech models…” downloads — short preparing for permissions is fine.

Home `TextField` keeps `@FocusState` dismiss (Done toolbar / tap outside) from the keyboard fix.

### 6. Permissions and project settings

- Keep `INFOPLIST_KEY_NSMicrophoneUsageDescription`.
- Add `INFOPLIST_KEY_NSSpeechRecognitionUsageDescription`.
- Keep macOS sandbox audio-input enablement if still required.
- Remove WhisperKit package entry and `package-product-members` for WhisperKit / TTSKit from `project.xcproj`.

### 7. Responsiveness

Speech recognition and synthesis callbacks must not freeze scrolling. Prefer completing speak/transcribe off the main actor where practical; publish `phase` on the main actor for SwiftUI.

## Risks / Trade-offs

- [Apple German voice quality varies by device / downloaded enhanced voices] → Prefer enhanced `de-DE` when installed; still far better latency than TTSKit for this smoke.
- [Speech recognition may use network depending on locale/settings] → Acceptable for smoke; document if on-device-only is required later.
- [Removing SPM while DerivedData still has packages] → Clean `project.xcproj` and verify a fresh `xcodebuild` without WhisperKit modules.
- [Default MainActor isolation] → Keep worker boundaries so recognition callbacks do not stall UI.

## Migration Plan

1. Update planning artifacts (this revision).
2. Apply: rewrite `SpeechServices` worker, plist keys, remove SPM.
3. Device-check speak + dictation without long prepare.
4. Rollback would re-add WhisperKit/TTSKit; not planned.

## Open Questions

None that block apply. Exact Speech API type (`SFSpeechRecognizer` vs newer SpeechAnalyzer APIs) can follow whatever is simplest and available on the project’s iOS 27 deployment at apply time.
