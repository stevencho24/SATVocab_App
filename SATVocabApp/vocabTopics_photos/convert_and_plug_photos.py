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
# Review weeks (5, 10, 15, 20, 25) = None. Script matches by stem (e.g. tech_ai_1).
# File types may be .png or .jpg; script checks both via find_file.
WEEK_TO_THEME_FILE: dict[int, Optional[str]] = {
    1: "chief_seattle_Seattle19th.png",
    2: "washington_state_history_20th.png",
    3: "washington_state21st.png",
    4: "tech_ai_1.png",
    5: None,   # REVIEW
    6: "tech_ai_2.png",
    7: "sports_1.png",
    8: "climate_sustainability.png",
    9: "pop_culture.png",
    10: None,  # REVIEW
    11: "space_astronomy.png",
    12: "fitness_nutrition.png",
    13: "sleep.png",
    14: "women_in_stem.png",
    15: None,  # REVIEW
    16: "women_in_us_history.png",
    17: "philosophy_ethics.png",
    18: "us_history_18th.png",
    19: "us_history_19th.png",
    20: None,  # REVIEW
    21: "us_history_20th.png",
    22: "us_history_21st.png",
    23: "mental_health_1_and_2.png",
    24: "mental_health_1_and_2.png",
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
