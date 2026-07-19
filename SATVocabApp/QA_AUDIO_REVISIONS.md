# QA Audio Revisions

Agent checklist for **audio / lesson-script** fixes only.  
Do **not** edit exercise JSON here — use `QA_TEXT_REVISIONS.md` for quizzes.

**Status legend:** `[ ]` pending · `[x]` done · `[~]` deferred

**Global day formula:** `globalDay = (weekNumber - 1) * 7 + dayInWeek`  
Example: Week 4 Day 1 → Day 22 · Week 9 Day 5 → Day 61

**Audio file pattern:** `vocabulary_lesson_Day{globalDay}_*.wav` (repo root / Xcode resources)

This file has **two categories**. Work them in order when an item appears in both: **fix the script first**, then regenerate the WAV.

| Category | What it means | Typical work |
|----------|---------------|--------------|
| **A. Audio regeneration** | Spoken delivery / pronunciation / WAV artifacts | Re-record or regenerate TTS for that day’s WAV (or word segment) |
| **B. Audio script correction** | Wrong or awkward **written** lesson script | Edit the script text; then regenerate WAV from the corrected script |

**Weeks with no audio issues:** 1, 2, 5, 10 (and many individual days) — omitted below.

---

# Category A — Audio regeneration

Use this section when the **script wording is fine** (or already corrected) but the **spoken audio** must be remade: inconsistent pronunciation, stutter, unintelligible speech, delivery glitches, misread names/places.

### How to work (regeneration)

1. Pick the next unchecked row (week order).
2. Confirm `globalDay` and locate `vocabulary_lesson_Day{globalDay}_*.wav`.
3. Re-record / regenerate with the **Required fix** pronunciation or delivery.
4. Smoke-test that day’s lesson in Simulator.
5. Mark `[x]`.

---

## A1. Cross-cutting: “let’s lock it in” stutter

Same delivery bug on multiple days: “le… lets lock it in”.

| Status | Week | Day | Global day | Scope | Required fix |
|--------|------|-----|------------|-------|--------------|
| [ ] | 3 | 2 | 16 | Lesson phrase | Re-record clean “let’s lock it in” (no stutter). |
| [ ] | 4 | 5 | 26 | All words | Same throughout day. |
| [ ] | 9 | 5 | 61 | Dispense / day | Same. |
| [ ] | 16 | 4 | 109 | All words | Same. |
| [ ] | 17 | 4 | 116 | All words | Same. |
| [ ] | 22 | 2 | 149 | All words | Same. |

---

## A2. Target-word pronunciation (standardize)

