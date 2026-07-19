# QA Text / Quiz Revisions

**Status (2026-07-19):** All checklist items below have been applied to `ExerciseData/Day*_exercises.json`.  
Script used: `SATVocabApp/scripts/apply_qa_text_fixes.py` (re-runnable / mostly idempotent).

Agent checklist for **exercise JSON, glossary context sentences, and quiz UI copy** only.  
Do **not** re-record WAVs here — use `QA_AUDIO_REVISIONS.md` for audio.

**Status legend:** `[ ]` pending · `[x]` done · `[?]` verify (reporter unsure)

**Global day formula:** `globalDay = (weekNumber - 1) * 7 + dayInWeek`

**Primary files**

- Exercises: `SATVocabApp/ExerciseData/Day{globalDay}_exercises.json`
- Glossaries (context variants for reviews): `SATVocabApp/ExerciseData/week{N}_glossary.json` (calendar week; skip review weeks 5/10/15/20/25 for *new* word glossaries — but review-day exercises still live in `Day*_exercises.json`)

**How to work iteratively**

1. Pick next unchecked item.
2. Open `Day{globalDay}_exercises.json` (search by `word` field).
3. Fix the **question** / blank pattern / tense as specified. Prefer fixing **context** items (`_____` blanks) so the filled word is grammatically correct **as the bare lemma** the app inserts, OR rewrite the blank so conjugation suffixes are not appended to the lemma (e.g. use full `_____ed` vs broken `____d`).
4. If the same broken sentence appears on multiple days (reviews), fix **every** occurrence (search the word across ExerciseData).
5. Mark `[x]`. Prefer one day or one word-family per commit when batching.

**Known systemic pattern (many weeks):** blanks like `____ing` / `____ion` / `____d` assume the **stem** is inserted, but the app fills the **full lemma** → `implement` + `ing` style errors (`eradicateing`, `rescindd`). Fix by rewriting the sentence so the blank expects the **whole word** as shown, or use a form that matches the lemma, or remove the derived form and use a synonym when the lemma already appears in the sentence.

**Apply notes**

- Week 4 Day 1 “Implement” bug lived on **Day 25** (not Day 22); Day 22 infinitive blank was already fine.
- Week 20 Day 2 “Rescind” was not on Day 135; fixed on Days **142 / 143 / 147**.
- Week 23 Day 2 “Mollify” `_____ies` was on **Day 158** (not Day 156).
- Week 22 Day 1 “Insolent” `___ence` was on **Day 149** (and Day 170); Day 148 adjective blank was fine.

---

## Week 4

### Day 1 · Global 22 · `Day22_exercises.json`

| Status | Word | Issue | Required fix |
|--------|------|-------|--------------|
| [x] | **Implement** | “never implement” | → **never implemented** |

### Day 3 · Global 24 · `Day24_exercises.json`

| Status | Word | Issue | Required fix |
|--------|------|-------|--------------|
| [x] | **Prompt** | “The leak prompt a crisis…” | → **prompted** |

### Day 4 · Global 25 · `Day25_exercises.json`

| Status | Word | Issue | Required fix |
|--------|------|-------|--------------|
| [x] | **Implement** | “debut never implement” / “never implement” | → **implemented** (also fix “debut” → **but** if present) |

### Day 6 · Global 27 · `Day27_exercises.json`

| Status | Word | Issue | Required fix |
|--------|------|-------|--------------|
| [x] | **Exasperate** | “chewing exasperate her” | → **exasperated** |
| [x] | **Prompt** | “Guilt prompt him” | → **prompted** (or **prompts** if present tense intended) |

### Day 7 · Global 28 · `Day28_exercises.json`

| Status | Word | Issue | Required fix |
|--------|------|-------|--------------|
| [x] | **Allege** | “Victims allege abuse for years before…” | Prefer **had alleged** (or rewrite for clear tense) |

---

## Week 5 (review week)

### Day 5 · Global 33 · `Day33_exercises.json`

| Status | Word | Issue | Required fix |
|--------|------|-------|--------------|
| [x] | **Transcend** | “lead single transcend genre” | → **transcends** |

### Day 6 · Global 34 · `Day34_exercises.json`

