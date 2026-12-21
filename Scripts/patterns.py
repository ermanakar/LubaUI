#!/usr/bin/env python3
"""Build the offline MCP catalog from copyable Swift source. CI checks for drift."""
import argparse
import json
from pathlib import Path
import re

root = Path(__file__).resolve().parents[1]
folder = root / "Examples" / "Patterns"
catalog = root / "mcp-server" / "src" / "data" / "patterns.json"
recipes = [
    ("Authentication", "Switch between sign-in and registration with local validation.",
     "Test empty fields and visible errors.", "Check secure entry with VoiceOver."),
    ("Settings", "Edit a grouped draft and confirm a destructive reset.",
     "Verify toggle values are spoken.", "Test Cancel before confirming reset."),
    ("Onboarding", "Advance through a guided introduction with progress and back navigation.",
     "Verify title focus after each step.", "Repeat with Reduce Motion enabled."),
    ("Search results", "Search saved places with a cancellable delay, filters and empty states.",
     "Check saved status without color.", "Clear filters and verify the full list returns."),
    ("Dashboard", "Summarize weekly progress and complete individual tasks.",
     "Check task labels and checked states.", "Confirm the total remains legible at large sizes."),
    ("Detail", "Read a field record, expand notes and save it.",
     "Verify the disclosure state is spoken.", "Check the full save and remove labels at large sizes."),
    ("Subscription", "Compare two demo plans and review a simulated selection.",
     "Check price and interval are read together.", "Verify dismissal does not confirm a plan."),
    ("Offline", "Keep cached maps visible through refresh, failure and retry.",
     "Verify offline status is explicit.", "Check the updated list and retry control with VoiceOver."),
]


def build():
    items = []
    for title, description, *checks in recipes:
        name = title.title().replace(" ", "")
        source = (folder / f"{name}.swift").read_text(encoding="utf-8")
        if not re.search(rf"^struct {name}Pattern: View ", source, re.MULTILINE):
            raise ValueError(f"{name} must provide a standalone pattern")
        items.append(dict(id=title.lower().replace(" ", "_"), title=title,
                          description=description, source=source, accessibility=checks))
    return json.dumps(items, ensure_ascii=False, indent=2) + "\n"


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--check", action="store_true")
    args = parser.parse_args()
    content = build()
    if args.check:
        if not catalog.exists() or catalog.read_text(encoding="utf-8") != content:
            raise SystemExit("Pattern catalog is stale. Run python3 Scripts/patterns.py")
    else:
        catalog.write_text(content, encoding="utf-8")
