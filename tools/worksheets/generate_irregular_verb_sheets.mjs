#!/usr/bin/env node
/**
 * Generate printable irregular-verb singular + Partizip II practice + answer sheets.
 *
 * Selects the first 40 complete irregular verbs in lexicon order.
 *
 * Usage (from repo root):
 *   node tools/worksheets/generate_irregular_verb_sheets.mjs
 */
import fs from "node:fs";
import path from "node:path";
import { fileURLToPath } from "node:url";

const __dirname = path.dirname(fileURLToPath(import.meta.url));
const ROOT = path.resolve(__dirname, "../..");
const LEXICON = path.join(ROOT, "GermanAppV2", "vocabulary.json");
const OUT_DIR = path.join(ROOT, "worksheets", "irregular-verbs-singular-participle");
const PRACTICE_OUT = path.join(OUT_DIR, "practice.html");
const ANSWERS_OUT = path.join(OUT_DIR, "answers.html");
const TOP_N = 40;

const PERSON_PREFIXES = ["ich ", "du ", "er/sie/es "];

function stripPersonPrefix(form, index) {
  const s = String(form || "").trim();
  const prefix = PERSON_PREFIXES[index];
  if (prefix && s.toLowerCase().startsWith(prefix.toLowerCase())) {
    return s.slice(prefix.length).trim();
  }
  return s;
}

function loadTopIrregulars() {
  const raw = JSON.parse(fs.readFileSync(LEXICON, "utf8"));
  const entries = raw.entries ?? raw;
  const verbs = [];

  for (const e of entries) {
    const v = e?.verb;
    if (!v || v.verbClass !== "irregular") continue;
    const infinitive = String(e?.german?.display || "").trim();
    const present = Array.isArray(v.present) ? v.present.map((p) => String(p).trim()) : [];
    const participle = String(v.participle || "").trim();
    if (!infinitive || present.length < 3 || !participle) continue;

    verbs.push({
      infinitive,
      presentSg: [
        stripPersonPrefix(present[0], 0),
        stripPersonPrefix(present[1], 1),
        stripPersonPrefix(present[2], 2),
      ],
      participle,
    });

    if (verbs.length >= TOP_N) break;
  }

  return verbs;
}

function escapeHtml(s) {
  return String(s)
    .replaceAll("&", "&amp;")
    .replaceAll("<", "&lt;")
    .replaceAll(">", "&gt;")
    .replaceAll('"', "&quot;");
}

function sharedCss() {
  return `
    @page { size: letter; margin: 0.35in; }
    * { box-sizing: border-box; }
    html, body { margin: 0; padding: 0; }
    body {
      font-family: "Helvetica Neue", Helvetica, Arial, sans-serif;
      font-size: 8.5pt;
      line-height: 1.15;
      color: #111;
    }
    header {
      margin: 0 0 5pt;
      padding: 0 0 3pt;
      border-bottom: 1px solid #333;
    }
    h1 {
      margin: 0;
      font-size: 11pt;
      font-weight: 700;
    }
    .meta {
      margin: 2pt 0 0;
      font-size: 7pt;
      color: #444;
    }
    table.sheet {
      width: 100%;
      border-collapse: collapse;
      table-layout: fixed;
    }
    table.sheet th,
    table.sheet td {
      padding: 2.5pt 3pt;
      vertical-align: bottom;
      text-align: left;
      white-space: nowrap;
      overflow: visible;
    }
    table.sheet th {
      font-size: 7pt;
      font-weight: 600;
      color: #333;
      border-bottom: 1px solid #999;
      padding-bottom: 3pt;
    }
    table.sheet td {
      border-bottom: 0.5pt solid #ddd;
    }
    table.sheet tr:last-child td {
      border-bottom: none;
    }
    .col-inf { width: 16%; font-weight: 600; }
    .col-ich { width: 18%; }
    .col-du { width: 18%; }
    .col-er { width: 22%; }
    .col-pp { width: 26%; }
    .blank {
      display: block;
      border-bottom: 1px solid #222;
      min-height: 1em;
      width: 100%;
    }
    .form { font-weight: 400; }
    footer {
      margin-top: 6pt;
      font-size: 6.5pt;
      color: #666;
    }
    @media print {
      body { -webkit-print-color-adjust: exact; print-color-adjust: exact; }
      footer { display: none; }
    }
  `;
}

