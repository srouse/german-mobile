#!/usr/bin/env python3
"""Import German Vocabulary Anki package into GermanAppV2/vocabulary.json."""

from __future__ import annotations

import argparse
import json
import re
import sqlite3
import sys
import tempfile
import zipfile
from collections import Counter
from html.parser import HTMLParser
from pathlib import Path

try:
    import zstandard
except ImportError as exc:  # pragma: no cover
    raise SystemExit(
        "Missing dependency 'zstandard'. Install with: python3 -m pip install zstandard"
    ) from exc

REPO_ROOT = Path(__file__).resolve().parents[1]
DEFAULT_APKG = REPO_ROOT / "source" / "German Vocabulary-2026-09-01.apkg"
DEFAULT_OUT = REPO_ROOT / "GermanAppV2" / "vocabulary.json"

NOTE_TYPES = {
    1948372701: "term",
    1948372702: "noun",
    1948372703: "verb",
    1948372704: "preposition",
    1948372705: "conjunction",
    1948372706: "sentence",
    1948372707: "paradigm",
}

FIELD_NAMES = [
    "Prompt",
    "Answer",
    "Card Label",
    "Prompt Hint",
    "Details",
    "Example",
    "Example Translation",
    "Formality",
    "Stable ID",
    "Source Decks",
]

DECK_POS = {
    "adjectives": "adjective",
    "adjectives-3": "adjective",
    "adverbs": "adverb",
    "adverbs-3": "adverb",
    "numbers": "numeral",
    "numbers-to-twenty": "numeral",
    "question-words": "interrogative",
}

ARTICLE_RE = re.compile(r"^(der|die|das)\s+", re.IGNORECASE)
GENDER_CLASS_RE = re.compile(r'class="(masculine|feminine|neuter)"')


class DetailParser(HTMLParser):
    def __init__(self) -> None:
        super().__init__()
        self.rows: list[tuple[str, str]] = []
        self.table: list[tuple[str, str]] = []
        self._capture: str | None = None
        self._buf: list[str] = []
        self._in_th = False
        self._in_td = False
        self._cur_th: str | None = None

    def handle_starttag(self, tag: str, attrs: list[tuple[str, str | None]]) -> None:
        cls = dict(attrs).get("class")
        if tag == "div" and cls in ("label", "value"):
            self._capture = cls
            self._buf = []
        elif tag == "th":
            self._in_th = True
            self._buf = []
        elif tag == "td":
            self._in_td = True
            self._buf = []

    def handle_endtag(self, tag: str) -> None:
        if tag == "div" and self._capture is not None:
            text = " ".join("".join(self._buf).split())
            self.rows.append((self._capture, text))
            self._capture = None
            self._buf = []
        elif tag == "th" and self._in_th:
            self._cur_th = " ".join("".join(self._buf).split())
            self._in_th = False
            self._buf = []
        elif tag == "td" and self._in_td:
            td = " ".join("".join(self._buf).split())
            self.table.append((self._cur_th or "", td))
            self._in_td = False
            self._buf = []

    def handle_data(self, data: str) -> None:
        if self._capture or self._in_th or self._in_td:
            self._buf.append(data)


def strip_html(text: str) -> str:
    if not text:
        return ""
    # Convert common breaks to spaces before stripping tags.
    text = re.sub(r"<\s*br\s*/?\s*>", " ", text, flags=re.IGNORECASE)
    text = re.sub(r"<[^>]+>", " ", text)
    text = text.replace("&nbsp;", " ").replace("&amp;", "&").replace("&lt;", "<").replace("&gt;", ">")
    return " ".join(text.split())


def parse_details(html: str) -> tuple[dict[str, str], list[dict[str, object]]]:
    parser = DetailParser()
    parser.feed(html or "")
    kv: dict[str, str] = {}
    pending: str | None = None
    for kind, value in parser.rows:
        if kind == "label":
            pending = value
        elif kind == "value" and pending is not None:
            kv[pending] = value
            pending = None
    rows = []
    for label, forms_text in parser.table:
        forms = [p.strip() for p in forms_text.split(" · ") if p.strip()]
        rows.append({"label": label, "forms": forms})
    return kv, rows


