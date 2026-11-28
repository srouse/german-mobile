#!/usr/bin/env node
/**
 * Smoke-check filter helpers (mirrors ExampleSentenceDocument filters).
 */
import {
  filterByCategory,
  filterByLexiconEntryId,
  filterCombined,
} from "./taxonomy.mjs";

const fixture = [
  {
    id: "a",
    de: "Ich werde gehen.",
    en: "I will go.",
    categories: ["simple", "future"],
    lexiconEntryIds: ["verb-1"],
  },
  {
    id: "b",
    de: "Ich ging.",
    en: "I went.",
    categories: ["simple", "past"],
    lexiconEntryIds: ["verb-1"],
  },
  {
    id: "c",
    de: "Das Haus ist groß.",
    en: "The house is big.",
    categories: ["simple", "present"],
    lexiconEntryIds: ["noun-1"],
  },
];

function assert(cond, msg) {
  if (!cond) throw new Error(msg);
}

const future = filterByCategory(fixture, "future");
assert(future.length === 1 && future[0].id === "a", "category filter");

const verb1 = filterByLexiconEntryId(fixture, "verb-1");
assert(verb1.length === 2, "lexicon filter");

const combined = filterCombined(fixture, "verb-1", "past");
assert(combined.length === 1 && combined[0].id === "b", "combined filter");

const empty = filterCombined(fixture, "verb-1", "present");
assert(empty.length === 0, "combined empty");

console.log("OK filter_check: category, lexicon, and combined filters");