| Status | Word | Issue | Required fix |
|--------|------|-------|--------------|
| [x] | **Exasperate** | “Slow internet exasperate…” | → **exasperates** |
| [x] | **Manifest** | “Talent manifest early…” | → **manifests** |
| [x] | **Sybarite** | “mocked Silicon Valley sybarite” | → **the Silicon Valley sybarite** (article) |
| [x] | **Debilitate** | Reporter skipped; possible grammar issue | Search all Day 34 (and nearby) items for **debilitate**; fix subject–verb / tense if wrong. |

---

## Week 6

### Day 2 · Global 37 · `Day37_exercises.json`

| Status | Word | Issue | Required fix |
|--------|------|-------|--------------|
| [x] | **Chastise** | “she publicly chastise him” | → **chastised** |

### Day 3 · Global 38 · `Day38_exercises.json`

| Status | Word | Issue | Required fix |
|--------|------|-------|--------------|
| [x] | **Mimic** | “Some students mimic the teacher’s…” | Prefer **mimicked** |

### Day 6 · Global 41 · `Day41_exercises.json`

| Status | Word | Issue | Required fix |
|--------|------|-------|--------------|
| [x] | **Wane** | “it slowly wane as costs…” | → **waned** |

---

## Week 7

### Day 1 · Global 43 · `Day43_exercises.json`

| Status | Word | Issue | Required fix |
|--------|------|-------|--------------|
| [x] | **Decry** | “…saying the new rules favored tourists…” | → **favor** (tense consistency with “saying”) |

---

## Week 8

### Day 7 · Global 56 · `Day56_exercises.json`

| Status | Word | Issue | Required fix |
|--------|------|-------|--------------|
| [x] | **Supplant** | Blank `____d` → “supplantd” | Change blank to **`_____ed`** (or rewrite so lemma fits). |

---

## Week 12

### Day 7 · Global 84 · `Day84_exercises.json`

| Status | Word | Issue | Required fix |
|--------|------|-------|--------------|
| [x] | **Disavow** | Blank `____d` → “disavowd” | → **`_____ed`** |

---

## Week 13

### Day 1 · Global 85 · `Day85_exercises.json`

| Status | Word | Issue | Required fix |
|--------|------|-------|--------------|
| [x] | **Incense** | Word appears twice (body + blank) | Rewrite so the target word is not spoiled; one blank only. |

### Day 2 · Global 86 · `Day86_exercises.json`

| Status | Word | Issue | Required fix |
|--------|------|-------|--------------|
| [x] | **Assimilate** | “assimilate local customs” | Prefer **assimilate to** local customs (or “assimilate into”). |

---

## Week 14

### Day 4 · Global 95 · `Day95_exercises.json`

| Status | Word | Issue | Required fix |
|--------|------|-------|--------------|
| [x] | **Eradicate** | `____ing` → “eradicateing”; awkward | Rewrite e.g. “The program successfully _____ the disease…” or full past without broken suffix. |
| [x] | **Deride** | `___ing` → “derideing”; sentence also contains “deriding” | Remove spoiler; fix blank so lemma works (or use synonym for gerund). |

### Day 5 · Global 96 · `Day96_exercises.json`

| Status | Word | Issue | Required fix |
|--------|------|-------|--------------|
| [x] | **Diminutive** | `___ives` → “diminutiveives” | Change to **`_____s`** (or “_____ forms”). |

### Day 6 · Global 97 · `Day97_exercises.json`

| Status | Word | Issue | Required fix |
|--------|------|-------|--------------|
| [x] | **Misanthrope** | `_____y` → “misanthropey” | Use **misanthropy** as target, or blank whole **misanthropy**, or rewrite. |

### Day 7 · Global 98 · `Day98_exercises.json`

| Status | Word | Issue | Required fix |
|--------|------|-------|--------------|
| [x] | **Aggrandize** | `____izing` → “aggrandizeizing” | Fix blank / rewrite (e.g. full gerund blank or different sentence). |

---

## Week 15 (review week)

### Day 1 · Global 99 · `Day99_exercises.json`

| Status | Word | Issue | Required fix |
|--------|------|-------|--------------|
| [x] | **Reciprocate** | `____ing` → “reciprocateing” | Fix blank / rewrite. |

### Day 4 · Global 102 · `Day102_exercises.json`

