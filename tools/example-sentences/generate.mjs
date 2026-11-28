#!/usr/bin/env node
/**
 * Generate example-sentence candidates for nouns and/or verbs, then merge.
 *
 * Usage (from repo root):
 *   node tools/example-sentences/generate.mjs
 *   node tools/example-sentences/generate.mjs --pos verb
 *   node tools/example-sentences/generate.mjs --pos noun
 *   node tools/example-sentences/generate.mjs --dry-run
 */
import crypto from "node:crypto";
import fs from "node:fs";
import path from "node:path";
import { fileURLToPath } from "node:url";
import { mergeSentences } from "./merge.mjs";
import { SCHEMA_VERSION } from "./taxonomy.mjs";
import { validateDocument } from "./validate.mjs";

const __dirname = path.dirname(fileURLToPath(import.meta.url));
const ROOT = path.resolve(__dirname, "../..");
const LEXICON_PATH = path.join(ROOT, "GermanAppV2", "vocabulary.json");
const TARGET_PATH = path.join(ROOT, "GermanAppV2", "example-sentences.json");

function loadJson(filePath) {
  return JSON.parse(fs.readFileSync(filePath, "utf8"));
}

function stableId(primaryEntryId, slot) {
  return crypto
    .createHash("sha1")
    .update(`${primaryEntryId}|${slot}`)
    .digest("hex")
    .slice(0, 16);
}

function capitalize(text) {
  const s = String(text || "").trim();
  if (!s) return s;
  return s.charAt(0).toUpperCase() + s.slice(1);
}

function gloss(entry) {
  return (
    entry.english?.prompt ||
    entry.english?.glosses?.[0] ||
    entry.german?.display ||
    "it"
  );
}

/** Prefer a short English verb phrase without leading "to ". */
function enVerb(entry) {
  let g = gloss(entry).trim();
  // "to be able to; can" → "can"
  if (g.includes(";")) g = g.split(";").pop().trim();
  g = g.replace(/^to\s+/i, "").trim();
  return g || gloss(entry);
}

function infinitive(entry) {
  return String(entry.german?.display || "").trim();
}

function parsePresent(entry) {
  const forms = entry.verb?.present || [];
  const ich = forms[0] || `ich ${infinitive(entry)}`;
  const du = forms[1] || `du ${infinitive(entry)}`;
  const er = forms[2] || `er/sie/es ${infinitive(entry)}`;
  const strip = (s) => s.replace(/^(ich|du|er\/sie\/es)\s+/i, "").trim();
  return {
    ichFull: ich,
    duFull: du,
    erFull: er,
    ichVerb: strip(ich),
    duVerb: strip(du),
    erVerb: strip(er),
  };
}

function pastBits(entry) {
  const aux = entry.verb?.auxiliary || "haben";
  const part = entry.verb?.participle || `ge${infinitive(entry)}`;
  return { aux, part };
}

function nounBits(entry) {
  const display = String(entry.german?.display || "").trim();
  const article = entry.noun?.article || display.split(/\s+/)[0] || "das";
  const lemma =
    entry.noun?.lemma || display.replace(/^(der|die|das)\s+/i, "").trim();
  const plural = entry.noun?.plural || `die ${lemma}`;
  const usage = entry.noun?.usage || null;
  const pluralOnly = usage === "plural-only";
  return { display, article, lemma, plural, usage, pluralOnly };
}

function sentence(id, de, en, categories, lexiconEntryIds) {
  return {
    id,
    de: capitalize(de),
    en: capitalize(en),
    categories,
    lexiconEntryIds,
  };
}

