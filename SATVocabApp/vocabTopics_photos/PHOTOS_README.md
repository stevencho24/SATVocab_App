# Week/Theme Photos for SAT Vocab App

Place your theme images in **either**:
- **Repo root:** `vocabTopics_photos/` (next to the `SATVocabApp` app folder), or  
- **Here:** `SATVocabApp/vocabTopics_photos/`

The script converts them to **black and white** and adds them to the app's asset catalog (**Week1Theme** … **Week25Theme**) for the lesson path and Now Playing screen.

## File naming

**Option A — By week number**  
Name files `Week1.png`, `Week2.png`, … or `01.png` … `25.png`. They map to that week's theme.

**Option B — By theme (current mapping)**  
The script maps these filenames to weeks (per app theme order, seed 12345):

| Week | Theme | Filename |
|------|--------|----------|
| 1 | Washington state history 19th century | `chief_seattle_Seattle19th.jpg` |
| 2 | Washington state history 20th century | `washington_state_history_20th.jpg` |
| 3 | Washington state history 21st century | `washington_state20th.jpg` (or add a 21st-specific file) |
| 4 | Technology & AI 1 | `tech_ai_1.jpg` |
| 5 | *(Review)* | — |
| 6 | Technology & AI 2 | `tech_ai_2.jpg` |
| 7–11 | US history 18th–21st | `us_history_18th.jpg` … `us_history_21st.jpg` |
| 12–14 | Sports, Climate, Pop culture | `sports_1.jpg`, `climate_sustainability.jpg`, `pop_culture.jpg` |
| 16–19 | Space, Fitness, Sleep, Women in STEM | `space_astronomy.jpg`, `fitness_nutrition.jpg`, `sleep.jpg`, `women_in_stem.jpg` |
| 21–24 | Women in US history, Philosophy, Mental health 1 & 2 | `women_in_us_history.jpg`, `mental_health_1_and_2.jpg` |
| 5, 10, 15, 20, 25 | Review weeks | No image (theme color + icon only) |

To change the mapping, edit **`WEEK_TO_THEME_FILE`** in `convert_and_plug_photos.py`.

Supported formats: `.png`, `.jpg`, `.jpeg`. If a file fails ("cannot identify image file"), re-export it as a standard JPEG or PNG.

## Convert to B&W and plug into the app

From the **project root** (or from `SATVocabApp`):

```bash
# Using the Python script (requires Python 3 and Pillow: pip install Pillow)
python3 SATVocabApp/vocabTopics_photos/convert_and_plug_photos.py
```

The script will:

1. Find all `WeekN.png` / `WeekN.jpg` or `0N.png` (e.g. `01.png` … `25.png`) in `vocabTopics_photos`.
2. Convert each image to **grayscale** (black and white).
3. Write assets into `SATVocabApp/Assets.xcassets/Week1Theme.imageset/` … `Week25Theme.imageset/` with the correct `Contents.json` so Xcode uses them.

After running, add the new/updated imagesets to your Xcode target's **Copy Bundle Resources** if they are not already included by the asset catalog.

## Week → theme (reference)

The app assigns themes to non-review weeks in this order (from `LessonGroup.scrambledThemes()`, seed 12345). Use this to pick or name photos:

- **Week 1–4, 6–9, 11–14, 16–19, 21–24** → one of the 20 themes (e.g. Washington state history 19th century, US history 18th century, Technology & AI 1, Sports, etc.).
- **Week 5** → First Review Week  
- **Week 10** → Second Review Week  
- **Week 15** → Third Review Week  
- **Week 20** → Fourth Review Week  
- **Week 25** → Fifth Review Week  

Asset names in the app are **Week1Theme** … **Week25Theme** (by week number, not theme name).