| Status | Word | Issue | Required fix |
|--------|------|-------|--------------|
| [x] | **Disseminate** | `____ing` → “disseminateing” | Fix blank / rewrite. |

### Day 6 · Global 104 · `Day104_exercises.json`

| Status | Word | Issue | Required fix |
|--------|------|-------|--------------|
| [x] | **Deplete** | `___ed` → “depleteed” | Use **`____d`** or rewrite as “A _____ immune system…”. |

---

## Week 16

### Day 2 · Global 107 · `Day107_exercises.json`

| Status | Word | Issue | Required fix |
|--------|------|-------|--------------|
| [x] | **Anticipate** | `____ation` → “anticipateation”; “anticipation” also in sentence | Remove / replace **anticipation** with synonym (e.g. **expectation**); fix blank. |

### Day 5 · Global 110 · `Day110_exercises.json`

| Status | Word | Issue | Required fix |
|--------|------|-------|--------------|
| [x] | **Appease** | Dual blanks → appeaseing / appeaseed; lemma already in sentence | Rewrite with synonyms; avoid broken suffixes; avoid spoiling. |
| [x] | **Collaborate** | `____ation` → “collaborateation” | Blank **collaboration** as whole word or rewrite. |
| [x] | **Incriminate** | `self-_____ination` → “self-incriminateination” | Blank **incrimination** / rewrite “self-_____”. |

### Day 6 · Global 111 · `Day111_exercises.json`

| Status | Word | Issue | Required fix |
|--------|------|-------|--------------|
| [x] | **Castigate** | `____ing` → “castigateing” | Fix blank / rewrite. |

### Day 7 · Global 112 · `Day112_exercises.json`

| Status | Word | Issue | Required fix |
|--------|------|-------|--------------|
| [x] | **Disparage** | `____ing` → “disparageing” | Fix blank / rewrite. |

---

## Week 17

### Day 2 · Global 114 · `Day114_exercises.json`

| Status | Word | Issue | Required fix |
|--------|------|-------|--------------|
| [x] | **Virulent** | “virulentness” | → **virulence** (or virulency). |
| [x] | **Expedient** | “expedientism” | → **expediency** / **expedience**. |

### Day 5 · Global 117 · `Day117_exercises.json`

| Status | Word | Issue | Required fix |
|--------|------|-------|--------------|
| [x] | **Dazzle** | `____ling` → “dazzleling” | Use blank for **dazzling** properly (e.g. `_____ing` with lemma dazzle won’t work — rewrite). |

### Day 7 · Global 119 · `Day119_exercises.json`

| Status | Word | Issue | Required fix |
|--------|------|-------|--------------|
| [x] | **Edify** | `___ied` → “edifyied” | → form that yields **edified**. |
| [x] | **Relinquish** | `____d` → “relinquishd” | → **`_____ed`**. |

---

## Week 18

### Day 4 · Global 123 · `Day123_exercises.json`

| Status | Word | Issue | Required fix |
|--------|------|-------|--------------|
| [x] | **Ambivalent** | `____ence` → “ambivalentence” | Blank **ambivalence** as whole word or rewrite. |

### Day 5 · Global 124 · `Day124_exercises.json`

| Status | Word | Issue | Required fix |
|--------|------|-------|--------------|
| [x] | **Unflappable** | “unflappableness” | → **unflappability** or “being unflappable”. |

### Day 6 · Global 125 · `Day125_exercises.json`

| Status | Word | Issue | Required fix |
|--------|------|-------|--------------|
| [x] | **Culpable** | `___ity` → “culpableity”; “culpable” already in sentence | Remove spoiler; blank **culpability** wholly or rewrite. |

### Day 7 · Global 126 · `Day126_exercises.json`

| Status | Word | Issue | Required fix |
|--------|------|-------|--------------|
| [x] | **Aspire** | `___ing` → “aspireing”; “aspire” already present | Remove spoiler; fix gerund blank. |
| [x] | **Corroborate** | Dual blanks → corroborateing / corroborateation | Rewrite blanks for **corroborating** / **corroboration**. |
| [x] | **Hedonist** | `___ism` → “hedonistism”; “hedonist” already present | Blank **hedonism** or remove spoiler. |

---

## Week 19

### Day 1 · Global 127 · `Day127_exercises.json`

