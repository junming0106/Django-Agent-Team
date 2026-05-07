#!/usr/bin/env bash
# Capture UI screenshots for agent-assisted frontend verification.

set -euo pipefail

usage() {
  cat <<'EOF'
Usage:
  bash scripts/agent-screenshot.sh <url> [name]
  bash scripts/agent-screenshot.sh help

Environment:
  SCREENSHOT_DIR=.agent-artifacts/screenshots
  SCREENSHOT_VIEWPORTS=desktop=1440x1000,mobile=390x844
  SCREENSHOT_WAIT_MS=1000
  SCREENSHOT_FULL_PAGE=1
  SCREENSHOT_REFERENCE=/path/to/reference.png
  SCREENSHOT_REQUIRE_TEXT="Save,Cancel"

Examples:
  bash scripts/agent-screenshot.sh http://127.0.0.1:8000/ home
  SCREENSHOT_REFERENCE=docs/reference.png bash scripts/agent-screenshot.sh http://127.0.0.1:8000/dashboard dashboard
  SCREENSHOT_REQUIRE_TEXT="Dashboard,Revenue" bash scripts/agent-screenshot.sh http://127.0.0.1:8000/dashboard dashboard

Install Playwright if needed:
  python -m pip install playwright
  python -m playwright install chromium
EOF
}

if [ "${1:-}" = "help" ] || [ "${1:-}" = "-h" ] || [ "${1:-}" = "--help" ]; then
  usage
  exit 0
fi

url="${1:-}"
name="${2:-page}"

if [ -z "$url" ]; then
  usage >&2
  exit 2
fi

if ! python - <<'PY' >/dev/null 2>&1
from playwright.sync_api import Error as PlaywrightError
from playwright.sync_api import sync_playwright
PY
then
  echo "FAIL Python Playwright is not installed." >&2
  echo "Install it with:" >&2
  echo "  python -m pip install playwright" >&2
  echo "  python -m playwright install chromium" >&2
  exit 1
fi

export AGENT_SCREENSHOT_URL="$url"
export AGENT_SCREENSHOT_NAME="$name"

python - <<'PY'
import json
import os
import re
import shutil
import sys
from datetime import datetime
from pathlib import Path

from playwright.sync_api import sync_playwright

url = os.environ["AGENT_SCREENSHOT_URL"]
name = re.sub(r"[^A-Za-z0-9_.-]+", "-", os.environ.get("AGENT_SCREENSHOT_NAME", "page")).strip("-") or "page"
base_dir = Path(os.environ.get("SCREENSHOT_DIR", ".agent-artifacts/screenshots"))
timestamp = datetime.now().strftime("%Y%m%d-%H%M%S")
out_dir = base_dir / f"{timestamp}-{name}"
out_dir.mkdir(parents=True, exist_ok=True)

viewport_spec = os.environ.get("SCREENSHOT_VIEWPORTS", "desktop=1440x1000,mobile=390x844")
wait_ms = int(os.environ.get("SCREENSHOT_WAIT_MS", "1000"))
full_page = os.environ.get("SCREENSHOT_FULL_PAGE", "1").lower() not in {"0", "false", "no"}
required_text = [item.strip() for item in os.environ.get("SCREENSHOT_REQUIRE_TEXT", "").split(",") if item.strip()]
reference = os.environ.get("SCREENSHOT_REFERENCE", "").strip()

viewports = []
for raw in viewport_spec.split(","):
    raw = raw.strip()
    if not raw:
        continue
    label, _, size = raw.partition("=")
    width, _, height = size.partition("x")
    if not label or not width or not height:
        raise SystemExit(f"Invalid SCREENSHOT_VIEWPORTS item: {raw}")
    viewports.append((label, int(width), int(height)))

if not viewports:
    raise SystemExit("No valid viewports configured")

copied_reference = ""
if reference:
    ref_path = Path(reference).expanduser()
    if ref_path.exists():
        copied_reference = str(out_dir / f"reference{ref_path.suffix}")
        shutil.copyfile(ref_path, copied_reference)
    else:
        print(f"WARN reference screenshot not found: {reference}", file=sys.stderr)

results = {
    "url": url,
    "name": name,
    "out_dir": str(out_dir),
    "reference": copied_reference,
    "screenshots": [],
    "console": [],
    "page_errors": [],
    "required_text": required_text,
    "missing_text": [],
}

with sync_playwright() as p:
    try:
        browser = p.chromium.launch()
    except PlaywrightError as exc:
        print("FAIL Chromium is not installed for Playwright.", file=sys.stderr)
        print("Install it with:", file=sys.stderr)
        print("  python -m playwright install chromium", file=sys.stderr)
        print(str(exc), file=sys.stderr)
        raise SystemExit(1)
    try:
        for label, width, height in viewports:
            page = browser.new_page(viewport={"width": width, "height": height})
            page.on("console", lambda msg: results["console"].append({
                "type": msg.type,
                "text": msg.text,
            }))
            page.on("pageerror", lambda exc: results["page_errors"].append(str(exc)))
            page.goto(url, wait_until="networkidle")
            page.wait_for_timeout(wait_ms)

            body_text = page.locator("body").inner_text(timeout=5000)
            for text in required_text:
                if text not in body_text and text not in results["missing_text"]:
                    results["missing_text"].append(text)

            path = out_dir / f"{name}-{label}-{width}x{height}.png"
            page.screenshot(path=str(path), full_page=full_page)
            results["screenshots"].append({
                "label": label,
                "width": width,
                "height": height,
                "path": str(path),
            })
            page.close()
    finally:
        browser.close()

manifest_json = out_dir / "manifest.json"
manifest_md = out_dir / "README.md"
manifest_json.write_text(json.dumps(results, ensure_ascii=False, indent=2), encoding="utf-8")

lines = [
    f"# Screenshot Check: {name}",
    "",
    f"- URL: `{url}`",
    f"- Output: `{out_dir}`",
    f"- Reference: `{copied_reference or 'none'}`",
    f"- Required text: `{', '.join(required_text) if required_text else 'none'}`",
    f"- Missing text: `{', '.join(results['missing_text']) if results['missing_text'] else 'none'}`",
    "",
    "## Screenshots",
    "",
]
for item in results["screenshots"]:
    lines.append(f"- {item['label']} ({item['width']}x{item['height']}): `{item['path']}`")
lines.extend([
    "",
    "## Console",
    "",
])
if results["console"]:
    for item in results["console"][-30:]:
        lines.append(f"- {item['type']}: {item['text']}")
else:
    lines.append("- none")
lines.extend([
    "",
    "## Page Errors",
    "",
])
if results["page_errors"]:
    for item in results["page_errors"][-30:]:
        lines.append(f"- {item}")
else:
    lines.append("- none")
manifest_md.write_text("\n".join(lines) + "\n", encoding="utf-8")

print(f"Screenshot artifacts: {out_dir}")
for item in results["screenshots"]:
    print(f"- {item['label']}: {item['path']}")
if copied_reference:
    print(f"Reference copied: {copied_reference}")
if results["missing_text"]:
    print("Missing required text:")
    for text in results["missing_text"]:
        print(f"- {text}")
    raise SystemExit(1)
PY
