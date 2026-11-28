# Design

## Context

See proposal.md for motivation. Today `NumbersExerciseView` + `NumbersExerciseSession` run an auto loop: TTS prompt → beep → STT → `NumberAnswerNormalizer` → persist via `NumbersProgressStore`. `NumberLexicon` (0–999 phrases) and `NumberPromptPicker` (stratified sets of 10) already match the desired content. Shared `SpeechServices.speak` is fine for German TTS; numbers should stop driving recognition. Home already links to Numbers. Main specs do not yet include `numbers-exercise` (prior change still in-flight).

## Goals / Non-Goals

**Goals:**
- Replace the session/UI with a manual flashcard state machine: present → reveal (additive) → self-score → next.
- Map existing directions to the two modes without inventing a parallel enum if a rename/relabel is enough.
- Keep progress JSON path and daily summary; adapt attempt fields so STT “heard” is optional/unused.
- Use TTS only for recognize-German (auto-play + replay that remains after reveal).
- Phone-first: large, hard-to-mis-tap actions and a layout that does not jump on reveal.

**Non-Goals:**
- Reworking shared STT APIs or removing home/vocab speech.
- Spaced-repetition scheduling beyond “avoid recent prompts” already in the picker.
- Migrating or wiping historical progress files.
- Locked-screen / hands-free listening loops.

## Decisions

### 1. Flashcard phases replace the STT run loop
**Choice:** Rewrite `NumbersExerciseSession` phases to roughly `idle → presenting → revealed → finished` (plus optional `failed` for TTS prep failures). Advancement is driven by Reveal / Hit / Miss taps, not a `Task` that listens.
**Alternatives:** Keep the async `runSet` task and pause for UI events — more complex cancellation; discarded for clarity.
**Rationale:** Matches the product (user-paced honesty) and removes STT timing bugs.

### 2. Keep direction enum; retitle for flashcard modes
**Choice:** Keep `NumberExerciseDirection` raw values (`englishToGerman` / `germanToEnglish`) for Codable compatibility with existing progress JSON; update display titles to “Produce German” / “Recognize German”. Produce = numeral prompt, German answer added on reveal. Recognize = German TTS prompt + replay, numeral added on reveal.
**Alternatives:** New enum + migration — unnecessary breakage for identical semantics.
**Rationale:** Same two bilingual axes; only interaction model changes.

### 3. Progress store: keep schema, stop requiring heard text
**Choice:** Continue writing `NumbersAttemptRecord` / `NumbersSetRecord`. For self-scores, persist `heard` as empty string or a fixed marker (e.g. `"self"`); `correct` remains the hit/miss boolean. Daily summary unchanged.
**Alternatives:** New schema version with optional `heard` — nicer but needs decode migration; defer unless we touch the type anyway.
**Rationale:** Reuses existing file and summary UI with minimal churn.

### 4. TTS only on recognize; no mic for numbers
**Choice:** On recognize card present (and on Replay), call `speech.speak` with `NumberLexicon.germanPhrase` and `de-DE`. Produce mode never speaks or records. Do not call `beginPracticeSession` / `recordAnswer` from the numbers session. Stop speaking when advancing cards if a stop API is available (add a thin stop helper on `SpeechServices` if needed).
**Alternatives:** Always speak the answer as well — out of scope; user asked for self-check after speaking aloud.
**Rationale:** Hyperspecific: TTS where recognition practice needs audio; silence where production practice needs the learner’s voice only.

### 5. Additive reveal + reserved layout (not a flip swap)
**Choice:** Reveal is an augmentation: keep all front content; show the answer in a reserved answer region that already occupies space (invisible/placeholder height when hidden) so prompt and actions do not jump. Produce: numeral stays, German phrase appears in the reserved slot. Recognize: Replay stays, numeral appears in the reserved slot.
**Alternatives:** True flip that replaces front with back — rejected; user wants additive reveal.
**Rationale:** Matches mental model and reduces layout thrash on phone.

### 6. Phone-safe action chrome
**Choice:** Fixed bottom action stack: before reveal, one large Reveal control (plus Replay in recognize mode, placed away from Reveal). After reveal, replace that primary row with two large Hit / Miss buttons spaced apart (not adjacent tiny pills). Prefer full-width or half-width bordered prominent styles with comfortable vertical padding.
**Alternatives:** Icon-only or clustered toolbar buttons — too easy to mis-tap on phone.
**Rationale:** Spec requires easy hits and hard accidents without jumping layout.

## Risks / Trade-offs

- [Honest self-scoring can inflate scores] → Accept by design; product choice over broken STT.
- [Old attempt records with STT transcripts mix with new self-scores] → Summary still correct; `heard` may look odd in raw JSON — document marker; no UI depends on transcript today.
- [In-flight `add-numbers-exercise` change conflicts conceptually] → Treat this change as the new product truth; archive/abandon the old change after apply if still open.
- [TTS may still be playing when user reveals or advances] → Stop speaking on reveal/advance when possible; ignore late completion otherwise.
- [Reserved answer height may look empty before reveal] → Prefer subtle empty space or a dim “—” placeholder over collapsing layout.

## Migration Plan

1. Ship additive-reveal UI/session in place of STT loop on the same Numbers route.
2. Leave `numbers-progress.json` in place; new attempts append with empty/marker `heard`.
3. Rollback = revert session/view to previous STT implementation; progress file remains readable either way.

## Open Questions

- None that block specs or tasks; exact Hit/Miss label wording and whether produce mode shows a short “say it aloud” hint are polish choices during apply.