function verbCandidates(entry) {
  const id = entry.id;
  const inf = infinitive(entry);
  const en = enVerb(entry);
  const p = parsePresent(entry);
  const { aux, part } = pastBits(entry);
  const isModal = entry.verb?.verbClass === "modal";
  const isSep = entry.verb?.verbClass === "separable";

  let imperativeDe;
  let imperativeEn;
  if (isModal) {
    imperativeDe = `Versuch zu ${inf}!`;
    imperativeEn = `Try to ${en}!`;
  } else if (isSep) {
    // "stehst auf" → "Steh auf jetzt!" is hard; keep conjugated polite form
    imperativeDe = `${capitalize(p.duVerb)} jetzt!`;
    imperativeEn = `${capitalize(en)} now!`;
  } else {
    imperativeDe = `${capitalize(p.duVerb)}!`;
    imperativeEn = `${capitalize(en)}!`;
  }

  const slots = [
    {
      slot: "v-present-1",
      de: `${p.ichFull} jeden Tag.`,
      en: `I ${en} every day.`,
      categories: ["simple", "present"],
    },
    {
      slot: "v-present-2",
      de: `${p.erFull} das oft.`,
      en: `He or she ${en} that often.`,
      categories: ["simple", "present"],
    },
    {
      slot: "v-past-1",
      de: aux === "sein" ? `Ich bin ${part}.` : `Ich habe ${part}.`,
      en: `I have ${en}.`,
      categories: ["simple", "past"],
    },
    {
      slot: "v-past-2",
      de: `Gestern ${aux === "sein" ? "bin" : "habe"} ich ${part}.`,
      en: `Yesterday I ${en}.`,
      categories: ["simple", "past"],
    },
    {
      slot: "v-future-1",
      de: `Ich werde ${inf}.`,
      en: `I will ${en}.`,
      categories: ["simple", "future"],
    },
    {
      slot: "v-future-2",
      de: `Wir werden bald ${inf}.`,
      en: `We will ${en} soon.`,
      categories: ["simple", "future"],
    },
    {
      slot: "v-imperative-1",
      de: imperativeDe,
      en: imperativeEn,
      categories: ["simple", "imperative"],
    },
    {
      slot: "v-modal-1",
      de: isModal ? `${p.ichFull} das jetzt.` : `Ich muss ${inf}.`,
      en: isModal ? `I ${en} that now.` : `I must ${en}.`,
      categories: ["simple", "modal"],
    },
    {
      slot: "v-modal-2",
      de: isModal ? `${p.duFull} das nicht.` : `Du sollst ${inf}.`,
      en: isModal ? `You ${en} not do that.` : `You should ${en}.`,
      categories: ["simple", "modal"],
    },
    {
      slot: "v-hypo-simple",
      de: `Ich würde ${inf}.`,
      en: `I would ${en}.`,
      categories: ["simple", "hypothetical"],
    },
    {
      slot: "v-hypo-complex",
      de: `Wenn ich Zeit hätte, würde ich ${inf}.`,
      en: `If I had time, I would ${en}.`,
      categories: ["complex", "hypothetical"],
    },
    {
      slot: "v-subord",
      de: `Ich freue mich, weil ich ${p.ichVerb}.`,
      en: `I am glad because I ${en}.`,
      categories: ["complex", "subordinating-conjunction", "present"],
    },
    {
      slot: "v-coord",
      de: `Ich ${p.ichVerb}, und du ${p.duVerb} auch.`,
      en: `I ${en}, and you ${en} too.`,
      categories: ["compound", "coordinating-conjunction", "present"],
    },
    {
      slot: "v-future-3",
      de: `Morgen werde ich ${inf}.`,
      en: `Tomorrow I will ${en}.`,
      categories: ["simple", "future"],
    },
    {
      slot: "v-past-3",
      de: `Wir ${aux === "sein" ? "sind" : "haben"} schon ${part}.`,
      en: `We have already ${en}.`,
      categories: ["simple", "past"],
    },
    {
      slot: "v-passive-1",
      de: isModal
        ? `Das wird oft versucht zu ${inf}.`
        : `Das wird oft ${part}.`,
      en: isModal
        ? `That is often tried: to ${en}.`
        : `That is often ${en}.`,
      categories: ["simple", "passive", "present"],
    },
  ];

  return slots.map((s) =>
    sentence(stableId(id, s.slot), s.de, s.en, s.categories, [id]),
  );
}

