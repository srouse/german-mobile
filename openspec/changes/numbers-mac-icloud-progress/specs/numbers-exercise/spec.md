# Spec Delta

## ADDED Requirements

### Requirement: Numbers exercise runs on Mac with the same flashcard UI
The numbers exercise MUST be usable on macOS using the same flashcard flow and control layout as on iPhone. Platform differences MUST be limited to compatibility fixes and compact window sizing; the app MUST NOT introduce a separate Mac-only navigation structure for this screen.

#### Scenario: Complete a produce set on Mac
- **WHEN** the user starts and completes a produce-German set on macOS
- **THEN** reveal and hit/miss scoring work the same way as on iPhone and the daily summary updates

#### Scenario: Recognize TTS on Mac
- **WHEN** the user presents a recognize-German card on macOS
- **THEN** German TTS auto-plays and Replay remains available as on iPhone

### Requirement: Progress syncs across the user’s Apple devices via iCloud
When the user is signed into iCloud with the app’s iCloud capability available, scored attempts and completed sets MUST sync through Apple iCloud so another of the user’s devices running the app can show the same practice history without a custom server.

#### Scenario: Score on one device appears on another
- **WHEN** the user finishes a set on one signed-in device and later opens Numbers on another signed-in device after sync has completed
- **THEN** that day’s set count and right/wrong totals include the set from the first device

#### Scenario: Offline practice still records locally
- **WHEN** the user scores cards while network or iCloud sync is temporarily unavailable
- **THEN** attempts and completed sets are still recorded on that device and become available to other devices once sync succeeds

## MODIFIED Requirements

### Requirement: Progress is stored locally by time
The app MUST record each scored item and each completed set with a timestamp, mode, and hit/miss outcome in durable storage that participates in the user’s iCloud sync for this app, so daily set counts and right/wrong totals remain available after relaunch on the same device and, when sync is available, across the user’s other signed-in devices. The app MUST NOT require the user to operate a separate self-hosted database.

#### Scenario: Completed set appears in daily summary
- **WHEN** the user finishes a set on a given local calendar day
- **THEN** that day’s summary includes that set and updated right/wrong counts

#### Scenario: Progress survives relaunch
- **WHEN** the user relaunches the app after completing sets
- **THEN** previously recorded daily set counts and right/wrong totals remain available on the numbers exercise screen

#### Scenario: Existing on-device history is kept
- **WHEN** a device already has numbers progress from before iCloud-backed storage and the user opens the numbers exercise after the upgrade
- **THEN** previously recorded attempts and sets remain available in the daily summary on that device
