#!/usr/bin/env python3
"""Skip Apple CI only for a complete diff of known documentation files."""
import re
import subprocess
import sys


def documentation(path: bytes) -> bool:
    if path in {
        b"README.md", b"CHANGELOG.md", b"llms.txt", b"mcp-server/README.md",
        b"Examples/Patterns/README.md", b"LubaUIShowcase/README.md",
    }:
        return True
    if path.startswith((b"docs/", b"Sources/LubaUI/LubaUI.docc/")):
        return path.endswith(b".md")
    return path.startswith(b"assets/") and path.endswith((b".md", b".jpg", b".png", b".mp4"))


def docs_only(base: str, head: str = "HEAD") -> bool:
    # Manual runs have no base. A branch creation has an all-zero base.
    if not re.fullmatch("[0-9a-f]{40}", base) or base == "0" * 40:
        return False
    if head != "HEAD" and not re.fullmatch("[0-9a-f]{40}", head):
        return False
    try:
        # Include deletions and both sides of renames. Never split paths on
        # whitespace, interpret them in a shell, or rely on truncated API lists.
        diff = subprocess.check_output([
            "git", "diff", "--raw", "-z", "--no-renames", "--no-ext-diff",
            "--ignore-submodules=none", base, head, "--",
        ])
    except (OSError, subprocess.CalledProcessError):
        print("Cannot compare revisions. Running all checks.", file=sys.stderr)
        return False

    fields = diff.split(b"\0")
    if not diff or fields.pop() or len(fields) % 2:
        return False
    for metadata, path in zip(fields[::2], fields[1::2]):
        # Symlinks, executable files and submodules always get the full suite.
        if not metadata.startswith((b":100644 100644 ", b":000000 100644 ", b":100644 000000 ")):
            return False
        if not documentation(path):
            return False
    return True


if __name__ == "__main__":
    print("docs_only=true" if docs_only(*sys.argv[1:]) else "docs_only=false")