| Status | Week | Day | Global | Word | Issue | Required pronunciation |
|--------|------|-----|--------|------|-------|------------------------|
| [ ] | 3 | 5 | 19 | **Exert** | “uhg-zert” vs “egg-zert” | **ugh-zert** (uhg-zert) |
| [ ] | 4 | 1 | 22 | **Comparable** | “com-pur-ah-ble” vs “com-pear-ah-ble” | **com-pear-ah-ble** |
| [ ] | 4 | 4 | 25 | **Equanimity** | “eh-quinimity” vs “ee-quinimity” | **ee-quinimity** |
| [ ] | 6 | 5 | 40 | **Incongruous** | “in-con-GRU-ous” vs “in-CON-gru-ous” | **in-CON-gru-ous** |
| [ ] | 6 | 5 | 40 | **Brusque** | “bruh-sqe” vs “brooh-sqe” | **bruh-sqe** |
| [ ] | 6 | 5 | 40 | **Futile** | “fyou-tle” vs “fyou-tile” | **fyou-tle** |
| [ ] | 7 | 2 | 44 | **Minute** | “mi-nit” / “my-NOOT” / “mi-NOOT” (adj.) | **my-NOOT** |
| [ ] | 7 | 3 | 45 | **Defy** | “DE-fy” vs “de-FY” | **de-FY** |
| [ ] | 7 | 3 | 45 | **Abstain** | “uhb-STAIN” vs “AB-stain” | **uhb-STAIN** |
| [ ] | 8 | 2 | 51 | **Modicum** | Off at the very beginning | Clean opening pronunciation |
| [ ] | 8 | 4 | 53 | **Remonstrance** | “ruh-MON-strance” vs “REH-mon-strance” | **ruh-MON-strance** |
| [ ] | 9 | 4 | 60 | **Belie** | “bih-lie” vs “beh-ly” | **bih-lie** |
| [ ] | 9 | 5 | 61 | **Deface** | “de-FACE” vs “DE-face” | **de-FACE** |
| [ ] | 9 | 5 | 61 | **Afflict** | “ah-FFLICT” vs “AH-fflict” | **ah-FFLICT** |
| [ ] | 11 | 1 | 71 | **Diverse** | “di-verse” vs “dai-verse” | **dai-verse** |
| [ ] | 12 | 4 | 81 | **Nadir** | “nah-DEER” / “NAH-der” / “NAY-deer” | **NAY-deer** |
| [ ] | 12 | 4 | 81 | **Abstemious** | “aub-stemious” vs “ab-stemious” | **ab-stemious** |
| [ ] | 12 | 5 | 82 | **Decorous** | “DEH-cor-ous” vs “deh-COR-ous” | **DEH-cor-ous** |
| [ ] | 13 | 1 | 85 | **Divulge** | “dai-vulge” vs “de-vulge” | **dai-vulge** |
| [ ] | 13 | 2 | 86 | **Elude** | “EE-lude” vs “e-LUDE” | **e-LUDE** |
| [ ] | 16 | 5 | 110 | **Pathos** | “pae-thos” vs “pah-thos” | **pah-thos** |
| [ ] | 17 | 2 | 114 | **Plebeian** | “PLE-bian” vs “ple-BIAN” | **ple-BIAN** |
| [ ] | 17 | 3 | 115 | **Vituperation** | “vih-” / “vai-” wrong | **vuh-too-pr-AY-shun** |
| [ ] | 17 | 5 | 117 | **Facile** | “FAH-sai-le” / “fuh-SAI-le” / “FAH-sle” | **FAH-sle** |
| [ ] | 18 | 3 | 122 | **Docile** | “doh-SAI-le” vs “DAA-sle” | **DAA-sle** |
| [ ] | 18 | 3 | 122 | **Abhor** | “aub-HOR” vs “AB-hor” | **aub-HOR** |
| [ ] | 19 | 5 | 131 | **Clandestine** | “clan-DES-tin” vs “clan-des-TINE” | **clan-DES-tin** |
| [ ] | 21 | 1 | 141 | **Abate** | “uh-BATE” vs “AB-buh-tate” | **uh-BATE** |
| [ ] | 21 | 2 | 142 | **Quiescent** | “qui-ESS-ent” vs “quai-ESS-ent” | **qui-ESS-ent** |
| [ ] | 21 | 2 | 142 | **Abridge** | “uh-bridge” vs “eh-bridge” | **uh-bridge** |
| [ ] | 21 | 4 | 144 | **Penchant** | “PEN-chent” vs “pen-CHANT” | **PEN-chent** |
| [ ] | 21 | 4 | 144 | **Inchoate** | “in-sho-ate” vs “in-co-ate” | **in-co-ate** |
| [ ] | 21 | 5 | 145 | **Extricate** | “ex-tri-cate” vs “ex-tri-kit” | **ex-tri-cate** |
| [ ] | 22 | 4 | 151 | **Nostalgia** | “nuh-STAL-jah” vs “nuh-stul-jah” | **nuh-STAAL-juh** |
| [ ] | 22 | 5 | 152 | **Choleric** | “co-LEH-ric” vs “CAH-lur-ic” | **co-LEH-ric** |
| [ ] | 24 | 2 | 163 | **Console** | “Con-sole” vs “con-SOLE” | **con-SOLE** (verb) |

---

## A3. Names, places, and other spoken words (mispronounced)

| Status | Week | Day | Global | Context word | Spoken item | Required fix |
|--------|------|-----|--------|--------------|-------------|--------------|
| [ ] | 6 | 2 | 37 | Recapitulate | **Betty Friedan** | Correct name pronunciation. |
| [ ] | 6 | 3 | 38 | Lucid | **Betty Friedan** | Same. |
| [ ] | 6 | 5 | 40 | Condone | **Betty Friedan** | Same. |
| [ ] | 7 | 2 | 44 | Truce | **Steilacoom** | Correct place name. |
| [ ] | 7 | 2 | 44 | Judicious | **Alki Beach** | Correct place name. |
| [ ] | 7 | 4 | 46 | Profane | **Steilacoom** | Same. |
| [ ] | 7 | 5 | 47 | Mirth | **Steilacoom** | Same. |
| [ ] | 7 | 5 | 47 | Abrasive | **Alki Point** | Correct place name. |
| [ ] | 12 | 1 | 78 | Pundit | **AI** | Say **AI** as one unit (“generative AI would…”), not “A… I”. |
| [ ] | 13 | 1 | 85 | (day intro) | **Marie Curie** | Correct name at start of day. |
| [ ] | 14 | 4 | 95 | Urbane | **suave** (synonym) | Standardize to **soo-ahve** (not “soo-AH-vae”). |
| [ ] | 16 | 2 | 107 | Apprehensive | **example** | **ex-zam-ple** (not “ex-aum-ple”). |
| [ ] | 21 | 5 | 145 | Burgeon | **niche** | Pronounce **neesh** (not “nitch”). |

---

## A4. Delivery / clarity artifacts (not wording bugs)

