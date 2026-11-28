#!/usr/bin/env node
/**
 * Upsert candidate sentences into GermanAppV2/example-sentences.json by id.
 *
 * Usage (from repo root):
 *   node tools/example-sentences/merge.mjs path/to/candidates.json
 *
 * Candidates may be `{ "sentences": [...] }` or a bare array.
 */
import fs from "node:fs";
import path from "node:path";
import { fileURLToPath } from "node:url";
import { SCHEMA_VERSION } from "./taxonomy.mjs";
import { validateDocument } from "./validate.mjs";

const __dirname = path.dirname(fileURLToPath(import.meta.url));
const ROOT = path.resolve(__dirname, "../..");
const TARGET_PATH = path.join(ROOT, "GermanAppV2", "example-sentences.json");
const LEXICON_PATH = path.join(ROOT, "GermanAppV2", "vocabulary.json");

function loadJson(filePath) {
  return JSON.parse(fs.readFileSync(filePath, "utf8"));
}

export function mergeSentences(existingDoc, candidates) {
  const byId = new Map();
  for (const s of existingDoc.sentences || []) {
    byId.set(s.id, s);
  }
  let upserted = 0;
  for (const s of candidates) {
    if (!s?.id) continue;
    byId.set(s.id, s);
    upserted += 1;
  }
  return {
    document: {
      schemaVersion: existingDoc.schemaVersion ?? SCHEMA_VERSION,
      sentences: [...byId.values()],
    },
    upserted,
  };
}

function main() {
  const candidatesPath = process.argv[2];
  if (!candidatesPath) {
    console.error("Usage: node tools/example-sentences/merge.mjs path/to/candidates.json");
    process.exit(2);
  }

  const existing = loadJson(TARGET_PATH);
  const raw = loadJson(path.resolve(candidatesPath));
  const candidates = Array.isArray(raw) ? raw : raw.sentences || [];
  const { document, upserted } = mergeSentences(existing, candidates);

  const lexicon = loadJson(LEXICON_PATH);
  const lexiconIds = new Set((lexicon.entries || []).map((e) => e.id));
  const errors = validateDocument(document, lexiconIds);
  if (errors.length) {
    console.error(`Refusing to write: ${errors.length} validation error(s)`);
    for (const e of errors.slice(0, 20)) console.error(`  - ${e}`);
    process.exit(1);
  }

  fs.writeFileSync(TARGET_PATH, JSON.stringify(document, null, 2) + "\n");
  console.log(
    `Merged ${upserted} candidate(s); repository now has ${document.sentences.length} sentences`,
  );
}

const isMain =
  process.argv[1] &&
  path.resolve(process.argv[1]) === fileURLToPath(import.meta.url);

if (isMain) {
  main();
}
