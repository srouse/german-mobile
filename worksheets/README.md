# Worksheets

Printable practice sheets generated from `GermanAppV2/vocabulary.json`.

Each worksheet lives in its own folder:

```
worksheets/
  nouns-gender-plural/
    practice.html
    answers.html
  irregular-verbs-singular-participle/
    practice.html
    answers.html
```

## Preview in the browser

From the repo root:

```bash
node tools/worksheets/serve.mjs
```

That starts a tiny local server on [http://127.0.0.1:4173](http://127.0.0.1:4173) and opens it. The home page lists every worksheet folder with links to practice and answer sheets.

Optional port:

```bash
WORKSHEETS_PORT=5000 node tools/worksheets/serve.mjs
```

## Noun gender & plural

| File | Purpose |
|------|---------|
| `nouns-gender-plural/practice.html` | Blank for article, lemma, blank for plural |
| `nouns-gender-plural/answers.html` | Answer key (same order) |

### Regenerate

```bash
node tools/worksheets/generate_noun_sheets.mjs
```

No npm install required.

## Irregular verbs — singular present & Partizip II

Top **40** irregular verbs in **lexicon order** (first complete irregular entries in `vocabulary.json`: infinitive + 3 singular present forms + Partizip II). Starts with `sein`, `haben`, …

| File | Purpose |
|------|---------|
| `irregular-verbs-singular-participle/practice.html` | Infinitive shown; blanks for ich / du / er·sie·es / Partizip II |
| `irregular-verbs-singular-participle/answers.html` | Answer key (same order) |

### Regenerate

```bash
node tools/worksheets/generate_irregular_verb_sheets.mjs
```

No npm install required.

### Print / PDF

With the preview server running, open a sheet → **File → Print** (or Save as PDF).

For a readable single page in Chrome:
1. **Scale:** **100%** (not “Fit to page” — that makes everything tiny)  
2. **Margins:** **Minimum**  
3. Turn off **Headers and footers** if you don’t want the URL/date line
