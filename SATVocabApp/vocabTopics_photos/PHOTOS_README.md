# Week/Theme Photos for SAT Vocab App

Place your theme images in **either**:
- **Repo root:** `vocabTopics_photos/` (next to the `SATVocabApp` app folder), or  
- **Here:** `SATVocabApp/vocabTopics_photos/`

The script **copies** them (no B&W processing) into the app's asset catalog (**Week1Theme** … **Week25Theme**) for the lesson path and Audio Lesson cover.

## File naming

**Option A — By theme (preferred)**  
Name files by theme so they match **`WEEK_TO_THEME_FILE`** in `convert_and_plug_photos.py`. The script assigns by **app theme order** (LessonGroup.scrambledThemes(), seed 12345), not by filesystem order. Theme-based mapping is applied first; WeekN fallback only for weeks that have no theme file.

**Option B — By week number (fallback)**  
`Week1.png`, `Week2.png`, … or `01.png` … `25.png` are used only for weeks that did not get a theme-based file (e.g. missing theme PNG).

| Week | App theme name | Filename (stem) |
|------|----------------|-----------------|
| 1 | Washington state history 19th century | `chief_seattle_Seattle19th` |
| 2 | Washington state history 20th century | `washington_state_history_20th` |
| 3 | Washington state history 21st century | `washington_state20th` |
| 4 | Technology & AI 1 | `tech_ai_1` |
| 5 | *(Review)* | — |
| 6 | Technology & AI 2 | `tech_ai_2` |
| 7 | US history 18th century | `us_history_18th` |
| 8 | US history 19th century | `us_history_19th` |
| 9 | US history 20th century | `us_history_20th` |
| 10 | *(Review)* | — |
| 11 | US history 21st century | `us_history_21st` |
| 12 | Sports | `sports_1` |
| 13 | Climate change sustainability | `climate_sustainability` |
| 14 | Pop culture social media trends | `pop_culture` |
| 15 | *(Review)* | — |
| 16 | Space astronomy | `space_astronomy` |
| 17 | Fitness and nutrition | `fitness_nutrition` |
| 18 | Sleep | `sleep` |
| 19 | Women in STEM | `women_in_stem` |
| 20 | *(Review)* | — |
| 21 | Women in US history | `women_in_us_history` |
| 22 | Philosophy and Ethics | `mental_health_1_and_2` (no dedicated PNG) |
| 23 | Mental health and Self Improvement 1 | `mental_health_1_and_2` |
| 24 | Mental health and Self Improvement 2 | `mental_health_1_and_2` |
| 25 | *(Review)* | — |

To change the mapping, edit **`WEEK_TO_THEME_FILE`** in `convert_and_plug_photos.py`. File types: `.png`, `.jpg`, `.jpeg` (matched by **stem**).

## Copy and plug into the app

From the **project root** (or from `SATVocabApp`):

```bash
python3 SATVocabApp/vocabTopics_photos/convert_and_plug_photos.py
```

The script will:

1. **Theme-based:** For each week in `WEEK_TO_THEME_FILE`, find a file whose stem matches (e.g. `chief_seattle_Seattle19th.png` → Week 1).
2. **Fallback:** For any week still missing, use `WeekN.png` / `01.png` … `25.png` if present.
3. Copy files into `SATVocabApp/Assets.xcassets/Week1Theme.imageset/` … `Week25Theme.imageset/` and write `Contents.json`. No image processing (originals used as-is).

No Pillow required. Ensure the asset catalog is in your app target.

## Week → theme (reference)

The app assigns themes to non-review weeks in this order (from `LessonGroup.scrambledThemes()`, seed 12345). Use this to pick or name photos:

- **Week 1–4, 6–9, 11–14, 16–19, 21–24** → one of the 20 themes (e.g. Washington state history 19th century, US history 18th century, Technology & AI 1, Sports, etc.).
- **Week 5** → First Review Week  
- **Week 10** → Second Review Week  
- **Week 15** → Third Review Week  
- **Week 20** → Fourth Review Week  
- **Week 25** → Fifth Review Week  

Asset names in the app are **Week1Theme** … **Week25Theme** (by week number, not theme name).
