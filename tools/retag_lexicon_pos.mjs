#!/usr/bin/env node
/**
 * Post-import high-level POS classification for GermanAppV2/vocabulary.json.
 *
 * Usage (from repo root):
 *   node tools/retag_lexicon_pos.mjs
 */
import fs from "node:fs";
import path from "node:path";
import { fileURLToPath } from "node:url";

const __dirname = path.dirname(fileURLToPath(import.meta.url));
const ROOT = path.resolve(__dirname, "..");
const LEXICON_PATH = path.join(ROOT, "GermanAppV2", "vocabulary.json");
const REPORT_PATH = path.join(ROOT, "tools", "reports", "lexicon-pos-review.json");

const PROFILE_POS = new Set([
  "noun",
  "verb",
  "preposition",
  "conjunction",
  "sentence",
  "paradigm",
]);

const ROOT_POS = new Set([
  "noun",
  "verb",
  "adjective",
  "adverb",
  "numeral",
  "preposition",
  "conjunction",
  "interrogative",
  "sentence",
  "paradigm",
  "unspecified",
]);

const MODALS = new Set([
  "können",
  "müssen",
  "dürfen",
  "sollen",
  "wollen",
  "mögen",
]);

const ARTICLE_GENDER = {
  der: "masculine",
  die: "feminine",
  das: "neuter",
};

function countPos(entries) {
  const c = {};
  for (const e of entries) {
    const p = e.pos || "unspecified";
    c[p] = (c[p] || 0) + 1;
  }
  return c;
}

function stripPosTags(tags) {
  return (tags || []).filter((t) => !String(t).startsWith("pos:"));
}

function ensureTag(tags, tag) {
  if (!tags.includes(tag)) tags.push(tag);
}

function removeTagPrefix(tags, prefix) {
  return tags.filter((t) => !String(t).startsWith(prefix));
}

function headword(entry) {
  const display = String(entry?.german?.display || "").trim();
  const first = display.split(/\s+/)[0] || "";
  return first.toLowerCase();
}

function parseArticleNoun(display) {
  const text = String(display || "").trim();
  // Reject sentence-like punctuation (allow hyphen inside lemma tokens).
  if (/[.!?…]/.test(text)) return null;
  const m = text.match(/^(der|die|das)\s+(.+)$/i);
  if (!m) return null;
  const article = m[1].toLowerCase();
  const lemma = m[2].trim();
  if (!lemma) return null;
  // Avoid obvious verb phrases after article (rare); require lemma to start with a letter.
  if (!/^[\p{L}]/u.test(lemma)) return null;
  return {
    article,
    gender: ARTICLE_GENDER[article],
    lemma,
  };
}

function existingPlural(entry) {
  if (entry?.noun?.plural) return String(entry.noun.plural).trim();
  const details = entry?.details || [];
  for (const d of details) {
    if (String(d.label || "").toLowerCase() === "plural" && d.value) {
      return String(d.value).trim();
    }
  }
  return undefined;
}

function isModalHead(entry) {
  const inf = entry?.verb?.infinitive;
  if (inf && MODALS.has(String(inf).toLowerCase())) return true;
  const display = String(entry?.german?.display || "").trim().toLowerCase();
  if (MODALS.has(display)) return true;
  // "können — …" style
  const first = display.split(/\s+/)[0]?.replace(/[.,;:!?]/g, "");
  return MODALS.has(first);
}

function applyModalClass(entry) {
  entry.pos = "verb";
  if (!entry.verb || typeof entry.verb !== "object") {
    entry.verb = {};
  }
  entry.verb.verbClass = "modal";
  let tags = stripPosTags(entry.tags || []);
  tags = removeTagPrefix(tags, "verb-class:");
  ensureTag(tags, "verb-class:modal");
  ensureTag(tags, "pos:verb");
  entry.tags = tags;
  if (!entry.posSource || entry.posSource === "unspecified") {
    entry.posSource = "classification";
  }
}

function enrichNoun(entry, parsed) {
  const plural = existingPlural(entry);
  const noun = {
    ...(entry.noun || {}),
    gender: entry.noun?.gender || parsed.gender,
    article: entry.noun?.article || parsed.article,
    lemma: entry.noun?.lemma || parsed.lemma,
  };
  if (plural) noun.plural = plural;
  else delete noun.plural;
  if (entry.noun?.usage) noun.usage = entry.noun.usage;
  entry.noun = noun;
}

