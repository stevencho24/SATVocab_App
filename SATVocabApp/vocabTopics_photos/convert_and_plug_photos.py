#!/usr/bin/env python3
"""
Copy/rename images from vocabTopics_photos into SATVocabApp Assets.xcassets
as Week1Theme ... Week25Theme. No image processing; originals (e.g. PNG with
transparency) are used as-is.
Supports: (1) WeekN.png / 01.png style names, (2) theme-based filenames via mapping.
Requires: Python 3 only (no Pillow).
Run from repo root or from SATVocabApp.
"""
import re
import json
import shutil
from pathlib import Path
from typing import Optional

# Directory of this script
SCRIPT_DIR = Path(__file__).resolve().parent
# SATVocabApp app folder (parent of script dir)
APP_DIR = SCRIPT_DIR.parent
# Repo root (parent of SATVocabApp) — user photos may live here
REPO_ROOT = APP_DIR.parent
ASSETS = APP_DIR / "Assets.xcassets"
# Check both script dir and repo-root vocabTopics_photos
PHOTOS_DIRS = [SCRIPT_DIR, REPO_ROOT / "vocabTopics_photos"]

# Week number (1-25) -> theme-based filename (must exist in one of PHOTOS_DIRS).
# Matches LessonGroup.scrambledThemes() order (seed 12345). Review weeks (5,10,15,20,25) = None.
# This mapping is by app theme: Week N shows the theme at themeIndexForWeek(N); the filename
# here must match that theme (see PROJECT_OVERVIEW.md "Week/Theme Photos" and PHOTOS_README.md).
# File types may be .png or .jpg; script checks both via find_file.
WEEK_TO_THEME_FILE: dict[int, Optional[str]] = {
    1: "chief_seattle_Seattle19th.png",           # Washington state history 19th century
    2: "washington_state_history_20th.png",      # Washington state history 20th century
    3: "washington_state20th.png",               # Washington state history 21st century (no 21st PNG; stem matches 20th)
    4: "tech_ai_1.png",                          # Technology & AI 1
    5: None,   # REVIEW
    6: "tech_ai_2.png",                          # Technology & AI 2
    7: "us_history_18th.png",                    # US history 18th century
    8: "us_history_19th.png",                    # US history 19th century
    9: "us_history_20th.png",                    # US history 20th century
    10: None,  # REVIEW
    11: "us_history_21st.png",                   # US history 21st century
    12: "sports_1.png",                          # Sports
    13: "climate_sustainability.png",            # Climate change sustainability
    14: "pop_culture.png",                       # Pop culture social media trends
    15: None,  # REVIEW
    16: "space_astronomy.png",                   # Space astronomy
    17: "fitness_nutrition.png",                 # Fitness and nutrition
    18: "sleep.png",                             # Sleep
    19: "women_in_stem.png",                     # Women in STEM
    20: None,  # REVIEW
    21: "women_in_us_history.png",               # Women in US history
    22: "mental_health_1_and_2.png",             # Philosophy and Ethics (no dedicated PNG; reuse)
    23: "mental_health_1_and_2.png",            # Mental health and Self Improvement 1
    24: "mental_health_1_and_2.png",            # Mental health and Self Improvement 2
    25: None,  # REVIEW
}

def week_number_from_filename(name: str) -> Optional[int]:
    """Parse week number from filename. Returns 1-25 or None."""
    base = Path(name).stem
    m = re.match(r"Week?(\d{1,2})$", base, re.I)
    if m:
        n = int(m.group(1))
        if 1 <= n <= 25:
            return n
    m = re.match(r"^(\d{1,2})$", base)
    if m:
        n = int(m.group(1))
        if 1 <= n <= 25:
            return n
    return None

def find_photos_dir() -> Optional[Path]:
    """Return the first photos dir that exists and has image files."""
    for d in PHOTOS_DIRS:
        if d.is_dir():
            for f in d.iterdir():
                if f.suffix.lower() in (".png", ".jpg", ".jpeg"):
                    return d
    return None

def find_file(filename: str, photos_dir: Path) -> Optional[Path]:
    """Find file by stem (case-insensitive); accepts .png, .jpg, .jpeg."""
    target_stem = Path(filename).stem.lower()
    for f in photos_dir.iterdir():
        if f.suffix.lower() in (".png", ".jpg", ".jpeg") and f.stem.lower() == target_stem:
            return f
    return None

def ensure_imageset(week: int) -> Path:
    """Ensure WeekNTheme.imageset exists; return path to that folder."""
    name = f"Week{week}Theme.imageset"
    folder = ASSETS / name
    folder.mkdir(parents=True, exist_ok=True)
    return folder

def write_contents_json(imageset_dir: Path, filename: str):
    """Write Contents.json for an imageset."""
    contents = {
        "images": [
            {"filename": filename, "idiom": "universal", "scale": "1x"},
            {"filename": filename, "idiom": "universal", "scale": "2x"},
            {"filename": filename, "idiom": "universal", "scale": "3x"},
        ],
        "info": {"author": "xcode", "version": 1},
    }
    with open(imageset_dir / "Contents.json", "w") as f:
        json.dump(contents, f, indent=2)

def main():
    photos_dir = find_photos_dir()
    if not photos_dir:
        print("No vocabTopics_photos folder with images found. Tried:", PHOTOS_DIRS)
        return
    if not ASSETS.is_dir():
        print("Assets directory not found:", ASSETS)
        return

    extensions = (".png", ".jpg", ".jpeg")
    found: dict[int, Path] = {}

    # 1) Theme-based mapping (preferred): matches app theme order from LessonGroup.scrambledThemes()
    for week, theme_file in WEEK_TO_THEME_FILE.items():
        if theme_file is None:
            continue
        path = find_file(theme_file, photos_dir)
        if path is not None:
            found[week] = path

    # 2) WeekN / 0N style fallback for weeks still missing (e.g. no theme file found)
    for f in photos_dir.iterdir():
        if f.suffix.lower() in extensions:
            w = week_number_from_filename(f.name)
            if w is not None and w not in found:
                found[w] = f

    if not found:
        print("No matching images in", photos_dir)
        return

    for week in sorted(found.keys()):
        src = found[week]
        imageset_dir = ensure_imageset(week)
        ext = src.suffix.lower()
        out_name = f"Week{week}Theme{ext}"
        out_path = imageset_dir / out_name
        try:
            shutil.copy2(src, out_path)
            write_contents_json(imageset_dir, out_name)
            print(f"Week {week}: {src.name} -> {out_name}")
        except Exception as e:
            print(f"Week {week}: failed - {e}")

if __name__ == "__main__":
    main()
