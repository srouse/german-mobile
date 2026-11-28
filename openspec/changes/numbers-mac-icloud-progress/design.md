# Design

## Context

See proposal.md for motivation. Flashcard Numbers UI/session already ships (`NumbersExerciseView`, `NumbersExerciseSession`, Hit/Miss self-score, recognize TTS). Progress is a Codable JSON file (`NumbersProgressStore` → Application Support `numbers-progress.json`). The Xcode target already lists `macosx` in `SUPPORTED_PLATFORMS` and speech code has macOS mic branches; Numbers still uses at least one iOS-only modifier (`navigationBarTitleDisplayMode`). No SwiftData or CloudKit is wired in `MyApp` today. `numbers-exercise` lives in change deltas and is not yet archived to main specs.

## Goals / Non-Goals

**Goals:**
- SwiftData models for attempts/sets with CloudKit private-database sync (Apple-hosted; no custom DB).
- Keep the existing session/store call surface so flashcard gameplay stays intact.
- Same compact Numbers UI on Mac and iPhone; only fix platform incompatibilities and sensible default window size.
- One-time import of legacy JSON into SwiftData on first launch that finds the old file.

**Non-Goals:**
- Mac sidebar / NavigationSplitView redesign.
- History pruning, analytics dashboards, or export UI (may come later as volume grows).
- Syncing vocabulary lexicon or non-numbers data.
- Multi-user accounts beyond the device’s iCloud Apple ID.
- Conflict UI; append-only records with stable IDs avoid merge drama.

## Decisions

### 1. SwiftData + CloudKit instead of JSON or a custom server
**Choice:** `@Model` types for attempt and set records; `ModelContainer` configured with a CloudKit database (private) via `ModelConfiguration`.  
**Why:** Matches “lots of rows over time,” syncs iPhone ↔ Mac without operating a backend, and replaces ad-hoc file encoding.  
**Alternatives considered:** Keep JSON in iCloud Drive (poor concurrent writes); raw CloudKit records (more boilerplate); third-party BaaS (out of scope).

### 2. Preserve a thin `NumbersProgressStore` façade
**Choice:** Keep `recordAttempt` / `recordSet` / `summary(for:)` (and recent-attempt avoidance for the picker) implemented on SwiftData/`ModelContext` instead of teaching the session about `@Query` directly.  
**Why:** Limits churn in `NumbersExerciseSession`; easier to migrate and test.  
**Alternatives considered:** Inject `ModelContext` into the session; full SwiftUI `@Query` in the view only (splits write path awkwardly).

### 3. Model shape mirrors today’s Codable payload
**Choice:** Attempt: id, timestamp, direction raw value, expected Int, heard String (marker `"self"`), correct Bool. Set: id, timestamp, direction, correctCount, total.  
**Why:** Migration from JSON is mechanical; daily summary logic stays the same. Dropping `heard` later is optional and out of scope.

### 4. Shared UI; gate iOS-only APIs
**Choice:** One `NumbersExerciseView`; wrap iOS-only modifiers in `#if os(iOS)` (or availability). Optionally set a modest default/`defaultSize` on `WindowGroup` for Mac without changing layout structure. Large phone controls remain on Mac (user accepted a smaller overall interface).  
**Why:** Explicitly minimize form-factor divergence.  
**Alternatives considered:** NavigationSplitView Mac shell (rejected for this change).

### 4b. `bin/run-mac` sibling to `bin/run-device`
**Choice:** Add `bin/run-mac` that builds the GermanAppV2 scheme for a macOS destination (My Mac / `platform=macOS`), uses the same derived-data pattern as `run-device`, then launches the built `.app`. Document `./bin/run-mac` in `README.md` beside `./bin/run-device`.  
**Why:** Desktop practice must be as discoverable as the iPhone path; Xcode-only “pick My Mac” is easy to miss.  
**Alternatives considered:** Document only an `xcodebuild` one-liner in README (rejected—pair of scripts is clearer).

### 5. Volume strategy for now
**Choice:** Append-only store; no pruning in this change. CloudKit + SwiftData are appropriate for years of personal drill logs at set-of-10 scale. Revisit retention only if storage or sync lag becomes noticeable.  
**Why:** User asked to consider growth without building a custom DB; premature pruning adds product surface.

### 6. iCloud unavailable / first run
**Choice:** Container still works locally when CloudKit is unavailable; sync resumes when signed in. No blocking “sign into iCloud” gate for practice. Optional subtle status only if sync failures are user-visible and actionable—prefer silent local durability for v1.  
**Why:** Practice must not depend on network.

### 7. Legacy JSON migration
**Choice:** On store init, if SwiftData is empty and `numbers-progress.json` exists, import all attempts/sets once, then rename/move the file aside (e.g. `.migrated`) so it is not re-imported.  
**Why:** Spec requires keeping existing on-device history.

## Risks / Trade-offs

- [CloudKit entitlement / container misconfiguration blocks sync] → Mitigation: document bundle id + iCloud container in tasks; verify on two devices early; local store still works.
- [SwiftData+CloudKit quirks on multiplatform target] → Mitigation: single shared model module; smoke Mac and iPhone builds; keep models CloudKit-friendly (no unsupported attribute types).
- [Duplicate rows if migration runs twice] → Mitigation: migrate only when store empty; mark legacy file after success.
- [Sync lag looks like “lost” scores cross-device] → Mitigation: spec requires post-sync visibility; do not promise instant multi-device UI updates.
- [Long-term DB growth] → Mitigation: accept for now; future change can add retention if needed.

## Migration Plan

1. Add iCloud/CloudKit capability and SwiftData models; wire `ModelContainer` in `MyApp`.
2. Reimplement progress store on SwiftData; keep session/view API.
3. Ship JSON → SwiftData one-shot import.
4. Fix Mac compile/UI gates; verify Numbers on My Mac and iPhone.
5. Rollback: revert container/store changes; users who only used the new store lose cloud history on rollback unless JSON was left intact—keep migrated JSON sidecar for a release if easy.

## Open Questions

- Exact CloudKit container identifier string in the developer team portal (set at apply time from the existing bundle id / Xcode defaults).
