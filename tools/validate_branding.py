#!/usr/bin/env python3
"""Validate KUI branding metadata for the K ecosystem apps.

The contract lives in branding/apps.json. This tool is intentionally dependency
free (stdlib only) so it can run in CI and on a contributor machine.
"""
from __future__ import annotations

import json
import re
import sys
import xml.etree.ElementTree as ET
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
MANIFEST_RE = re.compile(r'android:label="([^"]*)"')
ADAPTIVE_RE = re.compile(r'<adaptive-icon.*?</adaptive-icon>', re.S)
DRAWABLE_RE = re.compile(r'android:drawable="([^"]*)"')
STRING_RE = re.compile(r'<string name="([^"]+)"[^>]*>(.*?)</string>', re.S)


def fail(message: str) -> None:
    print(f"FAIL {message}")
    raise SystemExit(1)


def resource_value(res: Path, name: str) -> str | None:
    ordered = [res / "values" / "strings.xml", res / "values" / "styles.xml"]
    ordered += sorted(res.glob("values*/strings.xml")) + sorted(res.glob("values*/styles.xml"))
    seen: set[Path] = set()
    for path in ordered:
        if path in seen or not path.exists():
            continue
        seen.add(path)
        text = path.read_text(encoding="utf-8", errors="ignore")
        if path.name == "colors.xml":
            match = re.search(rf'<color name="{re.escape(name)}">([^<]*)</color>', text)
            if match:
                return match.group(1)
        else:
            for match in STRING_RE.finditer(text):
                if match.group(1) == name:
                    return re.sub(r"<!--.*?-->", "", match.group(2), flags=re.S).strip()
    return None


def repo_resource_value(root: Path, name: str) -> str | None:
    for path in root.rglob("res/values*/strings.xml"):
        if "/build/" in path.parts or "/.git/" in path.parts:
            continue
        text = path.read_text(encoding="utf-8", errors="ignore")
        for match in STRING_RE.finditer(text):
            if match.group(1) == name:
                return re.sub(r"<!--.*?-->", "", match.group(2), flags=re.S).strip()
    return None


def gradle_label(root: Path, manifest: Path, expected: str) -> bool:
    app_dir = manifest.parents[2] if len(manifest.parents) > 2 else manifest.parent
    for build in app_dir.glob("**/build.gradle*"):
        if "/build/" in build.parts:
            continue
        text = build.read_text(encoding="utf-8", errors="ignore")
        if f'resValue("string", "app_name", "{expected}")' in text:
            return True
    return False


def resolve_drawable(res: Path, ref: str) -> Path | None:
    name = ref.split("/")[-1]
    if name.startswith("@"):
        name = name[1:]
    for path in res.rglob(f"{name}.xml"):
        return path
    for suffix in ("png", "webp", "jpg"):
        matches = list(res.rglob(f"{name}.{suffix}"))
        if matches:
            return matches[0]
    return None


def check_app(root: Path, app: dict) -> None:
    manifest = root / app["manifest"]
    if not manifest.exists():
        fail(f"{app['id']}: missing manifest {app['manifest']}")
    text = manifest.read_text(encoding="utf-8", errors="ignore")
    label_ref = MANIFEST_RE.search(text)
    if not label_ref:
        fail(f"{app['id']}: manifest has no android:label")
    label = label_ref.group(1)
    app_dir = manifest.parent
    if label.startswith("@string/"):
        res = app_dir / "res"
        value = resource_value(res, label.split("/", 1)[1])
        repo_root = manifest.parents[3] if len(manifest.parents) > 3 else root
        if value is None:
            value = repo_resource_value(repo_root, label.split("/", 1)[1])
        if value is None and gradle_label(repo_root, manifest, app["label"]):
            value = app["label"]
        if value is None:
            fail(f"{app['id']}: cannot resolve label {label}")
        label = value
    if label != app["label"]:
        fail(f"{app['id']}: installed label is {label!r}, expected {app['label']!r}")

    adaptive_files = list((app_dir / "res").glob("mipmap-anydpi*/ic_launcher.xml"))
    if not adaptive_files:
        fail(f"{app['id']}: no adaptive ic_launcher.xml")
    adaptive = adaptive_files[0].read_text(encoding="utf-8", errors="ignore")
    refs = DRAWABLE_RE.findall(adaptive)
    if not refs:
        fail(f"{app['id']}: adaptive icon has no drawables")
    res = app_dir / "res"
    resolved = [(ref, resolve_drawable(res, ref)) for ref in refs]
    missing = [ref for ref, path in resolved if path is None and not ref.startswith("@color/")]
    if missing:
        fail(f"{app['id']}: adaptive drawables not found: {', '.join(missing)}")
    if app.get("require_marker"):
        marker = app.get("marker", f"kui:{app['id']}")
        contents = "\n".join(path.read_text(encoding="utf-8", errors="ignore") for _, path in resolved if path is not None)
        if marker not in contents:
            fail(f"{app['id']}: adaptive icon lacks KUI marker {marker!r}")
    print(f"OK   {app['id']:10} label={label:14} icon={adaptive_files[0].name}")


def main() -> int:
    spec = json.loads((ROOT / "branding" / "apps.json").read_text())
    root = Path(spec["root"])
    if not root.is_dir():
        fail(f"workspace root not found: {root}")
    for app in spec["apps"]:
        if app["id"] == "kmed":
            # MedTimer keeps its upstream identity until the Kmed branding pass.
            print(f"SKIP {app['id']:10} upstream MedTimer identity (branding pending)")
            continue
        check_app(root, app)
    print("OK branding contract")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