def split_glosses(prompt: str) -> list[str]:
    parts = re.split(r"[;/]", prompt)
    glosses: list[str] = []
    for part in parts:
        piece = part.strip()
        if not piece:
            continue
        if ("," in piece) and (not re.search(r"[.!?]", piece)):
            comma_parts = [p.strip() for p in piece.split(",") if p.strip()]
            if comma_parts and all(len(p.split()) <= 4 for p in comma_parts):
                glosses.extend(comma_parts)
                continue
        glosses.append(piece)
    # Deduplicate while preserving order
    seen: set[str] = set()
    out: list[str] = []
    for g in glosses:
        if g not in seen:
            seen.add(g)
            out.append(g)
    return out


def topics_from_fields(source_decks: str, anki_tags: str) -> list[str]:
    topics: list[str] = []
    if source_decks.strip():
        topics = [t.strip() for t in source_decks.split(",") if t.strip()]
    else:
        for tag in anki_tags.split():
            if tag.startswith("source::"):
                topics.append(tag[len("source::") :])
    # unique preserve order
    seen: set[str] = set()
    out: list[str] = []
    for t in topics:
        if t not in seen:
            seen.add(t)
            out.append(t)
    return out


def term_pos(topics: list[str]) -> tuple[str, str]:
    votes = {DECK_POS[t] for t in topics if t in DECK_POS}
    if len(votes) == 1:
        return next(iter(votes)), "source-deck"
    return "unspecified", "unspecified"


def build_tags(entry: dict) -> list[str]:
    tags: list[str] = [f"pos:{entry['pos']}"]
    if entry.get("formality"):
        tags.append(f"formality:{entry['formality']}")
    for topic in entry.get("topics", []):
        tags.append(f"topic:{topic}")
    noun = entry.get("noun")
    if noun:
        if noun.get("gender"):
            tags.append(f"gender:{noun['gender']}")
        if noun.get("usage"):
            tags.append(f"noun-usage:{noun['usage']}")
        if noun.get("plural"):
            tags.append("has-plural")
    verb = entry.get("verb")
    if verb:
        if verb.get("verbClass"):
            tags.append(f"verb-class:{verb['verbClass']}")
        if verb.get("prefix"):
            tags.append("has-prefix")
    prep = entry.get("preposition")
    if prep and prep.get("objectCase"):
        tags.append(f"case:{prep['objectCase']}")
    conj = entry.get("conjunction")
    if conj and conj.get("wordOrder"):
        tags.append(f"word-order:{conj['wordOrder']}")
    paradigm = entry.get("paradigm")
    if paradigm and paradigm.get("case"):
        tags.append(f"case:{paradigm['case']}")
    if entry.get("examples"):
        tags.append("has-example")
    # unique preserve order
    seen: set[str] = set()
    out: list[str] = []
    for t in tags:
        if t not in seen:
            seen.add(t)
            out.append(t)
    return out


def omit_empty(d: dict) -> dict:
    return {k: v for k, v in d.items() if v is not None and v != "" and v != [] and v != {}}