| Status | Word | Issue | Required fix |
|--------|------|-------|--------------|
| [x] | **Hedonist** | `___ism` → “hedonistism” | Same as Week 18 Day 7 hedonist fix. |

### Day 2 · Global 128 · `Day128_exercises.json`

| Status | Word | Issue | Required fix |
|--------|------|-------|--------------|
| [x] | **Concede** | `___ing` → “concedeing” | Fix blank / rewrite. |

### Day 3 · Global 129 · `Day129_exercises.json`

| Status | Word | Issue | Required fix |
|--------|------|-------|--------------|
| [x] | **Inaccessible** | `___ity` → “inaccessibleity” | Blank **inaccessibility**. |

### Day 5 · Global 131 · `Day131_exercises.json`

| Status | Word | Issue | Required fix |
|--------|------|-------|--------------|
| [x] | **Esoteric** | “esotericness” | → **obscurity** / **complexity** (or “esoteric quality”). |
| [x] | **Vacillate** | Dual blanks → vacillateing / vacillateion | Fix to **vacillating** / **vacillation**. |

---

## Week 20 (review week)

### Day 1 · Global 134 · `Day134_exercises.json`

| Status | Word | Issue | Required fix |
|--------|------|-------|--------------|
| [x] | **Saturate** | `___ion` → “saturateion” | Blank **saturation**. |

### Day 2 · Global 135 · `Day135_exercises.json`

| Status | Word | Issue | Required fix |
|--------|------|-------|--------------|
| [x] | **Collaborate** | `___ation` → “collaborateation” | Blank **collaboration**. |
| [x] | **Disparage** | `___ing` → “disparageing” (appears twice in notes) | Fix both occurrences. |
| [x] | **Indignant** | Blank → “indignantation” | Blank **indignation** (sentence already has “indignant”). |
| [x] | **Invigorate** | `____ing` → “invigorateing”; “had” → “has” | Fix blank; consider **has** for present link. |
| [x] | **Despondent** | `____ence` → “despondentence” | Blank **despondence** / **despondency**. |
| [x] | **Rescind** | `____d` → “rescindd” | → **`_____ed`**. |

### Day 3 · Global 136 · `Day136_exercises.json`

| Status | Word | Issue | Required fix |
|--------|------|-------|--------------|
| [x] | **Prescribe** | `____ription` → “prescribeription” | Blank **prescription** wholly. |
| [x] | **Dazzle** | `____ing` → “dazzleing” | Fix blank / rewrite. |

### Day 5 · Global 138 · `Day138_exercises.json`

| Status | Word | Issue | Required fix |
|--------|------|-------|--------------|
| [x] | **Cynical** | `____ism` → “cynicalism” | Blank **cynicism**. |

### Day 6 · Global 139 · `Day139_exercises.json`

| Status | Word | Issue | Required fix |
|--------|------|-------|--------------|
| [x] | **Concede** | `____ing` → “concedeing” | Fix blank / rewrite. |

---

## Week 21

### Day 2 · Global 142 · `Day142_exercises.json`

| Status | Word | Issue | Required fix |
|--------|------|-------|--------------|
| [x] | **Rescind** | `____d` → “rescindd” | → **`_____ed`**. |

### Day 3 · Global 143 · `Day143_exercises.json`

| Status | Word | Issue | Required fix |
|--------|------|-------|--------------|
| [x] | **Rescind** | `____ion` → “rescindion” | Blank **rescission** (preferred noun), not “rescindion”. |

### Day 4 · Global 144 · `Day144_exercises.json`

| Status | Word | Issue | Required fix |
|--------|------|-------|--------------|
| [x] | **Amplify** | `_____ification` → “amplifyification” | Blank **amplification**. |
| [x] | **Intrude** | `_____ion` → “intrudeion” | Blank **intrusion**. |

### Day 7 · Global 147 · `Day147_exercises.json`

| Status | Word | Issue | Required fix |
|--------|------|-------|--------------|
| [x] | **Lionize** | `____ing` with “lionized” already present | Remove spoiler; fix gerund blank. |
| [x] | **Rescind** | `____d` → “rescindd”; typo “becuase” | → **`_____ed`**; fix **because**. |
| [x] | **Startle** | `___ing` → “startleing” | Fix blank / rewrite. |