| Status | Week | Day | Global | Word / scope | Issue | Required fix |
|--------|------|-----|--------|--------------|-------|--------------|
| [ ] | 4 | 4 | 25 | **Salient** | Awkward break between “consumers” and “minds” | Re-record seamless phrasing through that clause. |
| [ ] | 7 | 1 | 43 | **Facetious** | Synonym list partly unintelligible | Re-record synonyms clearly (or regen after Category B simplify). |
| [ ] | 7 | 2 | 44 | **Rectify** | Laughing noise before definition | Remove laugh; clean intro into definition. |
| [ ] | 14 | 1 | 92 | **Litigious** | Synonyms hard to hear | Re-record synonym list clearly. |

---

## A5. POS / dual-pronunciation (pick one and stick)

Both pronunciations can be valid; regeneration must **commit** to one sense (optionally after a one-line script note in Category B).

| Status | Week | Day | Global | Word | Issue | Required fix |
|--------|------|-----|--------|------|-------|--------------|
| [ ] | 16 | 2 | 107 | **Affect** | “uh-FECT” vs “AH-fect” | Pick verb or noun for the lesson and stay consistent. |
| [ ] | 24 | 4 | 165 | **Attribute** | “AH-tri-bute” vs “ah-TRI-bute” | Pick noun or verb for the lesson and stay consistent. |

---

# Category B — Audio script correction

Use this section when the **written lesson script** must change (filler, typo, length, synonym choice, topic fit).  
**After** editing the script, regenerate the matching WAV (Category A workflow) so audio matches text.

### How to work (script)

1. Locate the day’s lesson script (or TTS source) for `globalDay`.
2. Apply the **Script fix** exactly.
3. Regenerate / re-record `vocabulary_lesson_Day{globalDay}_*.wav`.
4. Mark `[x]` when script **and** new audio are verified.

---

## B1. Shorten or tighten wording

| Status | Week | Day | Global | Word / scope | Issue | Script fix |
|--------|------|-----|--------|--------------|-------|------------|
| [ ] | 4 | 5 | 26 | **Circumscribe** | Lead-in too long: “Here is the definition for you to write down or memorize” | Shorten / tighten that lead-in. |
| [ ] | 6 | 5 | 40 | **Predecessor** | Ending too long: “That is the perfect and most accurate choice for this specific linguistic context” | Shorten closing / transition. |
| [ ] | 23 | 2 | 156 | All words | Intros/transitions longer / different style than earlier units | Optional: align length/style with earlier weeks (product decision). |
| [ ] | 24 | 1 | 162 | All words | Same style drift | Same optional alignment as Week 23 Day 2. |

---

## B2. Filler, typos, and duplicate words

| Status | Week | Day | Global | Word | Issue | Script fix |
|--------|------|-----|--------|------|-------|------------|
| [ ] | 9 | 2 | 58 | **Bestow** | Filler “a”: “…honor, right, or **a** gift…” | “…honor, right, or gift…” |
| [ ] | 13 | 4 | 88 | **Menace** | “menace means, means a person…” | Remove duplicate **means**. |
| [ ] | 21 | 4 | 144 | **Prosaic** | “today fitness centers” | → **today’s** fitness centers (also check article before “single rusted treadmill” if missing). |

---

## B3. Synonym / content wording in script

| Status | Week | Day | Global | Word | Issue | Script fix |
|--------|------|-----|--------|------|-------|------------|
| [ ] | 7 | 1 | 43 | **Facetious** | Synonyms hard to parse even if clear | Optionally simplify synonym list in script, then regen (see A4). |
| [ ] | 19 | 5 | 131 | **Indigenous** | “native and aboriginal” awkward | Prefer **original** (or clearer synonym) instead of “aboriginal”. |

---

## B4. Topic / intro content (product decision)

| Status | Week | Day | Global | Scope | Issue | Script fix |
|--------|------|-----|--------|-------|-------|------------|
| [ ] | 18 | 3 | 122 | Day intro | Philosopher quote may not fit Space Astronomy unit | Optionally replace with a topic-relevant quote. |

---

## B5. Script cues that support Category A regen

Optional one-line pronunciation / sense notes in the script before regenerating (helps TTS / talent stay consistent).

| Status | Week | Day | Global | Word | Suggested script cue |
|--------|------|-----|--------|------|----------------------|
| [ ] | 16 | 2 | 107 | **Affect** | Note verb vs noun sense for this lesson. |
| [ ] | 24 | 4 | 165 | **Attribute** | Note noun vs verb sense for this lesson. |
| [ ] | 12 | 1 | 78 | **Pundit** | Write “AI” (not “A I”) in script for TTS. |

---

# Agent notes

- **Category B before A** when both apply (e.g. Bestow, Menace, Circumscribe, Prosaic, Indigenous).
- Pronunciation-only rows (A2–A5) usually need **new audio only**; do not “fix” via Swift.
- Name / place rows (A3) may need a phonetic cue in the script (B5-style) plus regen.
- Track progress by flipping `[ ]` → `[x]` in this file.
- Do not mix quiz JSON edits into these passes — use `QA_TEXT_REVISIONS.md`.

**Companion file:** `QA_TEXT_REVISIONS.md`
