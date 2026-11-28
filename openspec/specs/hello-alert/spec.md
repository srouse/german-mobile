# hello-alert Specification

## Purpose

Provides a main-screen control that presents a dismissible hello-world alert so interaction can be verified on device.

## Requirements

### Requirement: Hello button is visible on the main screen
The main screen MUST show a tappable button in addition to the existing hello text.

#### Scenario: Button appears on launch
- **WHEN** the user opens the app
- **THEN** the main screen displays a button that can be tapped

### Requirement: Button presents a dismissible hello alert
Tapping the button MUST present an alert with a hello-world style message that the user can dismiss.

#### Scenario: Tap shows alert
- **WHEN** the user taps the hello button
- **THEN** an alert appears with a hello-world style message

#### Scenario: User dismisses alert
- **WHEN** an alert is visible and the user chooses the dismiss action
- **THEN** the alert is dismissed and the main screen remains usable

### Requirement: Home screen can capture speech to text
The main screen MUST show a text field and a control that records from the microphone, transcribes with the shared on-device speech-to-text path using German, and places the recognized text into that field. The existing hello button and alert MUST remain available.

#### Scenario: Dictation fills the field
- **WHEN** the user starts recording from the home speech control, speaks, then stops, and recognition succeeds
- **THEN** the recognized text appears in the home speech text field

#### Scenario: Hello button still works after dictation UI is present
- **WHEN** the home speech field and record control are visible
- **THEN** the user can still tap the hello button and see the dismissible hello alert

#### Scenario: Failed recognition is visible
- **WHEN** a home-screen recording attempt fails (permission denied, recognition failure, or empty recognition)
- **THEN** the home screen reports the failure without clearing unrelated home controls
