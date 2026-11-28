# Design

## Context

See proposal.md for motivation. The app entry UI is a single SwiftUI `ContentView` that currently shows static `Text("Hello, world!")`. The project already targets iPhone; no UIKit view controllers are in play.

## Goals / Non-Goals

**Goals:**
- Add the smallest interactive path: button → alert → dismiss
- Stay consistent with the existing SwiftUI stack

**Non-Goals:**
- UIKit / `UIAlertController` bridge
- Custom styling, localization, analytics, or navigation
- Automated UI tests for this smoke exercise

## Decisions

1. **SwiftUI `Button` + `.alert` instead of UIKit**
   - Rationale: `ContentView` is already SwiftUI; wrapping UIKit would add noise without changing observable behavior.
   - Alternative considered: `UIViewControllerRepresentable` + `UIAlertController` — rejected for a hello-world smoke test.

2. **Local `@State` for alert presentation**
   - Rationale: one boolean (or optional) on `ContentView` is enough; no shared store or new types.
   - Alternative considered: separate view model — overkill for this scope.

3. **Keep existing hello text; place the button below it**
   - Rationale: preserves the current smoke text while adding the new interaction in the same screen.

## Risks / Trade-offs

- [SwiftUI alert API varies slightly by OS version] → Use the current SwiftUI `.alert` pattern supported by the project’s iOS deployment target; verify on the physical device after apply.
- [User expected UIKit specifically] → Behavior matches the request (button + alert); stack choice is SwiftUI-native. Switch to UIKit only if explicitly requested later.
