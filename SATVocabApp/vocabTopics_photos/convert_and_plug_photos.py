#!/usr/bin/env python3
"""
Convert images in vocabTopics_photos to black-and-white and add them to
SATVocabApp Assets.xcassets as Week1Theme ... Week25Theme.
Supports: (1) WeekN.png / 01.png style names, (2) theme-based filenames via mapping.
Requires: Python 3, Pillow (pip install Pillow).
Run from repo root or from SATVocabApp.
"""
import os
import re
import json
from pathlib import Path
from typing import Optional

try:
    from PIL import Image
except ImportError:
    print("Please install Pillow: pip install Pillow")
    raise SystemExit(1)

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
WEEK_TO_THEME_FILE: dict[int, Optional[str]] = {
    1: "chief_seattle_Seattle19th.jpg",
    2: "washington_state_history_20th.jpg",
    3: "washington_state20th.jpg",  # or add washington_state_21st.jpg when you have it
    4: "tech_ai_1.jpg",
    5: None,   # REVIEW
    6: "tech_ai_2.jpg",
    7: "us_history_18th.jpg",
    8: "us_history_19th.jpg",
    9: "us_history_20th.jpg",
    10: None,  # REVIEW
    11: "us_history_21st.jpg",
    12: "sports_1.jpg",
    13: "climate_sustainability.jpg",
    14: "pop_culture.jpg",
    15: None,  # REVIEW
    16: "space_astronomy.jpg",
    17: "fitness_nutrition.jpg",
    18: "sleep.jpg",
    19: "women_in_stem.jpg",
    20: None,  # REVIEW
    21: "women_in_us_history.jpg",
    22: "mental_health_1_and_2.jpg",  # Philosophy and Ethics — use same if no dedicated photo
    23: "mental_health_1_and_2.jpg",
    24: "mental_health_1_and_2.jpg",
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
    """Find file by name (case-insensitive) in photos_dir."""
    target = filename.lower()
    for f in photos_dir.iterdir():
        if f.suffix.lower() in (".png", ".jpg", ".jpeg") and f.name.lower() == target:
            return f
    return None

def convert_to_grayscale(src: Path) -> Image.Image:
    """Open image and convert to grayscale (B&W)."""
    img = Image.open(src).convert("RGB")
    return img.convert("L")  # grayscale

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

    # 1) WeekN / 0N style
    for f in photos_dir.iterdir():
        if f.suffix.lower() in extensions:
            w = week_number_from_filename(f.name)
            if w is not None:
                found[w] = f

    # 2) Theme-based mapping
    for week, theme_file in WEEK_TO_THEME_FILE.items():
        if week in found or theme_file is None:
            continue
        path = find_file(theme_file, photos_dir)
        if path is not None:
            found[week] = path

    if not found:
        print("No matching images in", photos_dir)
        return

    for week in sorted(found.keys()):
        src = found[week]
        imageset_dir = ensure_imageset(week)
        out_name = f"Week{week}Theme.png"
        out_path = imageset_dir / out_name
        try:
            img = convert_to_grayscale(src)
            img.save(out_path, "PNG")
            write_contents_json(imageset_dir, out_name)
            print(f"Week {week}: {src.name} -> B&W -> {out_name}")
        except Exception as e:
            print(f"Week {week}: failed - {e}")

if __name__ == "__main__":
    main()
