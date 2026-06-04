"""
Generate DayN_exercises.json for all non-review-week days that don't yet have exercises.
Uses word_timestamps.json for word lists and weekN_glossary.json for definitions/sentences.
"""

import json
import os
import hashlib

BASE = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
EXERCISE_DIR = os.path.join(BASE, "ExerciseData")
SCHED_PATH = os.path.join(BASE, "vocab_schedule_25_weeks.json")
WT_PATH = os.path.join(BASE, "word_timestamps.json")

# ── Load schedule ──────────────────────────────────────────────────────────────
with open(SCHED_PATH) as f:
    sched = json.load(f)
days_schedule = {d["day"]: d for d in sched["days"]}

# ── Load word_timestamps ───────────────────────────────────────────────────────
with open(WT_PATH) as f:
    word_timestamps = json.load(f)

# ── Load all available glossaries ─────────────────────────────────────────────
WEEK_NUMS = [1, 2, 3, 4, 6, 7, 8, 9, 11, 12, 13, 14, 16, 17, 18, 19, 21, 22, 23, 24]
glossaries = {}
for wn in WEEK_NUMS:
    path = os.path.join(EXERCISE_DIR, f"week{wn}_glossary.json")
    if os.path.exists(path):
        with open(path) as f:
            glossaries[wn] = json.load(f)

# ── Build word → week_num mapping ─────────────────────────────────────────────
word_to_week = {}
for wn, g in glossaries.items():
    for word in g["definitions"]:
        word_to_week[word] = wn

# ── Precompute slot (exposure number) for every (batch_label, global_day) ─────
# slot 1 = first exposure (newBatch day), slot 2 = first review, etc.
batch_appearances = {}   # batch_label → [(global_day, kind)]
for day_num in sorted(days_schedule):
    info = days_schedule[day_num]
    for b in info["newBatches"]:
        batch_appearances.setdefault(b, []).append((day_num, "new"))
    for b in info["reviewBatches"]:
        batch_appearances.setdefault(b, []).append((day_num, "review"))

slot_lookup = {}   # (batch_label, global_day) → slot_num (1-based)
for batch, appearances in batch_appearances.items():
    for i, (day_num, _) in enumerate(appearances):
        slot_lookup[(batch, day_num)] = i + 1

# ── Helpers ────────────────────────────────────────────────────────────────────

def det_key(s: str) -> int:
    """Deterministic sort key (MD5-based)."""
    return int(hashlib.md5(s.encode()).hexdigest(), 16)


def get_def(word: str) -> str:
    wn = word_to_week.get(word)
    if wn:
        return glossaries[wn]["definitions"].get(word, "")
    return ""


def get_context_sentence(word: str, slot: int) -> str:
    wn = word_to_week.get(word)
    if wn:
        sentences = glossaries[wn]["contextSentences"].get(word, {})
        # Try requested slot, fall back to slot 1
        return sentences.get(str(slot), sentences.get("1", ""))
    return ""


def make_wrong_word_choices(correct: str, pool: list[str], seed: str) -> list[str]:
    """Return 3 deterministic wrong-word choices from pool."""
    candidates = [w for w in pool if w != correct]
    candidates.sort(key=lambda w: det_key(w + seed))
    return candidates[:3]


def make_wrong_def_choices(correct_def: str, pool: list[str], seed: str) -> list[str]:
    """Return 3 deterministic wrong-definition choices (definitions of other pool words)."""
    other_defs = [(get_def(w), w) for w in pool if w != seed.split("|")[0] and get_def(w)]
    # Deduplicate by definition text
    seen = set()
    unique = []
    for d, w in other_defs:
        if d not in seen and d != correct_def:
            seen.add(d)
            unique.append((d, w))
    unique.sort(key=lambda x: det_key(x[0] + seed))
    return [d for d, _ in unique[:3]]


def shuffle_choices(items: list, correct_item, seed: str):
    """Deterministically shuffle choices and return (shuffled_list, correct_index).
    
    Uses position-based shuffling so the correct answer lands at varying positions.
    """
    # Assign each item a key based on its content + its slot in the original list
    # (so items with similar content still get different keys)
    keyed = [(det_key(str(x) + seed + str(i)), x) for i, x in enumerate(items)]
    keyed.sort(key=lambda t: t[0])
    shuffled = [x for _, x in keyed]
    return shuffled, shuffled.index(correct_item)


