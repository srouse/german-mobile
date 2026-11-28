# Proposal

## Why

Numbers flashcard practice already works with self-scored Hit/Miss and a local JSON progress file, but that history stays on one device and the Mac target is not a first-class practice surface. Practice should follow the user across iPhone and Mac via iCloud, without standing up a custom backend or SQL server.

## What Changes

- Run the existing numbers flashcard exercise on **macOS** with the **same compact UI** as iPhone (no separate desktop chrome/sidebar redesign).
- Add **`bin/run-mac`** as the desktop counterpart to `bin/run-device`, so building and launching on Mac is as obvious as the iPhone script.
- **BREAKING** (storage): Replace the local-only `numbers-progress.json` store with **SwiftData + CloudKit** so attempts and completed sets sync across the user’s Apple devices signed into the same iCloud account.
- Keep the flashcard loop as shipped (sets of 10, produce / recognize, reveal, self-score Hit/Miss, German TTS for recognize); this change does not redesign gameplay.
- Design storage for **growing history** (append-only attempt/set records) using Apple’s private CloudKit database—not a self-hosted database.
- Preserve today’s on-screen daily summary; values MUST reflect synced history when iCloud is available, and local writes MUST still work offline until sync catches up.
- One-time migration of any existing on-device `numbers-progress.json` into the new store when present.

## Capabilities

### New Capabilities
- (none)

### Modified Capabilities
- `numbers-exercise`: Progress storage requirements change from device-local JSON to iCloud-synced SwiftData/CloudKit; the exercise MUST be usable on macOS with the same flashcard UI and minimal platform-specific layout differences. (Capability was introduced in `rewrite-numbers-flashcards` and is not yet archived into main specs.)

## Impact

- App entry (`MyApp`) gains a SwiftData `ModelContainer` with CloudKit; Xcode target needs iCloud / CloudKit capability and container configuration.
- Replace or reimplement `NumbersProgressStore` on SwiftData models; keep a narrow API used by `NumbersExerciseSession` / `NumbersExerciseView`.
- Small macOS compatibility fixes in Numbers/home UI (e.g. iOS-only modifiers such as `navigationBarTitleDisplayMode`) and optional default window sizing—**not** a Mac-specific information architecture.
- Add `bin/run-mac` and document it in `README.md` next to `./bin/run-device`.
- Out of scope: custom servers, SQL hosting, account systems beyond Apple ID, pruning/export UI, redesigning flashcards, syncing vocabulary JSON, Windows/Linux, or a distinct Mac sidebar layout.
