#!/usr/bin/env python3
"""
Generate Week 1 exercise templates and ExerciseData JSON (Day 1–7).
One question per word; words per day from vocab_schedule_25_weeks.json + vocab_day_assignments.json.
New-word questions first, then review; within each section order is scrambled (fixed seed).
Wrong answers: new-word questions use only other new words; review questions may use new or review.
Meaning vs context alternates by word index. Output: question stem and all choices capitalized.
Run from repo root: python3 SATVocabApp/scripts/generate_week1_exercises.py
"""

import json
import random
import re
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


# Fixed seed for reproducible shuffle within new and review sections.
SHUFFLE_SEED = 12345


def get_new_and_review_words(schedule, assignments, day_num):
    """Return (new_words, review_words) for the day. New/review from schedule newBatches vs reviewBatches."""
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


def get_words_for_day(schedule, assignments, day_num):
    """Return ordered list of words for a calendar day (new first, then review)."""
    new_words, review_words = get_new_and_review_words(schedule, assignments, day_num)
    return new_words + review_words


def capitalize_sentences(text):
    """Capitalize the first letter of the first word of every sentence. Returns new string."""
    if not text or not text.strip():
        return text
    text = text.strip()
    # Split on sentence boundaries (., !, ? followed by space or end)
    parts = re.split(r"(?<=[.!?])\s+", text)
    result = []
    for part in parts:
        part = part.strip()
        if not part:
            result.append(part)
            continue
        result.append(part[0].upper() + part[1:] if len(part) > 1 else part.upper())
    return " ".join(result)


def build_meaning_question(word, definition, pool_definitions, rng):
    """One meaning question: word most nearly means; choices = correct + 3 from pool_definitions (no same word)."""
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


def build_context_question(word, sentence, definition, pool_words, rng):
    """One context question: sentence with _____; choices = word + 3 from pool_words (no same word)."""
    display_sentence = sentence.replace("_____", "______")  # match template style
    others = [w for w in pool_words if w != word]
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


def apply_capitalization(q):
    """Capitalize first word of every sentence in question and in each choice. Modifies in place, returns q."""
    q["question"] = capitalize_sentences(q["question"])
    q["choices"] = [capitalize_sentences(c) for c in q["choices"]]
    return q


def generate_questions_for_words(
    words,
    glossary,
    rng,
    meaning_definitions_pool,
    context_words_pool,
):
    """Build one question per word. Wrong answers from the given pools (new-only or all)."""
    definitions = glossary["definitions"]
    context_sentences = glossary.get("contextSentences", {})
    questions = []
    for i, word in enumerate(words):
        if word not in definitions:
            continue
        definition = definitions[word]
        if i % 2 == 0:
            q = build_meaning_question(word, definition, meaning_definitions_pool, rng)
        else:
            sentence = context_sentences.get(word, "The word _____ was used in the sentence.")
            q = build_context_question(word, sentence, definition, context_words_pool, rng)
        questions.append(apply_capitalization(q))
    return questions


def generate_day(day_num, new_words, review_words, glossary, rng):
    """Generate questions: new first (shuffled), then review (shuffled). Wrong-answer pools: new uses new only, review uses all."""
    definitions = glossary["definitions"]
    all_words = new_words + review_words
    new_definitions = [(w, definitions[w]) for w in new_words if w in definitions]
    all_definitions = [(w, definitions[w]) for w in all_words if w in definitions]

    # New-word questions: wrong choices only from other new words
    new_questions = generate_questions_for_words(
        new_words,
        glossary,
        rng,
        meaning_definitions_pool=new_definitions,
        context_words_pool=new_words,
    )
    # Review questions: wrong choices may be from new or review
    review_questions = generate_questions_for_words(
        review_words,
        glossary,
        rng,
        meaning_definitions_pool=all_definitions,
        context_words_pool=all_words,
    )

    # Shuffle within each section (reproducible)
    rng.shuffle(new_questions)
    rng.shuffle(review_questions)
    return new_questions + review_questions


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
    schedule = load_json(SCHEDULE_PATH)
    assignments = load_json(ASSIGNMENTS_PATH)
    glossary = load_json(GLOSSARY_PATH)

    for day_num in range(1, 8):
        new_words, review_words = get_new_and_review_words(schedule, assignments, day_num)
        words = new_words + review_words
        if not words:
            print(f"Day {day_num}: no words, skip")
            continue
        # Per-day seed so shuffle order is reproducible and varies by day
        rng = random.Random(SHUFFLE_SEED + day_num)
        questions = generate_day(day_num, new_words, review_words, glossary, rng)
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
        print(f"Day {day_num}: {len(questions)} questions ({len(new_words)} new, {len(review_words)} review) -> template + JSON")

    print("Done.")


if __name__ == "__main__":
    main()
