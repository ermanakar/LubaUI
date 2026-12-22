#!/usr/bin/env python3
"""Exercise CI's classifier against real Git trees in a disposable repository."""
import os
from pathlib import Path
import subprocess
import sys
import tempfile
import unittest


SCRIPT = Path(__file__).with_name("ci-scope.py").resolve()


class ScopeTests(unittest.TestCase):
    def setUp(self):
        temporary = tempfile.TemporaryDirectory()
        self.addCleanup(temporary.cleanup)
        self.repo = Path(temporary.name)
        # A Git hook can export the caller's repository and index despite cwd.
        self.env = {"PATH": os.environ.get("PATH", os.defpath), "HOME": str(self.repo),
                    "TMPDIR": str(self.repo), "GIT_CONFIG_NOSYSTEM": "1"}
        self.git("init", "--quiet")
        self.empty = self.git("write-tree")

    def git(self, *args):
        return subprocess.check_output(["git", *args], cwd=self.repo, env=self.env, text=True).strip()

    def tree(self, *files):
        self.git("read-tree", "--empty")
        for path in files:
            file = self.repo / path
            file.parent.mkdir(parents=True, exist_ok=True)
            file.write_text("test")
        self.git("add", "--", *files)
        return self.git("write-tree")

    def classify(self, base, head):
        return subprocess.run(
            [sys.executable, SCRIPT, base, head], cwd=self.repo, env=self.env,
            check=True, text=True, capture_output=True,
        ).stdout.strip()

    def test_docs_addition_deletion_and_rename(self):
        docs = self.tree("README.md", "llms.txt", "mcp-server/README.md",
                         "docs/Getting Started.md", "assets/showcase/lubaui.mp4",
                         "Sources/LubaUI/LubaUI.docc/GettingStarted.md")
        self.assertEqual(self.classify(self.empty, docs), "docs_only=true")
        self.assertEqual(self.classify(docs, self.empty), "docs_only=true")
        self.assertEqual(self.classify(docs, self.tree("docs/Guide.md")), "docs_only=true")

    def test_mixed_changes_and_renames_out_of_code(self):
        docs = self.tree("README.md")
        for path in ("Sources/LubaUI/View.swift", "Package.swift", "Package.resolved",
                     "LubaUIShowcase/App.xcodeproj/project.pbxproj", "Scripts/check.sh",
                     ".github/workflows/ci.yml", "Tests/VisualBaselines/a.png",
                     "mcp-server/package.json", "docs/run.py", "docs/a.md\ncode.swift",
                     "Examples/Patterns/Dashboard.swift", "unknown.txt"):
            with self.subTest(path=path):
                mixed = self.tree("README.md", path)
                self.assertEqual(self.classify(self.empty, mixed), "docs_only=false")
                self.assertEqual(self.classify(self.tree(path), docs), "docs_only=false")

    def test_symlink_with_documentation_name(self):
        (self.repo / "README.md").symlink_to("Package.swift")
        self.git("add", "README.md")
        self.assertEqual(self.classify(self.empty, self.git("write-tree")), "docs_only=false")

    def test_executable_bit_is_not_a_prose_change(self):
        before = self.tree("README.md")
        self.git("update-index", "--chmod=+x", "README.md")
        self.assertEqual(self.classify(before, self.git("write-tree")), "docs_only=false")

    def test_source_change_after_hundreds_of_documents(self):
        paths = [f"assets/image-{i}.png" for i in range(310)]
        mixed = self.tree(*paths, "mcp-server/src/index.ts")
        self.assertEqual(self.classify(self.empty, mixed), "docs_only=false")

    def test_incomplete_or_empty_comparisons(self):
        for base in ("", "0" * 40, "a" * 40, "--help", self.empty):
            with self.subTest(base=base):
                self.assertEqual(self.classify(base, self.empty), "docs_only=false")


if __name__ == "__main__":
    unittest.main()
