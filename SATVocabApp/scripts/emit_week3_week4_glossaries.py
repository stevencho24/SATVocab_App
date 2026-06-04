#!/usr/bin/env python3
"""Build ExerciseData/week3_glossary.json and week4_glossary.json from week3.jsonl / week4.jsonl."""

import json
from pathlib import Path

SCRIPT_DIR = Path(__file__).resolve().parent
APP_DIR = SCRIPT_DIR.parent
DATA_DIR = APP_DIR / "ExerciseData"


def load_jsonl(path):
    rows = []
    with open(path, "r", encoding="utf-8") as f:
        for line in f:
            line = line.strip()
            if not line:
                continue
            rows.append(json.loads(line))
    return rows


def emit_week(rows, description, out_path):
    definitions = {}
    context_sentences = {}
    for row in rows:
        w = row["w"]
        definitions[w] = row["d"]
        v = row["v"]
        if len(v) != 6:
            raise SystemExit(f"{w}: expected 6 variants, got {len(v)}")
        context_sentences[w] = {str(i + 1): v[i] for i in range(6)}
    obj = {"description": description, "definitions": definitions, "contextSentences": context_sentences}
    out_path.parent.mkdir(parents=True, exist_ok=True)
    with open(out_path, "w", encoding="utf-8") as f:
        json.dump(obj, f, indent=2, ensure_ascii=False)
        f.write("\n")
    print(f"Wrote {out_path} ({len(definitions)} words)")


def main():
    emit_week(
        load_jsonl(SCRIPT_DIR / "week3.jsonl"),
        "Definitions and numbered context sentences (1–6) for Week 3 words (Day 15–19 batches). "
        "Slot 1 is first exposure; slots 2–6 rotate for review batches in generated exercises. "
        "Meaning questions use other words' definitions as wrong options. Context sentences use _____ as the blank.",
        DATA_DIR / "week3_glossary.json",
    )
    emit_week(
        load_jsonl(SCRIPT_DIR / "week4.jsonl"),
        "Definitions and numbered context sentences (1–6) for Week 4 words (Day 22–26 batches). "
        "Slot 1 is first exposure; slots 2–6 rotate for review batches in generated exercises. "
        "Meaning questions use other words' definitions as wrong options. Context sentences use _____ as the blank.",
        DATA_DIR / "week4_glossary.json",
    )


if __name__ == "__main__":
    main()