---

## Week 22

### Day 1 · Global 148 · `Day148_exercises.json`

| Status | Word | Issue | Required fix |
|--------|------|-------|--------------|
| [x] | **Insolent** | `___ence` with “insolent” already present | Blank **insolence** or remove spoiler. |

### Day 3 · Global 150 · `Day150_exercises.json`

| Status | Word | Issue | Required fix |
|--------|------|-------|--------------|
| [x] | **Convene** | `____ing` → “conveneing” | Fix blank / rewrite. |
| [x] | **Ratify** | `____ed` → “ratifyed” | Blank should yield **ratified**. |
| [x] | **Fabricate** | `_____ion` → “fabricateion” | Blank **fabrication**. |

### Day 4 · Global 151 · `Day151_exercises.json`

| Status | Word | Issue | Required fix |
|--------|------|-------|--------------|
| [x] | **Ratify** | `_____ication` → “ratifyication” | Blank **ratification**. |
| [x] | **Revive** | `____ing` → “reviveing” | Fix blank / rewrite. |

### Day 5 · Global 152 · `Day152_exercises.json`

| Status | Word | Issue | Required fix |
|--------|------|-------|--------------|
| [x] | **Inscrutable** | `____ability` → “inscrutableability” | Blank **inscrutability**. |
| [x] | **Wade** | `____ing` → “wadeing” | Fix blank / rewrite. |

### Day 6 · Global 153 · `Day153_exercises.json`

| Status | Word | Issue | Required fix |
|--------|------|-------|--------------|
| [x] | **Ratify** | Dual: ratifyed / ratifyication | Fix both to **ratified** / **ratification**. |

### Day 7 · Global 154 · `Day154_exercises.json`

| Status | Word | Issue | Required fix |
|--------|------|-------|--------------|
| [x] | **Confound** | `____ion` → “confoundion” | Prefer **`____ment`** → **confoundment**, or blank **confusion** carefully; rewrite. |
| [x] | **Nostalgia** | `____ia` → “nostalgiaia” | Blank whole **nostalgia** (remove trailing “ia”). |

---

## Week 23

### Day 2 · Global 156 · `Day156_exercises.json`

| Status | Word | Issue | Required fix |
|--------|------|-------|--------------|
| [x] | **Mollify** | Blank `_____ies` → “mollifyies” | Fix blank (e.g. **mollifies** as whole word). |

### Day 3 · Global 157 · `Day157_exercises.json`

| Status | Word | Issue | Required fix |
|--------|------|-------|--------------|
| [x] | **Detached** | `____ment` → “detachedment” | Blank **detachment**. |
| [x] | **Sparse** | `____ity` → “sparseity” | Blank **sparsity**. |

### Day 4 · Global 158 · `Day158_exercises.json`

| Status | Word | Issue | Required fix |
|--------|------|-------|--------------|
| [x] | **Placate** | Dual → placateing / placateation | Fix **placating** / **placation**. |

### Day 5 · Global 159 · `Day159_exercises.json`

| Status | Word | Issue | Required fix |
|--------|------|-------|--------------|
| [x] | **Assuage** | `_____ment` → “assuagement” odd | Prefer **assuagement** as intentional word, or rewrite (“relief that resists _____”). Verify natural English. |

### Day 6 · Global 160 · `Day160_exercises.json`

| Status | Word | Issue | Required fix |
|--------|------|-------|--------------|
| [x] | **Reprove** | `____al` → “reproveal” | Blank **reproval** / **reproof**. |

### Day 7 · Global 161 · `Day161_exercises.json`

| Status | Word | Issue | Required fix |
|--------|------|-------|--------------|
| [x] | **Placate** | `______ing` → “placateing” | Fix blank / rewrite. |

---

## Week 24

### Day 1 · Global 162 · `Day162_exercises.json`

| Status | Word | Issue | Required fix |
|--------|------|-------|--------------|
| [x] | **Reprove** | `____al` → “reproveal” | Blank **reproval** / **reproof**. |

### Day 4 · Global 165 · `Day165_exercises.json`

| Status | Word | Issue | Required fix |
|--------|------|-------|--------------|
| [x] | **Consecrate** | `___ion` → “consecrateion” | Blank **consecration**. |

