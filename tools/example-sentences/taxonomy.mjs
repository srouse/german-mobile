export const SCHEMA_VERSION = 1;

export const COMPLEXITY_TAGS = new Set(["simple", "compound", "complex"]);

export const GRAMMAR_FOCUS_TAGS = new Set([
  "present",
  "past",
  "future",
  "imperative",
  "modal",
  "hypothetical",
  "passive",
  "coordinating-conjunction",
  "subordinating-conjunction",
]);

export const TAXONOMY = new Set([...COMPLEXITY_TAGS, ...GRAMMAR_FOCUS_TAGS]);

export const CORE_FOCI = ["present", "past", "future"];

export const MIN_LINKS = 12;
export const MAX_LINKS = 16;
export const MIN_GRAMMAR_FOCI = 5;

export function filterByCategory(sentences, category) {
  return sentences.filter((s) => (s.categories || []).includes(category));
}

export function filterByLexiconEntryId(sentences, entryId) {
  return sentences.filter((s) => (s.lexiconEntryIds || []).includes(entryId));
}

export function filterCombined(sentences, entryId, category) {
  return sentences.filter(
    (s) =>
      (s.lexiconEntryIds || []).includes(entryId) &&
      (s.categories || []).includes(category),
  );
}
