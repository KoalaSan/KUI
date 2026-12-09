#!/usr/bin/env python3
"""Validate the KUI icon sheet: shape metadata, unique silhouettes and 512 canvas."""
from __future__ import annotations

import json
import sys
import xml.etree.ElementTree as ET
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
ICONS = ROOT / "assets" / "icons"
EXPECTED = {
    "kalarm": "bell",
    "kdiary": "notebook",
    "kgallery": "photo-frame",
    "kloset": "hanger",
    "kmed": "medical-cross",
    "knotes": "page",
    "krutinas": "spiral",
    "ktransfer": "arrows",
}


def fail(message: str) -> None:
    print(f"FAIL {message}")
    raise SystemExit(1)


def main() -> int:
    if not ICONS.is_dir():
        fail(f"missing icon directory: {ICONS}")
    seen: dict[str, str] = {}
    for path in sorted(ICONS.glob("*.svg")):
        try:
            root = ET.parse(path).getroot()
        except ET.ParseError as exc:
            fail(f"{path.name}: invalid XML: {exc}")
        shape = root.attrib.get("data-kui-shape")
        if shape not in EXPECTED.values():
            fail(f"{path.name}: missing/unknown data-kui-shape={shape!r}")
        if EXPECTED.get(path.stem) != shape:
            fail(f"{path.name}: expected shape {EXPECTED.get(path.stem)!r}, got {shape!r}")
        if shape in seen:
            fail(f"duplicate shape {shape!r}: {seen[shape]} and {path.name}")
        seen[shape] = path.name
        if root.attrib.get("viewBox") != "0 0 512 512":
            fail(f"{path.name}: viewBox must be 0 0 512 512")
        if not root.findall(".//{http://www.w3.org/2000/svg}rect"):
            fail(f"{path.name}: missing background rect")
    missing = set(EXPECTED.values()) - set(seen)
    if missing:
        fail(f"missing shapes: {', '.join(sorted(missing))}")
    print(f"OK {len(seen)} KUI silhouettes: {', '.join(sorted(seen))}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
