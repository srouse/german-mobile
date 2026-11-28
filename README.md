# GermanAppV2 — commands

Run from the repo root.

### App (iPhone)
```bash
./bin/run-device
```

### App (Mac)
```bash
./bin/run-mac
```

### Vocabulary
```bash
python3 tools/import_anki_vocabulary.py
# optional: --apkg /path/to/deck.apkg --out GermanAppV2/vocabulary.json

node tools/retag_lexicon_pos.mjs   # high-level POS pass; writes tools/reports/lexicon-pos-review.json

node tools/example-sentences/generate.mjs   # rebuild example-sentences.json for nouns+verbs
node tools/example-sentences/validate.mjs
node tools/example-sentences/coverage.mjs   # tools/reports/example-sentence-coverage.json
```

### Worksheets
```bash
node tools/worksheets/generate_noun_sheets.mjs              # noun gender/plural HTML
node tools/worksheets/generate_irregular_verb_sheets.mjs    # top-40 irregular verb HTML
node tools/worksheets/serve.mjs                            # preview at http://127.0.0.1:4173
```
