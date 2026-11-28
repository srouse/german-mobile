# Tasks

## 1. CloudKit / SwiftData foundation

- [ ] 1.1 Enable iCloud (CloudKit) for the GermanAppV2 target with a private CloudKit container derived from the existing bundle id, and verify the project builds with the capability present (Xcode signing / entitlements show CloudKit)
- [ ] 1.2 Add SwiftData `@Model` types for numbers attempts and sets matching today’s fields (id, timestamp, direction, expected/heard/correct or set totals), wire a CloudKit-backed `ModelContainer` in `MyApp`, and verify the app launches on iPhone simulator or device without container crash
- [ ] 1.3 Reimplement `NumbersProgressStore` on `ModelContext` keeping `recordAttempt` / `recordSet` / `summary(for:)` / recent-attempt access for the picker, and verify a scored set updates today’s summary and survives app relaunch

## 2. Legacy JSON migration

- [ ] 2.1 On first store use, if SwiftData has no numbers records and `numbers-progress.json` exists, import attempts/sets once then rename the file aside, and verify pre-existing daily totals still appear after upgrade without duplicating on a second launch

## 3. macOS shared UI

- [ ] 3.1 Gate or replace iOS-only UI APIs used by Numbers/home (at least `navigationBarTitleDisplayMode`) so the Mac destination compiles, optionally set a compact default window size, and verify `xcodebuild` succeeds for a `macosx` destination
- [ ] 3.2 Add `bin/run-mac` (build + launch for macOS, parallel to `bin/run-device`), document `./bin/run-mac` in `README.md` next to the device script, and verify running `./bin/run-mac` from the repo root builds and launches the Mac app
- [ ] 3.3 Run a produce-German and a recognize-German set on My Mac (via `./bin/run-mac`) with the same flashcard controls (no Mac-only nav shell), and verify reveal / Hit / Miss / Replay / daily summary behave as on iPhone and TTS auto-plays in recognize mode

## 4. Cross-device sync check

- [ ] 4.1 With the same Apple ID on iPhone and Mac (or two simulators/devices that share the CloudKit container), finish a set on one device then open Numbers on the other after sync, and verify today’s counts include that set; also confirm scoring still works with network off on one device
