#!/usr/bin/env node
/**
 * Validate GermanAppV2/example-sentences.json against lexicon ids and taxonomy.
 *
 * Usage (from repo root):
 *   node tools/example-sentences/validate.mjs
 *   node tools/example-sentences/validate.mjs path/to/other.json
 */
import fs from "node:fs";
import path from "node:path";
import { fileURLToPath } from "node:url";
import {
  COMPLEXITY_TAGS,
  SCHEMA_VERSION,
  TAXONOMY,
} from "./taxonomy.mjs";

const __dirname = path.dirname(fileURLToPath(import.meta.url));
const ROOT = path.resolve(__dirname, "../..");
const DEFAULT_SENTENCES = path.join(ROOT, "GermanAppV2", "example-sentences.json");
const LEXICON_PATH = path.join(ROOT, "GermanAppV2", "vocabulary.json");

function loadJson(filePath) {
  return JSON.parse(fs.readFileSync(filePath, "utf8"));
}

export function validateDocument(doc, lexiconIds) {
  const errors = [];

  if (!doc || typeof doc !== "object") {
    return ["document is not an object"];
  }
  if (doc.schemaVersion !== SCHEMA_VERSION) {
    errors.push(`schemaVersion must be ${SCHEMA_VERSION}, got ${doc.schemaVersion}`);
  }
  if (!Array.isArray(doc.sentences)) {
    errors.push("sentences must be an array");
    return errors;
  }

  const seenIds = new Set();
  for (let i = 0; i < doc.sentences.length; i++) {
    const s = doc.sentences[i];
    const label = `sentences[${i}]`;

    if (!s || typeof s !== "object") {
      errors.push(`${label} is not an object`);
      continue;
    }
    if (typeof s.id !== "string" || !s.id.trim()) {
      errors.push(`${label}.id must be a non-empty string`);
    } else if (seenIds.has(s.id)) {
      errors.push(`duplicate id: ${s.id}`);
    } else {
      seenIds.add(s.id);
    }

    if (typeof s.de !== "string" || !s.de.trim()) {
      errors.push(`${label}.de must be non-empty`);
    }
    if (typeof s.en !== "string" || !s.en.trim()) {
      errors.push(`${label}.en must be non-empty`);
    }
    if (!Array.isArray(s.categories) || s.categories.length === 0) {
      errors.push(`${label}.categories must be a non-empty array`);
    } else {
      let complexityCount = 0;
      for (const tag of s.categories) {
        if (!TAXONOMY.has(tag)) {
          errors.push(`${label} unknown category: ${tag}`);
        }
        if (COMPLEXITY_TAGS.has(tag)) complexityCount += 1;
      }
      if (complexityCount > 1) {
        errors.push(`${label} has ${complexityCount} complexity tags (max 1)`);
      }
    }

    if (!Array.isArray(s.lexiconEntryIds) || s.lexiconEntryIds.length === 0) {
      errors.push(`${label}.lexiconEntryIds must be a non-empty array`);
    } else {
      for (const id of s.lexiconEntryIds) {
        if (!lexiconIds.has(id)) {
          errors.push(`${label} unknown lexiconEntryId: ${id}`);
        }
      }
    }

    for (const banned of ["ease", "interval", "due", "reps", "lapses", "score"]) {
      if (Object.prototype.hasOwnProperty.call(s, banned)) {
        errors.push(`${label} must not include scheduling/score field: ${banned}`);
      }
    }
  }

  return errors;
}

function main() {
  const sentencesPath = path.resolve(process.argv[2] || DEFAULT_SENTENCES);
  const lexicon = loadJson(LEXICON_PATH);
  const lexiconIds = new Set((lexicon.entries || []).map((e) => e.id));
  const doc = loadJson(sentencesPath);
  const errors = validateDocument(doc, lexiconIds);

  if (errors.length) {
    console.error(`FAIL ${sentencesPath} (${errors.length} error(s))`);
    for (const e of errors.slice(0, 40)) console.error(`  - ${e}`);
    if (errors.length > 40) console.error(`  … ${errors.length - 40} more`);
    process.exit(1);
  }

  console.log(
    `OK ${sentencesPath}: schema ${doc.schemaVersion}, ${doc.sentences.length} sentences`,
  );
}

const isMain =
  process.argv[1] &&
  path.resolve(process.argv[1]) === fileURLToPath(import.meta.url);

if (isMain) {
  main();
}
