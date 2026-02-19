#!/usr/bin/env python3
"""
Generate Week 1 exercise templates and ExerciseData JSON (Day 1–7).
One question per word; words per day from vocab_schedule_25_weeks.json + vocab_day_assignments.json.
Meaning vs context alternates by word index. Meaning questions use other words' definitions as wrong options.
Run from repo root: python3 SATVocabApp/scripts/generate_week1_exercises.py
"""

import json
import random
import os
from pathlib import Path

SCRIPT_DIR = Path(__file__).resolve().parent
APP_DIR = SCRIPT_DIR.parent
TEMPLATES_DIR = APP_DIR / "exercise_templates"
DATA_DIR = APP_DIR / "ExerciseData"
SCHEDULE_PATH = APP_DIR / "vocab_schedule_25_weeks.json"
ASSIGNMENTS_PATH = APP_DIR / "vocab_day_assignments.json"
GLOSSARY_PATH = DATA_DIR / "week1_glossary.json"


def load_json(path):
    with open(path, "r", encoding="utf-8") as f:
        return json.load(f)


def get_words_for_day(schedule, assignments, day_num):
    """Return ordered list of words for a calendar day (1–7 for Week 1)."""
    days = {d["day"]: d for d in schedule["days"]}
    if day_num not in days:
        return []
    d = days[day_num]
    words = []
    for batch in d["newBatches"] + d["reviewBatches"]:
        key = batch  # e.g. "Day 1"
        if key in assignments:
            words.extend(assignments[key])
    return words


def build_meaning_question(word, definition, all_definitions, rng):
    """One meaning question: word most nearly means; choices = correct + 3 other defs."""
    others = [defn for w, defn in all_definitions if w != word]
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


def build_context_question(word, sentence, definition, all_words, rng):
    """One context question: sentence with _____; choices = word + 3 other words."""
    display_sentence = sentence.replace("_____", "______")  # match template style
    others = [w for w in all_words if w != word]
    if len(others) < 3:
        others = (others * 4)[:3]
    choices = [word] + rng.sample(others, 3)
    rng.shuffle(choices)
    correct_index = choices.index(word)
    return {
        "question": display_sentence,
        "choices": choices,
        "correctIndex": correct_index,
        "definition": definition,
        "word": word,
    }


def generate_day(day_num, words, glossary, rng):
    """Generate list of question dicts for one day (one per word)."""
    definitions = glossary["definitions"]
    context_sentences = glossary.get("contextSentences", {})
    all_definitions = [(w, definitions[w]) for w in words if w in definitions]
    questions = []
    for i, word in enumerate(words):
        if word not in definitions:
            continue
        definition = definitions[word]
        if i % 2 == 0:
            # meaning
            q = build_meaning_question(word, definition, all_definitions, rng)
        else:
            # context
            sentence = context_sentences.get(word, f"The word _____ was used in the sentence.")
            q = build_context_question(word, sentence, definition, words, rng)
        questions.append(q)
    return questions


def write_template(day_num, words, questions, path):
    """Write human-readable template file."""
    lines = [
        f"🧠 SAT Vocabulary Practice Test — Day {day_num} ({len(questions)} Questions)",
        "PART I — ONE QUESTION PER WORD",
        "📚 Word List",
        ", ".join(words),
        "",
    ]
    for i, q in enumerate(questions, 1):
        lines.append(f"{i}. {q['question']}")
        for j, choice in enumerate(q["choices"]):
            lines.append(f"{'ABCD'[j]}) {choice}")
        lines.append("")
    lines.append("——— ANSWER KEY ———")
    lines.append("Correct answer (letter) and definition of the answer term.")
    for i, q in enumerate(questions, 1):
        correct_letter = "ABCD"[q["correctIndex"]]
        lines.append(f"{i}. {correct_letter} — {q['word']}: {q['definition']}")
    path.parent.mkdir(parents=True, exist_ok=True)
    with open(path, "w", encoding="utf-8") as f:
        f.write("\n".join(lines))


def write_json(day_num, questions, path):
    """Write ExerciseData JSON for the app."""
    obj = {"day": day_num, "questions": questions}
    path.parent.mkdir(parents=True, exist_ok=True)
    with open(path, "w", encoding="utf-8") as f:
        json.dump(obj, f, indent=2, ensure_ascii=False)


def main():
    rng = random.Random(42)
    schedule = load_json(SCHEDULE_PATH)
    assignments = load_json(ASSIGNMENTS_PATH)
    glossary = load_json(GLOSSARY_PATH)

    for day_num in range(1, 8):
        words = get_words_for_day(schedule, assignments, day_num)
        if not words:
            print(f"Day {day_num}: no words, skip")
            continue
        questions = generate_day(day_num, words, glossary, rng)
        if len(questions) != len(words):
            print(f"Day {day_num}: only {len(questions)} questions for {len(words)} words (missing glossary)")
        write_template(
            day_num,
            words,
            questions,
            TEMPLATES_DIR / f"Day{day_num}_exercises_template",
        )
        write_json(
            day_num,
            questions,
            DATA_DIR / f"Day{day_num}_exercises.json",
        )
        print(f"Day {day_num}: {len(questions)} questions, {len(words)} words -> template + JSON")

    print("Done.")


if __name__ == "__main__":
    main()