function nounCandidates(entry) {
  const id = entry.id;
  const en = gloss(entry).replace(/^to\s+/i, "").trim();
  const n = nounBits(entry);
  const subject = n.pluralOnly ? n.display : `${n.article} ${n.lemma}`;
  const be = n.pluralOnly ? "sind" : "ist";
  const was = n.pluralOnly ? "waren" : "war";

  const slots = [
    {
      slot: "n-present-1",
      de: `${subject} ${be} wichtig.`,
      // English mass nouns (e.g. homework) stay singular even when German is plural-only.
      en: `The ${en} is important.`,
      categories: ["simple", "present"],
    },
    {
      slot: "n-present-2",
      de: n.pluralOnly
        ? `Ich mache ${n.display}.`
        : `Ich sehe ${n.article} ${n.lemma}.`,
      en: n.pluralOnly ? `I do the ${en}.` : `I see the ${en}.`,
      categories: ["simple", "present"],
    },
    {
      slot: "n-past-1",
      de: `Ich habe ${subject} gesehen.`,
      en: `I have seen the ${en}.`,
      categories: ["simple", "past"],
    },
    {
      slot: "n-past-2",
      de: `Gestern ${was} ${subject} da.`,
      en: `Yesterday the ${en} was there.`,
      categories: ["simple", "past"],
    },
    {
      slot: "n-future-1",
      de: `Ich werde ${subject} brauchen.`,
      en: `I will need the ${en}.`,
      categories: ["simple", "future"],
    },
    {
      slot: "n-future-2",
      de: `${subject} wird bald da sein.`,
      en: `The ${en} will be there soon.`,
      categories: ["simple", "future"],
    },
    {
      slot: "n-imperative",
      de: n.pluralOnly ? `Mach ${n.display}!` : `Nimm ${subject}!`,
      en: n.pluralOnly ? `Do the ${en}!` : `Take the ${en}!`,
      categories: ["simple", "imperative"],
    },
    {
      slot: "n-modal-1",
      de: `Ich muss ${subject} haben.`,
      en: `I must have the ${en}.`,
      categories: ["simple", "modal"],
    },
    {
      slot: "n-modal-2",
      de: `Du sollst ${subject} mitnehmen.`,
      en: `You should take the ${en} along.`,
      categories: ["simple", "modal"],
    },
    {
      slot: "n-hypo-simple",
      de: `Ich würde ${subject} kaufen.`,
      en: `I would buy the ${en}.`,
      categories: ["simple", "hypothetical"],
    },
    {
      slot: "n-hypo-complex",
      de: `Wenn ich Geld hätte, würde ich ${subject} kaufen.`,
      en: `If I had money, I would buy the ${en}.`,
      categories: ["complex", "hypothetical"],
    },
    {
      slot: "n-subord",
      de: `Ich freue mich, weil ${subject} da ${be}.`,
      en: `I am glad because the ${en} is there.`,
      categories: ["complex", "subordinating-conjunction", "present"],
    },
    {
      slot: "n-coord",
      de: n.pluralOnly
        ? `Ich mache ${n.display}, und du machst sie auch.`
        : `Ich sehe ${subject}, und du siehst ${n.plural}.`,
      en: n.pluralOnly
        ? `I do the ${en}, and you do them too.`
        : `I see the ${en}, and you see ${n.plural}.`,
      categories: ["compound", "coordinating-conjunction", "present"],
    },
    {
      slot: "n-future-3",
      de: `Morgen werde ich ${subject} finden.`,
      en: `Tomorrow I will find the ${en}.`,
      categories: ["simple", "future"],
    },
    {
      slot: "n-past-3",
      de: `Wir haben ${subject} gesucht.`,
      en: `We looked for the ${en}.`,
      categories: ["simple", "past"],
    },
    {
      slot: "n-passive-1",
      de: n.pluralOnly
        ? `${n.display} werden oft gemacht.`
        : `${subject} wird oft gebraucht.`,
      en: n.pluralOnly
        ? `The ${en} is often done.`
        : `The ${en} is often needed.`,
      categories: ["simple", "passive", "present"],
    },
  ];

  // Plural-only future-2: "Die Hausaufgaben werden …"
  if (n.pluralOnly) {
    slots[5] = {
      slot: "n-future-2",
      de: `${n.display} werden bald fertig sein.`,
      en: `The ${en} will be done soon.`,
      categories: ["simple", "future"],
    };
  }

  return slots.map((s) =>
    sentence(stableId(id, s.slot), s.de, s.en, s.categories, [id]),
  );
}

function parseArgs(argv) {
  let pos = null;
  let dryRun = false;
  for (let i = 2; i < argv.length; i++) {
    if (argv[i] === "--pos") pos = argv[++i];
    else if (argv[i] === "--dry-run") dryRun = true;
  }
  return { pos, dryRun };
}

function main() {
  const { pos, dryRun } = parseArgs(process.argv);
  const lexicon = loadJson(LEXICON_PATH);
  const lexiconIds = new Set((lexicon.entries || []).map((e) => e.id));

  const targets = (lexicon.entries || []).filter((e) => {
    if (pos) return e.pos === pos;
    return e.pos === "noun" || e.pos === "verb";
  });

  const candidates = [];
  for (const entry of targets) {
    if (entry.pos === "verb") candidates.push(...verbCandidates(entry));
    else if (entry.pos === "noun") candidates.push(...nounCandidates(entry));
  }

  const existing = dryRun
    ? { schemaVersion: SCHEMA_VERSION, sentences: [] }
    : loadJson(TARGET_PATH);
  // Full regenerate for selected POS: drop existing links for those entry ids first
  const targetIds = new Set(targets.map((t) => t.id));
  const retained = (existing.sentences || []).filter(
    (s) => !(s.lexiconEntryIds || []).some((id) => targetIds.has(id)),
  );
  const base = { schemaVersion: SCHEMA_VERSION, sentences: retained };
  const { document, upserted } = mergeSentences(base, candidates);
  const errors = validateDocument(document, lexiconIds);
  if (errors.length) {
    console.error(`Generation produced ${errors.length} validation error(s)`);
    for (const e of errors.slice(0, 30)) console.error(`  - ${e}`);
    process.exit(1);
  }

  if (dryRun) {
    console.log(
      `Dry run: would upsert ${upserted} sentences for ${targets.length} entries; total ${document.sentences.length}`,
    );
    return;
  }

  fs.writeFileSync(TARGET_PATH, JSON.stringify(document, null, 2) + "\n");
  console.log(
    `Generated/merged ${upserted} sentences for ${targets.length} ${pos || "noun+verb"} entries; repository has ${document.sentences.length}`,
  );
}

main();
