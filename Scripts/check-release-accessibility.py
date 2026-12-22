#!/usr/bin/env python3
"""Check human device observations for a clean Swift release candidate."""
import argparse
from datetime import date
import json
import os
from pathlib import Path
import re
import subprocess
import sys


RECORD = Path(".local/release/accessibility.json")
CHECKS = ("voiceOver", "keyboard", "holdAndConfirm", "dynamicType",
          "reduceMotion", "increaseContrast", "reduceTransparency")


def git(*args):
    return subprocess.check_output(["git", *args], text=True).strip()


def template(commit):
    devices = {}
    for family in ("iPhone", "iPad"):
        checks = CHECKS + (("haptics",) if family == "iPhone" else ())
        devices[family] = {
            "model": "", "os": "", "physical": False,
            "checks": {name: {"passed": False, "observed": ""} for name in checks}
        }
    return {"commit": commit, "reviewer": "", "date": "", "devices": devices}


def require(condition, message):
    if not condition:
        raise ValueError(message)


def filled(value):
    return isinstance(value, str) and value.strip().lower() not in {
        "", "-", "n/a", "na", "todo", "pending", "pass", "passed", "ok", "unknown"
    }


def validate(report, commit):
    require(isinstance(report, dict) and report.get("commit") == commit,
            "Record must match the full candidate SHA. Start a fresh review for this commit.")
    require(filled(report.get("reviewer")), "Record the reviewer's initials.")
    when = report.get("date")
    require(isinstance(when, str) and re.fullmatch(r"\d{4}-\d{2}-\d{2}", when)
            and date.fromisoformat(when) <= date.today(), "Provide the review date (YYYY-MM-DD).")
    devices = report.get("devices")
    require(isinstance(devices, dict), "Missing device records.")
    for family, spec in template(commit)["devices"].items():
        device = devices.get(family)
        require(isinstance(device, dict) and device.get("physical") is True,
                f"{family} requires a physical review.")
        model = device.get("model")
        require(filled(model) and model.startswith(family + " ") and "simulator" not in model.lower()
                and filled(device.get("os")), f"Include the physical {family} model and OS.")
        checks = device.get("checks")
        require(isinstance(checks, dict) and checks.keys() == spec["checks"].keys(),
                f"Check the {family} review checklist against a fresh template.")
        for name, result in checks.items():
            require(isinstance(result, dict) and result.get("passed") is True
                    and filled(result.get("observed")), f"{family} {name} needs a pass and an observation.")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    mode = parser.add_mutually_exclusive_group()
    mode.add_argument("--init", action="store_true", help="Create a blank private review record")
    mode.add_argument("--tag", metavar="VERSION", help="Create a local annotated Swift tag after validation")
    args = parser.parse_args()
    redirected = ("GIT_DIR", "GIT_WORK_TREE", "GIT_COMMON_DIR", "GIT_INDEX_FILE",
                  "GIT_OBJECT_DIRECTORY", "GIT_NAMESPACE")
    require(not any(key in os.environ for key in redirected),
            "Use the checkout directly without repository overrides.")
    require(Path("Sources/LubaUI/LubaUI.swift").is_file()
            and Path(git("rev-parse", "--show-toplevel")).resolve() == Path.cwd(),
            "Run from the package root.")
    require(not git("status", "--porcelain", "--untracked-files=normal"),
            "Review a clean checkout. Commit or isolate changes first.")
    commit = git("rev-parse", "HEAD")
    if args.init:
        RECORD.parent.mkdir(parents=True, exist_ok=True)
        with RECORD.open("x", encoding="utf-8") as file:
            json.dump(template(commit), file, indent=2)
            file.write("\n")
        print(f"Created {RECORD} for {commit}. Complete the physical checks in docs/AccessibilityQA.md.")
        return
    require(RECORD.is_file(), f"Missing {RECORD}. Run with --init and follow docs/AccessibilityQA.md.")
    validate(json.loads(RECORD.read_text(encoding="utf-8")), commit)
    print(f"Device review recorded for {commit}.")
    if args.tag:
        version = args.tag
        source = git("show", f"{commit}:Sources/LubaUI/LubaUI.swift")
        require(re.fullmatch(r"\d+\.\d+\.\d+", version)
                and re.search(r'^\s*public static let version = "' + re.escape(version) + r'"\s*$', source, re.M),
                "Use the Swift version declared by the candidate.")
        git("tag", "-a", version, commit, "-m", f"LubaUI {version}")
        print(f"Created {version} locally. Nothing was pushed.")


if __name__ == "__main__":
    try:
        main()
    except (OSError, ValueError, subprocess.CalledProcessError) as error:
        sys.exit(f"Release review blocked. {error}")
