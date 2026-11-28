# on-device-speech Specification

## Purpose

Provides shared on-device speech-to-text and text-to-speech so any screen can hear German text or capture spoken German using Apple platform speech.

## Requirements

### Requirement: Text can be spoken on device
The app MUST offer a reusable text-to-speech path that synthesizes the given text with a system German voice and plays the result. Callers MUST be able to request German speech for German vocabulary text.

#### Scenario: Speak German text
- **WHEN** a caller requests speech for a non-empty German string with German as the language
- **THEN** the device plays synthesized audio for that text using on-device system speech synthesis

#### Scenario: Empty text is rejected
- **WHEN** a caller requests speech for empty or whitespace-only text
- **THEN** no audio is played and the failure is reported to the caller

### Requirement: Speech can be transcribed on device
The app MUST offer a reusable speech-to-text path that records from the microphone, recognizes German with Apple speech recognition, and returns the recognized text.

#### Scenario: Record and transcribe German
- **WHEN** the user completes a recording through the speech-to-text path with German as the language
- **THEN** the path returns recognized text from Apple speech recognition

#### Scenario: Recording without microphone permission fails clearly
- **WHEN** microphone access is denied and a recording is requested
- **THEN** transcription does not start and the failure is reported to the caller

#### Scenario: Recording without speech recognition permission fails clearly
- **WHEN** speech recognition access is denied and a recording is requested
- **THEN** transcription does not start and the failure is reported to the caller

### Requirement: Speech readiness is visible to callers
Callers MUST be able to observe whether speech is preparing, ready, or failed so the UI can stay responsive and show progress instead of freezing.

#### Scenario: Preparing state while speech authorizes
- **WHEN** speech is requesting required permissions or resolving a German voice
- **THEN** callers can observe a preparing state until ready or failed

#### Scenario: Ready state after successful prepare
- **WHEN** speech has finished authorizing and a German voice is available
- **THEN** callers can observe a ready state and invoke speak or transcribe

### Requirement: Speech work does not freeze the interface
Permission work, recording, recognition, and synthesis MUST run without blocking the main interface thread so scrolling and taps remain usable while speech work is in progress.

#### Scenario: UI stays interactive during speak
- **WHEN** text-to-speech is running
- **THEN** the user can still interact with on-screen controls that do not depend on that speak request completing

### Requirement: Callers can speak English text
The shared text-to-speech path MUST synthesize non-empty English text with a system English voice when the caller requests English as the language.

#### Scenario: Speak English text
- **WHEN** a caller requests speech for a non-empty English string with English as the language
- **THEN** the device plays synthesized audio for that text using on-device system speech synthesis

### Requirement: Callers can transcribe English speech
The shared speech-to-text path MUST recognize English from the microphone when the caller requests English as the language and return the recognized text.

#### Scenario: Record and transcribe English
- **WHEN** the user completes a recording through the speech-to-text path with English as the language
- **THEN** the path returns recognized text from Apple speech recognition for English

### Requirement: Practice audio can continue while the screen is locked
When a caller keeps an active play-and-record audio session for a practice loop, speak and listen MUST continue while the device screen is locked until the caller ends the loop or the app is terminated.

#### Scenario: Speak continues after lock
- **WHEN** text-to-speech is requested during an active practice audio session and the screen becomes locked
- **THEN** the utterance still plays through the active audio route

#### Scenario: Listen continues after lock
- **WHEN** recording is requested during an active practice audio session and the screen is locked
- **THEN** recognition still captures microphone input for that request