def make_meaning_question(word: str, pool: list[str], day_num: int) -> dict:
    word_def = get_def(word)
    seed = f"{word}|{day_num}|meaning"
    wrong_defs = make_wrong_def_choices(word_def, pool, seed)
    all_defs = [word_def] + wrong_defs
    shuffled, correct_idx = shuffle_choices(all_defs, word_def, seed)
    return {
        "question": f"{word.capitalize()} most nearly means:",
        "choices": [d[0].upper() + d[1:] if d else d for d in shuffled],
        "correctIndex": correct_idx,
        "definition": word_def,
        "word": word,
    }


def make_context_question(word: str, pool: list[str], day_num: int, slot: int) -> dict:
    word_def = get_def(word)
    sentence = get_context_sentence(word, slot)
    seed = f"{word}|{day_num}|context"
    wrong_words = make_wrong_word_choices(word, pool, seed)
    all_words = [word] + wrong_words
    shuffled, correct_idx = shuffle_choices(all_words, word, seed)
    return {
        "question": sentence,
        "choices": [w.capitalize() for w in shuffled],
        "correctIndex": correct_idx,
        "definition": word_def,
        "word": word,
        "contextVariant": slot,
    }


def generate_questions_for_batch(words_slots: list, pool: list[str], day_num: int) -> list:
    """
    words_slots: list of (word, slot_num)
    Returns one question per word, ~50% meaning / ~50% context, interleaved.
    Assignment: sort alphabetically, even-index positions → meaning, odd → context.
    Questions are interleaved M, C, M, C in alphabetical order.
    """
    sorted_words = sorted([w for w, _ in words_slots], key=lambda w: w.lower())
    slot_map = {w: s for w, s in words_slots}

    meaning_words = [w for i, w in enumerate(sorted_words) if i % 2 == 0]
    context_words = [w for i, w in enumerate(sorted_words) if i % 2 == 1]

    # Interleave M, C, M, C, ...
    questions = []
    max_len = max(len(meaning_words), len(context_words))
    for i in range(max_len):
        if i < len(meaning_words):
            questions.append(make_meaning_question(meaning_words[i], pool, day_num))
        if i < len(context_words):
            slot = slot_map[context_words[i]]
            questions.append(make_context_question(context_words[i], pool, day_num, slot))
    return questions


# ── Find days that still need exercises ────────────────────────────────────────
existing = set()
for fname in os.listdir(EXERCISE_DIR):
    if fname.startswith("Day") and fname.endswith("_exercises.json"):
        existing.add(int(fname.replace("Day", "").replace("_exercises.json", "")))

generated = 0
skipped_no_words = 0

for day_num in sorted(days_schedule):
    info = days_schedule[day_num]
    if day_num in existing:
        continue

    new_batches = info["newBatches"]
    review_batches = info["reviewBatches"]

    # Collect (word, slot) for each batch
    new_words_slots = []
    for batch in new_batches:
        if batch not in word_timestamps:
            continue
        slot = slot_lookup.get((batch, day_num), 1)
        for word in word_timestamps[batch]:
            if word in word_to_week:
                new_words_slots.append((word, slot))

    review_words_slots = []
    for batch in review_batches:
        if batch not in word_timestamps:
            continue
        slot = slot_lookup.get((batch, day_num), 2)
        for word in word_timestamps[batch]:
            if word in word_to_week:
                review_words_slots.append((word, slot))

    all_words = [w for w, _ in new_words_slots] + [w for w, _ in review_words_slots]

    if not all_words:
        print(f"  SKIP Day {day_num}: no words found in glossaries")
        skipped_no_words += 1
        continue

    pool = all_words  # all words on this day form the choice pool

    questions = []
    if new_words_slots:
        questions += generate_questions_for_batch(new_words_slots, pool, day_num)
    if review_words_slots:
        questions += generate_questions_for_batch(review_words_slots, pool, day_num)

    out = {"day": day_num, "questions": questions}
    out_path = os.path.join(EXERCISE_DIR, f"Day{day_num}_exercises.json")
    with open(out_path, "w") as f:
        json.dump(out, f, indent=2)

    generated += 1
    print(f"  Day {day_num}: {len(questions)} questions  "
          f"(new:{len(new_words_slots)} rev:{len(review_words_slots)})")

print(f"\nDone. Generated {generated} files. Skipped {skipped_no_words} days with no glossary words.")
