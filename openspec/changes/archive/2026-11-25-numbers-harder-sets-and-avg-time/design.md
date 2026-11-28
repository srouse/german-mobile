# Design

## Context

See proposal.md for motivation. `NumberPromptPicker` currently guarantees bands including `(0...9, 1)` and `(10...20, 1)`, so trivial digits appear every set. After the tenth score, `NumbersExerciseSession` stays in `.finished` and the view still renders the last card. Durations are already stored on `NumbersAttemptRecord.durationSeconds`, but `NumbersDailySummary` / the “Today: …” line never expose an average.

## Goals / Non-Goals

**Goals:**
- Skew sets hard: no 0–9; ≥7 of 10 from 100–999.
- Finish → idle UI (default Numbers chrome).
- Show today’s average card time on the summary line when timed attempts exist.

**Non-Goals:**
- Full analytics / history page.
- Changing set size or modes.
- iCloud sync (separate change).

## Decisions

### 1. Picker bands
**Choice:** Replace bands with approximately `(21...99, 2)`, `(100...999, 8)` (or equivalent totaling 10 with ≥7 three-digit). Exclude `0...9` from band picks and from filler pool (filler draws from `10...999` only). Keep avoiding recent prompts.
**Alternatives:** Soft weighting still allowing singles — rejected per product goal.
**Rationale:** Matches “complex numbers” practice without deleting lexicon support for 0–9.

### 2. Finish returns to idle
**Choice:** On tenth score, after `recordSet`, set `phase = .idle`, clear prompts/index as needed for UI, set `statusMessage` to the hit summary (e.g. “Finished. 8 of 10 hits.”), stop speech. View already treats `.idle` as default (no card chrome).
**Alternatives:** Keep `.finished` but hide card — extra phase; unnecessary.
**Rationale:** Minimal change; reuses existing idle layout.

### 3. Average time on daily summary
**Choice:** Extend `NumbersDailySummary` with optional `averageDurationSeconds` (mean of today’s attempts with non-nil `durationSeconds`). Format in the view (e.g. `avg 12s`). If no timed attempts today, omit or show an em dash—never invent a fake average.
**Alternatives:** Only last-set average — user asked for visible time stats now; today’s mean matches existing “Today:” framing.
**Rationale:** Uses stored durations; tiny API surface.

## Risks / Trade-offs

- [Less practice on teens/compound under 100] → Accept; optional 2 slots in 21–99 keep a little two-digit coverage.
- [Old attempts without duration dilute nothing] → Average only over attempts that have `durationSeconds`.

## Migration Plan

1. Ship picker + idle finish + summary field together.
2. No progress-file migration required.
3. Rollback = restore prior bands and `.finished` UI.

## Open Questions

- None blocking; exact copy for “avg Xs” is polish during apply.