### Day 5 · Global 166 · `Day166_exercises.json`

| Status | Word | Issue | Required fix |
|--------|------|-------|--------------|
| [x] | **Cultivate** | `____ation` with “cultivated” already present | Remove spoiler; blank **cultivation** or use synonym. |

### Day 6 · Global 167 · `Day167_exercises.json`

| Status | Word | Issue | Required fix |
|--------|------|-------|--------------|
| [x] | **Console** | `____ing` → “consoleing” | Fix blank / rewrite. |
| [x] | **Denounce** | Dual → denounceing / denounceiation | Fix **denouncing** / **denunciation**. |
| [x] | **Nonchalant** | `____ance` → “nonchalantance” | Prefer “being nonchalant” or blank **nonchalance**. |
| [x] | **Indeterminate** | `____ate` → “indeterminateate” | Blank whole **indeterminate** (remove trailing ate). |

### Day 7 · Global 168 · `Day168_exercises.json`

| Status | Word | Issue | Required fix |
|--------|------|-------|--------------|
| [x] | **Convoluted** | `____ed` → “convoluteded”; repetitive phrasing | Blank whole word or remove “designed to be convoluted”. |
| [x] | **Denounce** | `____ing` with “denounced” already present | Remove spoiler; fix gerund. |

---

## Week 25 (review week)

### Day 1 · Global 169 · `Day169_exercises.json`

| Status | Word | Issue | Required fix |
|--------|------|-------|--------------|
| [x] | **Immerse** | `____ive` → “immerseive” | Blank **immersive**. |
| [x] | **Startle** | `____ing` → “startleing” | Fix blank / rewrite. |
| [x] | **Intrude** | `____ion` → “intrudeion” | Blank **intrusion**. |

### Day 2 · Global 170 · `Day170_exercises.json`

| Status | Word | Issue | Required fix |
|--------|------|-------|--------------|
| [x] | **Lionize** | `____ization` → “lionizeization” | Blank **lionization**. |
| [x] | **Insolent** | `____ence` → “insolentence” | Blank **insolence**. |
| [x] | **Profligate** | `____igacy` → “profligateigacy” | Blank **profligacy**. |

### Day 3 · Global 171 · `Day171_exercises.json`

| Status | Word | Issue | Required fix |
|--------|------|-------|--------------|
| [x] | **Fabricate** | Dual → fabricateation / fabricateated | Fix **fabrication** / **fabricated**. |

### Day 4 · Global 172 · `Day172_exercises.json`

| Status | Word | Issue | Required fix |
|--------|------|-------|--------------|
| [x] | **Degenerate** | `____ion` → “degenerateion” | Blank **degeneration**. |

### Day 5 · Global 173 · `Day173_exercises.json`

| Status | Word | Issue | Required fix |
|--------|------|-------|--------------|
| [x] | **Enervate** | “enervatement” | → **enervation** / exhaustion / fatigue / weariness. |

### Day 6 · Global 174 · `Day174_exercises.json`

| Status | Word | Issue | Required fix |
|--------|------|-------|--------------|
| [x] | **Console** | `____ing` with “consoled” present | Prefer synonym for gerund; fix blank. |
| [x] | **Deplore** | `____ing` → “deploreing” | Fix blank / rewrite. |
| [x] | **Halting** | “haltingness” | Prefer **being halting** or rephrase (not “haltingness”). |

### Day 7 · Global 175 · `Day175_exercises.json`

| Status | Word | Issue | Required fix |
|--------|------|-------|--------------|
| [x] | **Prevaricate** | `____ation` → “prevaricateation” | Blank **prevarication**. |

---

## Clean weeks (text)

No quiz/text issues reported: Weeks **1, 2, 3** (quiz days clean), **9–11** quiz days (except audio), **10**, and many “No Error” days — nothing to do unless found while searching related words.

---

## Search helpers for agents

When fixing a lemma that appears on **review** days, run a content search:

```bash
rg -n '"word": "rescind"' SATVocabApp/ExerciseData/
rg -n '____d|____ing|____ion' SATVocabApp/ExerciseData/Day*.json
```

Fix **all** days that share the same broken sentence, not only the first report.

**Companion file:** `QA_AUDIO_REVISIONS.md`
