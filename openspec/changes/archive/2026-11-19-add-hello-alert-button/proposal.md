# Proposal

## Why

We need a tiny interactive smoke test beyond static text: confirm a control on the main screen can present feedback. This is a deliberate hello-world exercise to validate the OpenSpec → implement → device loop.

## What Changes

- Add a tappable button on the main screen alongside the existing "Hello, world!" text
- Tapping the button presents a simple alert (dismissible) with a hello-world style message
- Keep the change minimal: no new screens, navigation, or dependencies

Assumption: the app is already SwiftUI (`ContentView`), so the button and alert will use SwiftUI APIs—not UIKit—unless we later choose otherwise.

## Capabilities

### New Capabilities
- `hello-alert`: Main-screen control that presents a dismissible hello-world alert when tapped

### Modified Capabilities
- (none)

## Impact

- `GermanAppV2/ContentView.swift` (primary UI)
- Device/simulator verification by building and launching the app
- No new frameworks, packages, or signing changes
