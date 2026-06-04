#!/usr/bin/env python3
"""
Generate ExerciseData JSON for calendar Week 2 (global days 8–14).
Uses week2_glossary.json: contextSentences may be flat (legacy) or {"1":...,"6":...}.
Review batches: each word's context question uses variants 2–6 in order across days,
then wraps 2,3,4,5,6,1,... New batches always use variant 1 for context items.

Merge step: combines week2_sentence_variants_extra.json into week2_glossary.json once.

Run from repo root:
  python3 SATVocabApp/scripts/generate_week2_exercises.py
"""

import json
import random
import re
from collections import defaultdict
from pathlib import Path

SCRIPT_DIR = Path(__file__).resolve().parent
APP_DIR = SCRIPT_DIR.parent
DATA_DIR = APP_DIR / "ExerciseData"
SCHEDULE_PATH = APP_DIR / "vocab_schedule_25_weeks.json"
ASSIGNMENTS_PATH = APP_DIR / "vocab_day_assignments.json"
GLOSSARY_PATH = DATA_DIR / "week2_glossary.json"
EXTRA_VARIANTS_PATH = SCRIPT_DIR / "week2_sentence_variants_extra.json"
# Day 8 reviews batch "Day 5" (week 1); bridge file supplies those words until week1_glossary matches assignments.
BRIDGE_GLOSSARY_PATH = DATA_DIR / "week1_bridge_day5.json"

SHUFFLE_SEED = 12345
WEEK2_DAY_START = 8
WEEK2_DAY_END = 14

REVIEW_VARIANT_CYCLE = [2, 3, 4, 5, 6, 1]


def load_json(path):
    with open(path, "r", encoding="utf-8") as f:
        return json.load(f)


def save_json(path, obj):
    with open(path, "w", encoding="utf-8") as f:
        json.dump(obj, f, indent=2, ensure_ascii=False)
        f.write("\n")


def merge_bridge_into(base, bridge):
    """Merge bridge definitions/context into base; base keys win on collision."""
    if not bridge:
        return base
    out = {
        "description": base.get("description", ""),
        "definitions": {**bridge.get("definitions", {}), **base.get("definitions", {})},
        "contextSentences": {**bridge.get("contextSentences", {}), **base.get("contextSentences", {})},
    }
    return out


def merge_glossary_variants():
    """Nest contextSentences 1–6 using existing strings as '1' and extras as 2–6."""
    glossary = load_json(GLOSSARY_PATH)
    extra = load_json(EXTRA_VARIANTS_PATH)
    cs = glossary.get("contextSentences", {})
    sample = next(iter(cs.values()), None)
    if isinstance(sample, dict):
        print("week2_glossary.json already has nested contextSentences; skip merge.")
        return glossary

    for word, s1 in list(cs.items()):
        if word not in extra:
            raise SystemExit(f"Missing extra variants for word: {word}")
        variants = extra[word]
        if len(variants) != 5:
            raise SystemExit(f"Word {word}: expected 5 extra sentences, got {len(variants)}")
        cs[word] = {"1": s1, **{str(i + 2): variants[i] for i in range(5)}}

    glossary["contextSentences"] = cs
    glossary["description"] = (
        "Definitions and numbered context sentences (1–6) for Week 2 words (Day 8–12 batches). "
        "Slot 1 is first exposure; slots 2–6 rotate for review batches in generated Day8–Day14 exercises. "
        "Meaning questions use other words' definitions as wrong options. Context sentences use _____ as the blank."
    )
    save_json(GLOSSARY_PATH, glossary)
    print("Merged week2_sentence_variants_extra.json -> week2_glossary.json")
    return glossary


def get_new_and_review_words(schedule, assignments, day_num):
    days = {d["day"]: d for d in schedule["days"]}
    if day_num not in days:
        return [], []
    d = days[day_num]
    new_words = []
    for batch in d["newBatches"]:
        if batch in assignments:
            new_words.extend(assignments[batch])
    review_words = []
    for batch in d["reviewBatches"]:
        if batch in assignments:
            review_words.extend(assignments[batch])
    return new_words, review_words


def capitalize_sentences(text):
    if not text or not text.strip():
        return text
    text = text.strip()
    parts = re.split(r"(?<=[.!?])\s+", text)
    result = []
    for part in parts:
        part = part.strip()
        if not part:
            result.append(part)
            continue
        result.append(part[0].upper() + part[1:] if len(part) > 1 else part.upper())
    return " ".join(result)