function practiceHtml(verbs, generatedAt) {
  const rows = verbs
    .map(
      (v) => `    <tr>
      <td class="col-inf">${escapeHtml(v.infinitive)}</td>
      <td class="col-ich"><span class="blank"></span></td>
      <td class="col-du"><span class="blank"></span></td>
      <td class="col-er"><span class="blank"></span></td>
      <td class="col-pp"><span class="blank"></span></td>
    </tr>`
    )
    .join("\n");

  return `<!DOCTYPE html>
<html lang="de">
<head>
  <meta charset="utf-8" />
  <title>Irregular Verbs — Singular &amp; Partizip II (Practice)</title>
  <style>${sharedCss()}</style>
</head>
<body>
  <header>
    <h1>Irregular Verbs — Singular Present &amp; Partizip II (Practice)</h1>
    <p class="meta">Infinitive given · write ich / du / er·sie·es / Partizip II. Top ${
      verbs.length
    } irregulars (lexicon order) · generated ${escapeHtml(
      generatedAt
    )} · Print at <strong>100% scale</strong>, margins Minimum</p>
  </header>
  <table class="sheet">
    <thead>
      <tr>
        <th class="col-inf">Infinitiv</th>
        <th class="col-ich">ich</th>
        <th class="col-du">du</th>
        <th class="col-er">er/sie/es</th>
        <th class="col-pp">Partizip II</th>
      </tr>
    </thead>
    <tbody>
${rows}
    </tbody>
  </table>
  <footer>Source: GermanAppV2/vocabulary.json · Regenerate: node tools/worksheets/generate_irregular_verb_sheets.mjs</footer>
</body>
</html>
`;
}

function answersHtml(verbs, generatedAt) {
  const rows = verbs
    .map(
      (v) => `    <tr>
      <td class="col-inf">${escapeHtml(v.infinitive)}</td>
      <td class="col-ich form">${escapeHtml(v.presentSg[0])}</td>
      <td class="col-du form">${escapeHtml(v.presentSg[1])}</td>
      <td class="col-er form">${escapeHtml(v.presentSg[2])}</td>
      <td class="col-pp form">${escapeHtml(v.participle)}</td>
    </tr>`
    )
    .join("\n");

  return `<!DOCTYPE html>
<html lang="de">
<head>
  <meta charset="utf-8" />
  <title>Irregular Verbs — Singular &amp; Partizip II (Answer Key)</title>
  <style>${sharedCss()}</style>
</head>
<body>
  <header>
    <h1>Irregular Verbs — Singular Present &amp; Partizip II (Answer Key)</h1>
    <p class="meta">Same order as practice. Top ${
      verbs.length
    } irregulars (lexicon order) · generated ${escapeHtml(
      generatedAt
    )} · Print at <strong>100% scale</strong>, margins Minimum</p>
  </header>
  <table class="sheet">
    <thead>
      <tr>
        <th class="col-inf">Infinitiv</th>
        <th class="col-ich">ich</th>
        <th class="col-du">du</th>
        <th class="col-er">er/sie/es</th>
        <th class="col-pp">Partizip II</th>
      </tr>
    </thead>
    <tbody>
${rows}
    </tbody>
  </table>
  <footer>Source: GermanAppV2/vocabulary.json · Regenerate: node tools/worksheets/generate_irregular_verb_sheets.mjs</footer>
</body>
</html>
`;
}

function main() {
  if (!fs.existsSync(LEXICON)) {
    console.error(`Lexicon not found: ${LEXICON}`);
    process.exit(1);
  }

  const verbs = loadTopIrregulars();
  console.log(`irregular verbs selected: ${verbs.length}`);
  if (verbs.length === 0) {
    console.error("No complete irregular verbs found.");
    process.exit(1);
  }
  if (verbs.length < TOP_N) {
    console.warn(`Warning: only ${verbs.length} complete irregulars (wanted ${TOP_N}).`);
  }
  console.log(`first: ${verbs[0].infinitive}`);
  console.log(`last: ${verbs[verbs.length - 1].infinitive}`);

  fs.mkdirSync(OUT_DIR, { recursive: true });
  const generatedAt = new Date().toISOString();
  fs.writeFileSync(PRACTICE_OUT, practiceHtml(verbs, generatedAt), "utf8");
  fs.writeFileSync(ANSWERS_OUT, answersHtml(verbs, generatedAt), "utf8");
  console.log(`wrote ${path.relative(ROOT, PRACTICE_OUT)}`);
  console.log(`wrote ${path.relative(ROOT, ANSWERS_OUT)}`);
}

main();
