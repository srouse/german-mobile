# Proposal

## Why

The app needs fast, natural on-device speech so vocabulary can be heard and spoken German can be captured without multi-minute model downloads. A shared speech layer keeps those flows reusable; vocabulary speak and home dictation remain the smoke surfaces.

## What Changes

- Use Apple platform speech: `AVSpeechSynthesizer` for German text-to-speech and the Speech framework for German speech-to-text (replacing WhisperKit and TTSKit).
- Keep the reusable `SpeechServices` façade and existing call sites (speak, record/stop→transcribe, phase/error); drop TTSKit/WhisperKit types from the public API (e.g. use locale instead of `Qwen3Language`).
- Remove the WhisperKit SPM package and products from the app target.
- Keep the vocabulary-row speak control and home dictation field + record/stop (plus keyboard dismiss on home).
- Keep microphone usage (and speech-recognition usage) declarations; no long first-run neural model prepare.
- Keep FluidAudio / PocketTTS, WhisperKit/TTSKit, voice cloning, continuous conversation, and pronunciation scoring out of this change.

Assumption: iPhone via `bin/run-device` remains the primary test target.
Assumption: TTS uses a system German voice (`de-DE`) at a normal speech rate.

## Capabilities

### New Capabilities
- `on-device-speech`: Shared local speech-to-text and text-to-speech via Apple frameworks, including readiness, permission, and error surfaces callers can reuse

### Modified Capabilities
- `vocabulary-viewer`: Each vocabulary row gains a control that speaks that entry's German text
- `hello-alert`: The home screen gains a speech-to-text input path for smoke-testing recognition alongside the existing hello button

## Impact

- Remove SPM dependency on `argmaxinc/WhisperKit` (`WhisperKit` / `TTSKit`)
- Rewrite `SpeechServices` worker to Apple APIs; screens stay on the same environment-injected service
- Info.plist / sandbox: microphone + speech recognition usage strings
- No multi-minute model download/compile; prepare becomes authorize + resolve German voice
- Lexicon JSON and importer unchanged
