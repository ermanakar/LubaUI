#!/usr/bin/env python3
"""Exercise the actual release command in a disposable Git repository."""
from datetime import date, timedelta
import json
import os
from pathlib import Path
import subprocess
import sys
import tempfile
import unittest


SCRIPT = Path(__file__).with_name("check-release-accessibility.py").resolve()


class ReviewTests(unittest.TestCase):
    def setUp(self):
        temp = tempfile.TemporaryDirectory()
        self.addCleanup(temp.cleanup)
        self.root = Path(temp.name)
        # A Git hook can export the caller's repository and index despite cwd.
        self.env = {"PATH": os.environ.get("PATH", os.defpath), "HOME": str(self.root),
                    "TMPDIR": str(self.root), "GIT_CONFIG_NOSYSTEM": "1"}
        if "TZ" in os.environ:
            self.env["TZ"] = os.environ["TZ"]
        self.record = self.root / ".local/release/accessibility.json"
        source = self.root / "Sources/LubaUI/LubaUI.swift"
        source.parent.mkdir(parents=True)
        source.write_text('    public static let version = "1.2.3"\n')
        (self.root / ".gitignore").write_text(".local/\n")
        self.git("init", "--quiet")
        self.git("config", "user.email", "test@example.com")
        self.git("config", "user.name", "Test")
        self.git("config", "commit.gpgsign", "false")
        self.git("config", "tag.gpgsign", "false")
        self.git("add", ".")
        self.git("commit", "-qm", "candidate")
        self.check("--init", success=True)
        self.data = json.loads(self.record.read_text())
        self.data.update(reviewer="QA", date=date.today().isoformat())
        for family, device in self.data["devices"].items():
            device.update(model=family + " Pro", os="26.5", physical=True)
            for check in device["checks"].values():
                check.update(passed=True, observed="Verified the expected behavior in the fixture.")

    def git(self, *args):
        return subprocess.check_output(["git", *args], cwd=self.root, env=self.env, text=True).strip()

    def check(self, *args, success=False):
        result = subprocess.run([sys.executable, str(SCRIPT), *args], cwd=self.root,
                                env=self.env, capture_output=True, text=True)
        self.assertEqual(result.returncode == 0, success, result.stdout + result.stderr)
        self.assertNotIn("Traceback", result.stderr)

    def write(self):
        self.record.write_text(json.dumps(self.data))

    def test_blank_missing_or_malformed(self):
        self.check()
        self.record.write_text("{")
        self.check()
        self.check("--init")
        self.assertEqual(self.record.read_text(), "{")
        self.record.unlink()
        self.check("--tag", "1.2.3")
        self.assertEqual(self.git("tag"), "")

    def test_wrong_commit_and_dirty_tree(self):
        self.write()
        (self.root / "new.swift").touch()
        self.check()
        self.git("add", ".")
        self.check()
        self.git("commit", "-qm", "new candidate")
        self.check()

    def test_refuses_redirected_repository(self):
        self.write()
        self.env["GIT_DIR"] = str(self.root / ".git")
        self.check("--tag", "1.2.3")
        self.assertEqual(self.git("tag"), "")

    def test_requires_physical_devices(self):
        self.data["devices"]["iPad"]["physical"] = False
        self.write()
        self.check()
        self.data["devices"]["iPad"].update(physical=True, model="iPad Pro Simulator")
        self.write()
        self.check()
        del self.data["devices"]["iPad"]
        self.write()
        self.check()

    def test_incomplete_or_failed_check_cannot_tag(self):
        checks = self.data["devices"]["iPhone"]["checks"]
        for invalid in [None, {"passed": 1, "observed": "No vibration"},
                        {"passed": False, "observed": "Unexpected vibration"},
                        {"passed": True, "observed": " "}, {"passed": True, "observed": "TODO"}]:
            checks["haptics"] = invalid
            self.write()
            self.check("--tag", "1.2.3")
        del checks["haptics"]
        self.write()
        self.check("--tag", "1.2.3")
        self.assertEqual(self.git("tag"), "")

    def test_review_date_and_reviewer(self):
        self.data["date"] = (date.today() + timedelta(days=1)).isoformat()
        self.write()
        self.check()
        self.data.update(date=date.today().isoformat(), reviewer="")
        self.write()
        self.check()

    def test_check_is_read_only_and_tag_is_explicit(self):
        self.write()
        self.check(success=True)
        self.check("--tag", "1.2.4")
        self.assertEqual(self.git("tag"), "")
        self.check("--tag", "1.2.3", success=True)
        self.assertEqual(self.git("rev-parse", "1.2.3^{}"), self.git("rev-parse", "HEAD"))
        self.assertEqual(self.git("cat-file", "-t", "1.2.3"), "tag")
        self.check("--tag", "1.2.3")


if __name__ == "__main__":
    unittest.main()
