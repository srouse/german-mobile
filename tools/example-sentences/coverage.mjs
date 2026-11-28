#!/usr/bin/env node
/**
 * Coverage report for noun/verb example-sentence links.
 *
 * Usage (from repo root):
 *   node tools/example-sentences/coverage.mjs
 */
import fs from "node:fs";
import path from "node:path";
import { fileURLToPath } from "node:url";
import {
  CORE_FOCI,
  GRAMMAR_FOCUS_TAGS,
  MAX_LINKS,
  MIN_GRAMMAR_FOCI,
  MIN_LINKS,
} from "./taxonomy.mjs";

const __dirname = path.dirname(fileURLToPath(import.meta.url));
const ROOT = path.resolve(__dirname, "../..");
const SENTENCES_PATH = path.join(ROOT, "GermanAppV2", "example-sentences.json");
const LEXICON_PATH = path.join(ROOT, "GermanAppV2", "vocabulary.json");
const REPORT_PATH = path.join(ROOT, "tools", "reports", "example-sentence-coverage.json");

function loadJson(filePath) {
  return JSON.parse(fs.readFileSync(filePath, "utf8"));
}

export function buildCoverage(lexicon, sentencesDoc) {
  const targets = (lexicon.entries || []).filter(
    (e) => e.pos === "noun" || e.pos === "verb",
  );

  const linksByEntry = new Map();
  const fociByEntry = new Map();

  for (const s of sentencesDoc.sentences || []) {
    const foci = (s.categories || []).filter((t) => GRAMMAR_FOCUS_TAGS.has(t));
    for (const id of s.lexiconEntryIds || []) {
      linksByEntry.set(id, (linksByEntry.get(id) || 0) + 1);
      const set = fociByEntry.get(id) || new Set();
      for (const f of foci) set.add(f);
      fociByEntry.set(id, set);
    }
  }

  const underCovered = [];
  const overCovered = [];
  const missingCoreFoci = [];
  const lowVariety = [];
  const byPos = { noun: { ok: 0, under: 0, over: 0 }, verb: { ok: 0, under: 0, over: 0 } };

  for (const entry of targets) {
    const count = linksByEntry.get(entry.id) || 0;
    const foci = fociByEntry.get(entry.id) || new Set();
    const missing = CORE_FOCI.filter((f) => !foci.has(f));
    const variety = foci.size;

    if (count < MIN_LINKS) {
      underCovered.push({ id: entry.id, pos: entry.pos, count });
      byPos[entry.pos].under += 1;
    } else if (count > MAX_LINKS) {
      overCovered.push({ id: entry.id, pos: entry.pos, count });
      byPos[entry.pos].over += 1;
    } else {
      byPos[entry.pos].ok += 1;
    }

    if (missing.length) {
      missingCoreFoci.push({
        id: entry.id,
        pos: entry.pos,
        missing,
        count,
      });
    }
    if (variety < MIN_GRAMMAR_FOCI) {
      lowVariety.push({
        id: entry.id,
        pos: entry.pos,
        variety,
        count,
      });
    }
  }

  return {
    generatedAt: new Date().toISOString(),
    bounds: { minLinks: MIN_LINKS, maxLinks: MAX_LINKS, minGrammarFoci: MIN_GRAMMAR_FOCI },
    totals: {
      targetEntries: targets.length,
      sentences: (sentencesDoc.sentences || []).length,
      underCovered: underCovered.length,
      overCovered: overCovered.length,
      missingCoreFoci: missingCoreFoci.length,
      lowVariety: lowVariety.length,
    },
    byPos,
    underCovered,
    overCovered,
    missingCoreFoci,
    lowVariety,
  };
}

function main() {
  const lexicon = loadJson(LEXICON_PATH);
  const sentences = loadJson(SENTENCES_PATH);
  const report = buildCoverage(lexicon, sentences);

  fs.mkdirSync(path.dirname(REPORT_PATH), { recursive: true });
  fs.writeFileSync(REPORT_PATH, JSON.stringify(report, null, 2) + "\n");

  console.log(
    `Coverage: ${report.totals.sentences} sentences, ` +
      `${report.totals.underCovered} under, ${report.totals.overCovered} over, ` +
      `${report.totals.missingCoreFoci} missing core foci, ` +
      `${report.totals.lowVariety} low variety`,
  );
  console.log(`Wrote ${REPORT_PATH}`);
}

const isMain =
  process.argv[1] &&
  path.resolve(process.argv[1]) === fileURLToPath(import.meta.url);

if (isMain) {
  main();
}