def get_context_sentence(glossary, word, variant):
    raw = glossary["contextSentences"][word]
    if isinstance(raw, dict):
        return raw[str(variant)]
    if variant != 1:
        raise ValueError(f"Legacy glossary string for {word} but variant {variant} requested")
    return raw


def build_meaning_question(word, definition, pool_definitions, rng):
    others = [defn for w, defn in pool_definitions if w != word]
    if len(others) < 3:
        others = (others * 4)[:3]
    choices = [definition] + rng.sample(others, 3)
    rng.shuffle(choices)
    correct_index = choices.index(definition)
    return {
        "question": f"{word} most nearly means:",
        "choices": choices,
        "correctIndex": correct_index,
        "definition": definition,
        "word": word,
    }


def build_context_question(word, sentence, definition, pool_words, rng, context_variant):
    display_sentence = sentence.replace("_____", "______")
    others = [w for w in pool_words if w != word]
    if len(others) < 3:
        others = (others * 4)[:3]
    choices = [word] + rng.sample(others, 3)
    rng.shuffle(choices)
    correct_index = choices.index(word)
    q = {
        "question": display_sentence,
        "choices": choices,
        "correctIndex": correct_index,
        "definition": definition,
        "word": word,
        "contextVariant": context_variant,
    }
    return q


def apply_capitalization(q):
    q["question"] = capitalize_sentences(q["question"])
    q["choices"] = [capitalize_sentences(c) for c in q["choices"]]
    return q


def generate_questions_for_words(
    words,
    glossary,
    rng,
    meaning_definitions_pool,
    context_words_pool,
    *,
    is_review,
    review_counts,
):
    definitions = glossary["definitions"]
    questions = []
    for i, word in enumerate(words):
        if word not in definitions:
            continue
        definition = definitions[word]
        if i % 2 == 0:
            q = build_meaning_question(word, definition, meaning_definitions_pool, rng)
        else:
            if is_review:
                review_counts[word] += 1
                k = review_counts[word]
                variant = REVIEW_VARIANT_CYCLE[(k - 1) % len(REVIEW_VARIANT_CYCLE)]
            else:
                variant = 1
            sentence = get_context_sentence(glossary, word, variant)
            q = build_context_question(
                word, sentence, definition, context_words_pool, rng, variant
            )
        questions.append(apply_capitalization(q))
    return questions


def generate_day(day_num, new_words, review_words, glossary, rng, review_counts):
    definitions = glossary["definitions"]
    all_words = new_words + review_words
    new_definitions = [(w, definitions[w]) for w in new_words if w in definitions]
    all_definitions = [(w, definitions[w]) for w in all_words if w in definitions]

    new_questions = generate_questions_for_words(
        new_words,
        glossary,
        rng,
        new_definitions,
        new_words,
        is_review=False,
        review_counts=review_counts,
    )
    review_questions = generate_questions_for_words(
        review_words,
        glossary,
        rng,
        all_definitions,
        all_words,
        is_review=True,
        review_counts=review_counts,
    )

    rng.shuffle(new_questions)
    rng.shuffle(review_questions)
    return new_questions + review_questions


def write_json(day_num, questions, path):
    obj = {"day": day_num, "questions": questions}
    path.parent.mkdir(parents=True, exist_ok=True)
    with open(path, "w", encoding="utf-8") as f:
        json.dump(obj, f, indent=2, ensure_ascii=False)
        f.write("\n")


def main():
    merge_glossary_variants()
    glossary = load_json(GLOSSARY_PATH)
    if BRIDGE_GLOSSARY_PATH.exists():
        bridge = load_json(BRIDGE_GLOSSARY_PATH)
        glossary = merge_bridge_into(glossary, bridge)
    schedule = load_json(SCHEDULE_PATH)
    assignments = load_json(ASSIGNMENTS_PATH)

    review_counts = defaultdict(int)

    for day_num in range(WEEK2_DAY_START, WEEK2_DAY_END + 1):
        new_words, review_words = get_new_and_review_words(schedule, assignments, day_num)
        words = new_words + review_words
        if not words:
            print(f"Day {day_num}: no words, skip")
            continue
        rng = random.Random(SHUFFLE_SEED + day_num)
        questions = generate_day(day_num, new_words, review_words, glossary, rng, review_counts)
        if len(questions) != len(words):
            print(
                f"Day {day_num}: {len(questions)} questions for {len(words)} words (missing glossary entries?)"
            )
        write_json(day_num, questions, DATA_DIR / f"Day{day_num}_exercises.json")
        print(
            f"Day {day_num}: {len(questions)} questions ({len(new_words)} new, {len(review_words)} review) -> JSON"
        )

    print("Done.")


if __name__ == "__main__":
    main()
