# Tasks

## 1. Package and permissions (WhisperKit path — done, superseded)

- [x] 1.1 Add the WhisperKit SPM package (`argmaxinc/WhisperKit`, version that includes TTSKit) and link products `WhisperKit` and `TTSKit` to the GermanAppV2 target. Verify `xcodebuild` for the app scheme resolves the packages and compiles against both modules.
- [x] 1.2 Add `INFOPLIST_KEY_NSMicrophoneUsageDescription` (and macOS sandbox microphone access if required by the current entitlements) so recording can prompt on device. Verify the built app’s Info.plist contains the microphone usage string.

## 2. Shared speech services (WhisperKit path — done, superseded)

- [x] 2.1 Add a reusable `SpeechServices` type (app-root owned, environment-injected) with observable phase (`preparing` / `ready` / `recording` / `busy` / `failed`), `lastError`, and `prepare()` that loads WhisperKit (multilingual, German-capable) and TTSKit 0.6B off the main actor. Verify preparing then ready (or failed with a message) without freezing launch UI.
- [x] 2.2 Implement `speak(text:language:)` using TTSKit playback with German as the vocabulary default; reject empty text; set busy/ready around the call. Verify a non-empty German string plays audio when ready and empty input reports failure without playing.
- [x] 2.3 Implement record → stop → transcribe using WhisperKit live capture and `language: "de"`, including a clear failure when microphone permission is denied. Verify a completed recording returns text when permitted, and a denied-permission path sets failed without hanging the UI.

## 3. Vocabulary speak UI

- [x] 3.1 On each vocabulary list row, add a speak control that calls `speak` with that entry’s `german.display`, respects preparing/busy state, and surfaces speak failures. Verify tapping speak on a loaded row triggers speech when ready and does not open a detail screen.

## 4. Home speech-to-text UI

- [x] 4.1 On the home screen, add a text field plus record/stop control wired to `SpeechServices`, keep the Say Hello button and alert, and show recognition failures without removing unrelated controls. Verify a successful dictation fills the field, a failure is visible, and Say Hello still presents the hello alert.

## 5. Device integration (WhisperKit path — superseded)

- [x] 5.1 Run on a physical iPhone via `bin/run-device` (or equivalent), allow microphone if prompted, wait through first-run model prepare, then verify: a vocabulary row speaks German text; home record/stop fills the text field with recognized German; scrolling/taps remain usable while preparing or busy.

## 6. Migrate to Apple speech

- [x] 6.1 Remove the WhisperKit SPM package and `WhisperKit` / `TTSKit` `package-product-members` from `project.xcproj`. Verify `xcodebuild` no longer resolves or links those products.
- [x] 6.2 Add `INFOPLIST_KEY_NSSpeechRecognitionUsageDescription` (keep microphone usage). Verify the built app Info.plist contains both usage strings.
- [x] 6.3 Rewrite `SpeechServices` / worker to Apple TTS (`AVSpeechSynthesizer`, German `de-DE` voice, normal rate) and Apple STT (Speech framework + mic capture); replace `Qwen3Language` with locale-based API; make `prepare()` authorize/resolve voice without model download. Verify the GermanAppV2 target builds importing only Apple frameworks for speech.
- [x] 6.4 Keep vocabulary speak and home record/stop call sites working against the façade; remove UI copy that implies long neural model downloads. Verify project builds and home keyboard dismiss still works.
- [x] 6.5 On a physical iPhone via `bin/run-device`, allow mic/speech prompts if shown, then verify: prepare becomes ready quickly; a vocabulary row speaks German promptly at a normal rate; home record/stop fills the text field; Say Hello still works.

## Workflow follow-up

- After task 6.5 passes, archive with `/opsx-archive` when ready.
