# Spec Delta

## ADDED Requirements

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