def note_to_entry(mid: int, flds: str, anki_tags: str) -> dict:
    parts = flds.split("\x1f")
    while len(parts) < len(FIELD_NAMES):
        parts.append("")
    fields = dict(zip(FIELD_NAMES, parts))

    prompt = strip_html(fields["Prompt"])
    answer_raw = fields["Answer"]
    answer = strip_html(answer_raw)
    details_html = fields["Details"]
    detail_kv, table_rows = parse_details(details_html)
    details_plain = [
        {"label": k, "value": strip_html(v)} for k, v in detail_kv.items()
    ]

    example_de = strip_html(fields["Example"])
    example_en = strip_html(fields["Example Translation"])
    examples: list[dict[str, str]] | None = None
    if example_de or example_en:
        pair: dict[str, str] = {}
        if example_de:
            pair["de"] = example_de
        if example_en:
            pair["en"] = example_en
        examples = [pair]

    formality = fields["Formality"].strip() or None
    stable_id = fields["Stable ID"].strip()
    topics = topics_from_fields(fields["Source Decks"], anki_tags)

    note_kind = NOTE_TYPES[mid]
    entry: dict = {
        "id": stable_id,
        "english": {
            "prompt": prompt,
            "glosses": split_glosses(prompt),
        },
        "german": {"display": answer},
        "formality": formality,
        "topics": topics,
        "examples": examples,
        "details": details_plain or None,
    }

    if note_kind == "term":
        pos, pos_source = term_pos(topics)
        entry.update({"kind": "lexeme", "pos": pos, "posSource": pos_source})
    elif note_kind == "noun":
        gender_m = GENDER_CLASS_RE.search(answer_raw)
        gender = gender_m.group(1) if gender_m else None
        article_m = ARTICLE_RE.match(answer)
        article = article_m.group(1).lower() if article_m else None
        lemma = ARTICLE_RE.sub("", answer).strip() if article_m else answer
        plural = detail_kv.get("Plural")
        usage_raw = detail_kv.get("Usage")
        usage = "plural-only" if usage_raw and usage_raw.strip().lower() == "plural only" else None
        noun = omit_empty(
            {
                "gender": gender,
                "article": article,
                "lemma": lemma,
                "plural": plural,
                "usage": usage,
            }
        )
        entry.update(
            {
                "kind": "lexeme",
                "pos": "noun",
                "posSource": "note-type",
                "noun": noun,
            }
        )
    elif note_kind == "verb":
        past = detail_kv.get("Past / perfect", "")
        auxiliary = None
        participle = None
        if past.startswith("haben "):
            auxiliary = "haben"
            participle = past[len("haben ") :].strip() or None
        elif past.startswith("sein "):
            auxiliary = "sein"
            participle = past[len("sein ") :].strip() or None
        present_raw = detail_kv.get("Present", "")
        present = [p.strip() for p in present_raw.split(" · ") if p.strip()]
        verb = omit_empty(
            {
                "verbClass": detail_kv.get("Type"),
                "present": present,
                "pastPerfect": past or None,
                "auxiliary": auxiliary,
                "participle": participle,
                "prefix": detail_kv.get("Prefix"),
            }
        )
        entry.update(
            {
                "kind": "lexeme",
                "pos": "verb",
                "posSource": "note-type",
                "verb": verb,
            }
        )
    elif note_kind == "preposition":
        direction = detail_kv.get("Direction example")
        direction_tr = detail_kv.get("Translation")
        direction_example = None
        if direction or direction_tr:
            direction_example = omit_empty({"de": direction, "en": direction_tr})
        prep = omit_empty(
            {
                "objectCase": detail_kv.get("Object case"),
                "directionExample": direction_example,
            }
        )
        entry.update(
            {
                "kind": "lexeme",
                "pos": "preposition",
                "posSource": "note-type",
                "preposition": prep,
            }
        )
    elif note_kind == "conjunction":
        conj = omit_empty({"wordOrder": detail_kv.get("Word order")})
        entry.update(
            {
                "kind": "lexeme",
                "pos": "conjunction",
                "posSource": "note-type",
                "conjunction": conj,
            }
        )
    elif note_kind == "sentence":
        entry.update(
            {
                "kind": "sentence",
                "pos": "sentence",
                "posSource": "note-type",
            }
        )
    elif note_kind == "paradigm":
        entry.update(
            {
                "kind": "paradigm",
                "pos": "paradigm",
                "posSource": "note-type",
                "paradigm": omit_empty(
                    {
                        "case": detail_kv.get("Case"),
                        "rows": table_rows or None,
                    }
                ),
            }
        )
    else:  # pragma: no cover
        raise ValueError(f"Unknown note type mid={mid}")

    entry = omit_empty(entry)
    # Keep nested required objects that omit_empty may have dropped if empty? examples/details handled.
    entry["tags"] = build_tags(entry)
    return entry


