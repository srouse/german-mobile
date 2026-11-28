#!/usr/bin/env node
/**
 * Generate printable noun gender/plural practice + answer sheets from vocabulary.json.
 *
 * Usage (from repo root):
 *   node tools/worksheets/generate_noun_sheets.mjs
 */
import fs from "node:fs";
import path from "node:path";
import { fileURLToPath } from "node:url";

const __dirname = path.dirname(fileURLToPath(import.meta.url));
const ROOT = path.resolve(__dirname, "../..");
const LEXICON = path.join(ROOT, "GermanAppV2", "vocabulary.json");
const OUT_DIR = path.join(ROOT, "worksheets", "nouns-gender-plural");
const PRACTICE_OUT = path.join(OUT_DIR, "practice.html");
const ANSWERS_OUT = path.join(OUT_DIR, "answers.html");

function loadNouns() {
  const raw = JSON.parse(fs.readFileSync(LEXICON, "utf8"));
  const entries = raw.entries ?? raw;
  const nouns = entries
    .filter((e) => e?.pos === "noun" && e?.noun?.lemma)
    .map((e) => {
      const n = e.noun;
      const pluralOnly =
        n.usage === "plural-only" ||
        n.usage === "pluralOnly" ||
        (Array.isArray(e.details) &&
          e.details.some(
            (d) =>
              String(d.label || "").toLowerCase() === "usage" &&
              String(d.value || "").toLowerCase().includes("plural only")
          ));
      return {
        lemma: String(n.lemma).trim(),
        article: String(n.article || "").trim(),
        plural: String(n.plural || "").trim(),
        gender: String(n.gender || "").trim(),
        pluralOnly: Boolean(pluralOnly),
      };
    });

  nouns.sort((a, b) =>
    a.lemma.localeCompare(b.lemma, "de", { sensitivity: "base" })
  );
  return nouns;
}

function escapeHtml(s) {
  return String(s)
    .replaceAll("&", "&amp;")
    .replaceAll("<", "&lt;")
    .replaceAll(">", "&gt;")
    .replaceAll('"', "&quot;");
}

function sharedCss(rowCount) {
  // Grid fills down each column then across — more reliable in Chrome print than CSS columns.
  const rows = Math.max(1, rowCount);
  return `
    @page { size: letter; margin: 0.4in; }
    * { box-sizing: border-box; }
    html, body { margin: 0; padding: 0; }
    body {
      font-family: "Helvetica Neue", Helvetica, Arial, sans-serif;
      font-size: 8pt;
      line-height: 1.2;
      color: #111;
    }
    header {
      margin: 0 0 6pt;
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
    .sheet {
      display: grid;
      grid-template-columns: repeat(3, 1fr);
      grid-template-rows: repeat(${rows}, auto);
      grid-auto-flow: column;
      column-gap: 14pt;
      row-gap: 1.5pt;
      width: 100%;
    }
    .row {
      display: flex;
      align-items: baseline;
      gap: 0.3em;
      min-width: 0;
      line-height: 1.2;
    }
    .blank-article {
      flex: 0 0 1.8em;
      border-bottom: 1px solid #222;
      height: 1em;
    }
    .lemma {
      flex: 0 0 auto;
      font-weight: 600;
      white-space: nowrap;
    }
    .blank-plural {
      flex: 1 1 auto;
      min-width: 2em;
      border-bottom: 1px solid #222;
      height: 1em;
    }
    .article { flex: 0 0 auto; font-weight: 600; }
    .plural {
      flex: 0 0 auto;
      white-space: nowrap;
    }
    .tag { font-size: 6.5pt; color: #555; font-weight: 400; }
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

function practiceHtml(nouns, generatedAt) {
  const perCol = Math.ceil(nouns.length / 3);
  const rows = nouns
    .map(
      (n) =>
        `<div class="row"><span class="blank-article"></span><span class="lemma">${escapeHtml(
          n.lemma
        )}</span><span class="blank-plural"></span></div>`
    )
    .join("\n");

  return `<!DOCTYPE html>
<html lang="de">
<head>
  <meta charset="utf-8" />
  <title>Nouns — Gender &amp; Plural (Practice)</title>
  <style>${sharedCss(perCol)}</style>
</head>
<body>
  <header>
    <h1>Nouns — Gender &amp; Plural (Practice)</h1>
    <p class="meta">Article blank · lemma · plural blank. ${nouns.length} nouns · generated ${escapeHtml(
      generatedAt
    )} · Print at <strong>100% scale</strong>, margins Minimum</p>
  </header>
  <div class="sheet">
${rows}
  </div>
  <footer>Source: GermanAppV2/vocabulary.json · Regenerate: node tools/worksheets/generate_noun_sheets.mjs</footer>
</body>
</html>
`;
}

function answersHtml(nouns, generatedAt) {
  const perCol = Math.ceil(nouns.length / 3);
  const rows = nouns
    .map((n) => {
      const tag = n.pluralOnly
        ? `<span class="tag">(plural only)</span>`
        : "";
      return `<div class="row"><span class="article">${escapeHtml(
        n.article || "—"
      )}</span><span class="lemma">${escapeHtml(
        n.lemma
      )}</span><span class="plural">${escapeHtml(
        n.plural || "—"
      )}</span>${tag}</div>`;
    })
    .join("\n");

  return `<!DOCTYPE html>
<html lang="de">
<head>
  <meta charset="utf-8" />
  <title>Nouns — Gender &amp; Plural (Answer Key)</title>
  <style>${sharedCss(perCol)}</style>
</head>
<body>
  <header>
    <h1>Nouns — Gender &amp; Plural (Answer Key)</h1>
    <p class="meta">Same order as practice. ${nouns.length} nouns · generated ${escapeHtml(
      generatedAt
    )} · Print at <strong>100% scale</strong>, margins Minimum</p>
  </header>
  <div class="sheet">
${rows}
  </div>
  <footer>Source: GermanAppV2/vocabulary.json · Regenerate: node tools/worksheets/generate_noun_sheets.mjs</footer>
</body>
</html>
`;
}

function main() {
  if (!fs.existsSync(LEXICON)) {
    console.error(`Lexicon not found: ${LEXICON}`);
    process.exit(1);
  }

  const nouns = loadNouns();
  console.log(`nouns with lemma: ${nouns.length}`);
  if (nouns.length === 0) {
    console.error("No nouns found.");
    process.exit(1);
  }

  fs.mkdirSync(OUT_DIR, { recursive: true });
  const generatedAt = new Date().toISOString();
  fs.writeFileSync(PRACTICE_OUT, practiceHtml(nouns, generatedAt), "utf8");
  fs.writeFileSync(ANSWERS_OUT, answersHtml(nouns, generatedAt), "utf8");
  console.log(`wrote ${path.relative(ROOT, PRACTICE_OUT)}`);
  console.log(`wrote ${path.relative(ROOT, ANSWERS_OUT)}`);
}

main();