function setPos(entry, pos, source = "classification") {
  entry.pos = pos;
  if (!PROFILE_POS.has(pos) || entry.posSource === "unspecified" || !entry.posSource) {
    entry.posSource = source;
  }
  let tags = stripPosTags(entry.tags || []);
  ensureTag(tags, `pos:${pos}`);
  // Gender tags if noun
  if (pos === "noun" && entry.noun?.gender) {
    tags = tags.filter((t) => !String(t).startsWith("gender:"));
    ensureTag(tags, `gender:${entry.noun.gender}`);
  }
  entry.tags = tags;
}

function classifyEntry(entry) {
  const notes = [];
  const originalPos = entry.pos || "unspecified";

  // 1) Preserve profile POS (may still mark modal class on verbs).
  if (PROFILE_POS.has(originalPos) && originalPos !== "verb") {
    setPos(entry, originalPos, entry.posSource || "note-type");
    return { changed: entry.pos !== originalPos, notes, confidence: "high" };
  }

  if (originalPos === "verb" || (originalPos === "unspecified" && isModalHead(entry))) {
    if (isModalHead(entry) || entry?.verb?.verbClass === "modal") {
      const already =
        entry.pos === "verb" &&
        entry?.verb?.verbClass === "modal" &&
        (entry.tags || []).includes("verb-class:modal") &&
        (entry.tags || []).includes("pos:verb");
      applyModalClass(entry);
      return { changed: !already, notes, confidence: "high" };
    }
    if (originalPos === "verb") {
      setPos(entry, "verb", entry.posSource || "note-type");
      return { changed: false, notes, confidence: "high" };
    }
  }

  // Keep confident non-profile POS from import.
  if (
    originalPos !== "unspecified" &&
    ROOT_POS.has(originalPos) &&
    !PROFILE_POS.has(originalPos)
  ) {
    setPos(entry, originalPos, entry.posSource || "source-deck");
    return { changed: false, notes, confidence: "high" };
  }

  // 2) Unspecified → article noun
  if (originalPos === "unspecified" || !originalPos) {
    const parsed = parseArticleNoun(entry?.german?.display);
    if (parsed) {
      enrichNoun(entry, parsed);
      setPos(entry, "noun", "classification");
      return { changed: true, notes, confidence: "high" };
    }
    return {
      changed: false,
      notes: ["no confident rule"],
      confidence: "low",
    };
  }

  return { changed: false, notes, confidence: "high" };
}

function main() {
  if (!fs.existsSync(LEXICON_PATH)) {
    console.error(`Missing lexicon: ${LEXICON_PATH}`);
    process.exit(1);
  }

  const raw = JSON.parse(fs.readFileSync(LEXICON_PATH, "utf8"));
  const entries = raw.entries;
  if (!Array.isArray(entries)) {
    console.error("Lexicon has no entries array");
    process.exit(1);
  }

  const before = countPos(entries);
  console.log("POS before:", before);

  const review = [];
  let changedCount = 0;

  for (const entry of entries) {
    const beforePos = entry.pos;
    const result = classifyEntry(entry);
    if (result.changed || beforePos !== entry.pos) changedCount += 1;

    // Normalize pos tag even when unchanged.
    if (entry.pos && ROOT_POS.has(entry.pos)) {
      let tags = stripPosTags(entry.tags || []);
      ensureTag(tags, `pos:${entry.pos}`);
      if (entry.pos === "verb" && entry?.verb?.verbClass === "modal") {
        tags = removeTagPrefix(tags, "verb-class:");
        ensureTag(tags, "verb-class:modal");
      }
      entry.tags = tags;
    }

    if (entry.pos === "unspecified" || result.confidence === "low") {
      review.push({
        id: entry.id,
        pos: entry.pos,
        german: entry?.german?.display || "",
        english: entry?.english?.prompt || "",
        topics: entry.topics || [],
        reason: result.notes.join("; ") || "unspecified",
      });
    }
  }

  const after = countPos(entries);
  console.log("POS after:", after);
  console.log(`entries touched/normalized with pos changes: ${changedCount}`);
  console.log(`review leftovers: ${review.length}`);

  fs.writeFileSync(LEXICON_PATH, JSON.stringify(raw, null, 2) + "\n", "utf8");
  fs.mkdirSync(path.dirname(REPORT_PATH), { recursive: true });
  const report = {
    generatedAt: new Date().toISOString(),
    before,
    after,
    reviewCount: review.length,
    review,
  };
  fs.writeFileSync(REPORT_PATH, JSON.stringify(report, null, 2) + "\n", "utf8");
  console.log(`wrote ${path.relative(ROOT, LEXICON_PATH)}`);
  console.log(`wrote ${path.relative(ROOT, REPORT_PATH)}`);
}

main();