def extract_db(apkg: Path, dest: Path) -> Path:
    with zipfile.ZipFile(apkg) as zf:
        names = zf.namelist()
        if "collection.anki21b" not in names:
            raise SystemExit(f"Package missing collection.anki21b: {apkg}")
        compressed = zf.read("collection.anki21b")
    dctx = zstandard.ZstdDecompressor()
    with dctx.stream_reader(compressed) as reader:
        data = reader.read()
    dest.write_bytes(data)
    return dest


def load_notes(db_path: Path) -> list[tuple[int, str, str]]:
    con = sqlite3.connect(str(db_path))
    try:
        rows = con.execute("SELECT mid, flds, tags FROM notes ORDER BY id").fetchall()
    finally:
        con.close()
    return [(int(mid), flds, tags) for mid, flds, tags in rows]


def contains_angle(obj) -> bool:
    if isinstance(obj, str):
        return "<" in obj
    if isinstance(obj, dict):
        return any(contains_angle(v) for v in obj.values())
    if isinstance(obj, list):
        return any(contains_angle(v) for v in obj)
    return False


def validate(doc: dict) -> None:
    entries = doc["entries"]
    errors: list[str] = []

    if doc.get("schemaVersion") != 1:
        errors.append(f"schemaVersion={doc.get('schemaVersion')}")
    if doc.get("source", {}).get("noteCount") != 1026:
        errors.append(f"noteCount={doc.get('source', {}).get('noteCount')}")
    if len(entries) != 1026:
        errors.append(f"entry count={len(entries)}")

    ids = [e["id"] for e in entries]
    if len(ids) != len(set(ids)):
        errors.append("duplicate stable ids")

    if contains_angle(entries):
        errors.append("HTML angle brackets remain in entries")

    noun_genders = sum(1 for e in entries if e.get("pos") == "noun" and e.get("noun", {}).get("gender"))
    if noun_genders != 183:
        errors.append(f"noun genders={noun_genders}")

    verb_classes = Counter(
        e.get("verb", {}).get("verbClass") for e in entries if e.get("pos") == "verb"
    )
    expected_verbs = {"regular": 83, "irregular": 53, "separable": 30, "modal": 7}
    for k, v in expected_verbs.items():
        if verb_classes.get(k) != v:
            errors.append(f"verb class {k}={verb_classes.get(k)}")

    prep_cases = sum(1 for e in entries if e.get("pos") == "preposition" and e.get("preposition", {}).get("objectCase"))
    if prep_cases != 24:
        errors.append(f"preposition cases={prep_cases}")

    conj_orders = sum(
        1 for e in entries if e.get("pos") == "conjunction" and e.get("conjunction", {}).get("wordOrder")
    )
    if conj_orders != 21:
        errors.append(f"conjunction word orders={conj_orders}")

    sentences = sum(1 for e in entries if e.get("kind") == "sentence")
    if sentences != 25:
        errors.append(f"sentences={sentences}")

    paradigms = sum(1 for e in entries if e.get("kind") == "paradigm")
    if paradigms != 58:
        errors.append(f"paradigms={paradigms}")

    for e in entries:
        if e.get("pos") == "unspecified" and e.get("posSource") != "unspecified":
            errors.append(f"bad unspecified source for {e.get('id')}")
            break
        if e.get("pos") == "unspecified":
            # must be a term/lexeme without note-type pos
            if e.get("kind") != "lexeme" or e.get("posSource") != "unspecified":
                errors.append(f"unspecified pos not a term: {e.get('id')}")
                break
            if any(t in DECK_POS for t in e.get("topics", [])):
                # only allowed if conflicting votes
                votes = {DECK_POS[t] for t in e.get("topics", []) if t in DECK_POS}
                if len(votes) <= 1:
                    errors.append(f"unspecified pos has voting deck: {e.get('id')}")
                    break

    der_tag = next(
        (
            e
            for e in entries
            if e.get("pos") == "noun" and e.get("german", {}).get("display") == "der Tag"
        ),
        None,
    )
    if not der_tag or der_tag.get("noun", {}).get("gender") != "masculine" or der_tag.get("noun", {}).get("plural") != "die Tage":
        errors.append("fixture der Tag missing/incorrect")

    aufstehen = next(
        (
            e
            for e in entries
            if e.get("pos") == "verb" and e.get("german", {}).get("display") == "aufstehen"
        ),
        None,
    )
    if (
        not aufstehen
        or aufstehen.get("verb", {}).get("verbClass") != "separable"
        or aufstehen.get("verb", {}).get("prefix") != "auf"
    ):
        errors.append("fixture aufstehen missing/incorrect")

    prep_in = next((e for e in entries if e.get("german", {}).get("display") == "in" and e.get("pos") == "preposition"), None)
    if not prep_in or prep_in.get("preposition", {}).get("objectCase") != "dative-or-accusative":
        errors.append("fixture preposition in missing/incorrect")

    und = next((e for e in entries if e.get("german", {}).get("display") == "und" and e.get("pos") == "conjunction"), None)
    if not und or und.get("conjunction", {}).get("wordOrder") != "coordinating":
        errors.append("fixture conjunction und missing/incorrect")

    hallo = next(
        (
            e
            for e in entries
            if e.get("kind") == "sentence"
            and e.get("german", {}).get("display") == "Hallo!"
            and e.get("english", {}).get("prompt") == "Hello!"
        ),
        None,
    )
    if not hallo:
        errors.append("fixture sentence Hallo! missing/incorrect")

    nom_pron = next(
        (
            e
            for e in entries
            if e.get("kind") == "paradigm"
            and "Personal pronouns" in e.get("english", {}).get("prompt", "")
            and "Nominativ" in e.get("english", {}).get("prompt", "")
            and e.get("paradigm", {}).get("case") == "nominative"
            and e.get("paradigm", {}).get("rows")
        ),
        None,
    )
    if not nom_pron:
        errors.append("fixture nominative personal-pronoun paradigm missing/incorrect")

    if errors:
        raise SystemExit("Validation failed:\n- " + "\n- ".join(errors))

    print(
        "Validation OK:",
        f"{len(entries)} entries,",
        f"{noun_genders} noun genders,",
        f"verbs {dict(verb_classes)},",
        f"{prep_cases} prep cases,",
        f"{conj_orders} conj orders,",
        f"{sentences} sentences,",
        f"{paradigms} paradigms",
    )


def import_package(apkg: Path, out: Path) -> dict:
    with tempfile.TemporaryDirectory() as tmp:
        db_path = extract_db(apkg, Path(tmp) / "collection.anki21")
        notes = load_notes(db_path)

    entries = []
    for mid, flds, tags in notes:
        if mid not in NOTE_TYPES:
            continue
        entries.append(note_to_entry(mid, flds, tags))

    doc = {
        "schemaVersion": 1,
        "source": {
            "filename": apkg.name,
            "noteCount": len(entries),
        },
        "entries": entries,
    }
    validate(doc)

    out.parent.mkdir(parents=True, exist_ok=True)
    text = json.dumps(doc, ensure_ascii=False, indent=2) + "\n"
    out.write_text(text, encoding="utf-8")
    return doc


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--apkg", type=Path, default=DEFAULT_APKG)
    parser.add_argument("--out", type=Path, default=DEFAULT_OUT)
    args = parser.parse_args(argv)

    if not args.apkg.is_file():
        raise SystemExit(f"APKG not found: {args.apkg}")

    doc = import_package(args.apkg, args.out)
    print(f"Wrote {args.out} ({doc['source']['noteCount']} entries)")
    return 0


if __name__ == "__main__":
    sys.exit(main())
