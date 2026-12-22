#!/usr/bin/env python3
"""Verify the isolated app trial on synthetic legacy and migrated projects."""
import json
import os
from pathlib import Path
import subprocess
import sys
import tempfile
import unittest


SCRIPT = Path(__file__).with_name("prepare-wirkraum-check.py").resolve()
URL = "https://github.com/ermanakar/LubaUI"


class TrialTests(unittest.TestCase):
    def setUp(self):
        temporary = tempfile.TemporaryDirectory()
        self.addCleanup(temporary.cleanup)
        self.root = Path(temporary.name).resolve()
        self.env = {"PATH": os.environ.get("PATH", os.defpath), "HOME": str(self.root),
                    "TMPDIR": str(self.root), "GIT_CONFIG_NOSYSTEM": "1"}
        self.source = self.root / "app"
        self.ios = self.source / "ios"
        self.app = self.ios / "Wirkraum"
        self.shell = self.app / "App/AppShellView.swift"
        self.screen = self.app / "Features/Screening/ScreeningView.swift"
        self.wrapper = self.app / "Design/WirkraumTextField.swift"
        self.pbx = self.ios / "Wirkraum.xcodeproj/project.pbxproj"
        self.lock = self.pbx.parent / "project.xcworkspace/xcshareddata/swiftpm/Package.resolved"
        for path in (self.shell, self.screen, self.wrapper, self.lock):
            path.parent.mkdir(parents=True)

    def fixture(self, legacy=False):
        version = "0.2.0" if legacy else "0.4.0"
        field = "WirkraumTextField" if legacy else "LubaTextField"
        self.shell.write_text(f'    {field}("Address")\n')
        self.screen.write_text(f'{field}("Coordinate")\n    {field}("Project")\n')
        if legacy:
            self.wrapper.write_text("struct WirkraumTextField {}\n")
        self.pbx.write_text(
            ('/* WirkraumTextField.swift */\n' if legacy else '') +
            f'isa = XCRemoteSwiftPackageReference; repositoryURL = "{URL}";\n'
            f'requirement = {{ kind = upToNextMajorVersion; minimumVersion = {version}; }};'
        )
        self.lock.write_text(json.dumps({"pins": [{
            "identity": "lubaui", "location": URL, "kind": "remoteSourceControl",
            "state": {"version": version, "revision": "b" * 40},
        }]}))

    def trial(self, success=True):
        def originals():
            return {p: p.read_bytes() for p in self.ios.rglob("*") if p.is_file()}

        before = originals()
        result = subprocess.run(
            [sys.executable, SCRIPT, self.source, "--use-library-fields"],
            cwd=self.root, env=self.env, capture_output=True, text=True,
        )
        self.assertEqual(originals(), before)
        if not success:
            self.assertNotEqual(result.returncode, 0)
            self.assertEqual(list(self.root.glob("lubaui-wirkraum-*")), [])
            return
        self.assertEqual(result.returncode, 0, result.stderr)
        destination = Path(result.stdout.strip())
        self.assertEqual(destination.parent, self.root)
        self.assertIn("XCLocalSwiftPackageReference", (destination / self.pbx.relative_to(self.source)).read_text())
        self.assertFalse((destination / self.lock.relative_to(self.source)).exists())
        for path in (self.shell, self.screen):
            copy = destination / path.relative_to(self.source)
            self.assertFalse(copy.samefile(path))
            self.assertEqual(copy.read_text(), path.read_text().replace("WirkraumTextField", "LubaTextField"))
        return destination / self.wrapper.relative_to(self.source)

    def test_migrate_only_in_legacy_copy(self):
        self.fixture(legacy=True)
        self.assertNotIn("struct WirkraumTextField", self.trial().read_text())

    def test_accept_migrated_app_without_recreating_wrapper(self):
        self.fixture()
        self.assertFalse(self.trial().exists())

    def test_reject_stale_wrapper_and_duplicate_reference(self):
        self.fixture()
        self.wrapper.write_text("struct WirkraumTextField {}\n")
        self.trial(success=False)
        self.wrapper.unlink()
        self.pbx.write_text(self.pbx.read_text() * 2)
        self.trial(success=False)

    def test_reject_partial_migration_or_unexpected_call_sites(self):
        self.fixture()
        self.shell.write_text("WirkraumTextField()")
        self.trial(success=False)
        self.shell.write_text("LubaTextField()\nLubaTextField()")
        self.trial(success=False)
        self.shell.write_text("LubaTextField()\nlet extra = LubaTextField()")
        self.trial(success=False)
        self.shell.write_text("LubaTextField()")
        self.shell.rename(self.app / "Other.swift")
        self.trial(success=False)

    def test_reject_stale_project_or_lockfile(self):
        self.fixture()
        original = self.lock.read_text()
        self.lock.write_text(original.replace(URL, "https://example.com/LubaUI"))
        self.trial(success=False)
        self.lock.write_text(original.replace("0.4.0", "1.0.0"))
        self.trial(success=False)
        self.lock.write_text(original.replace("0.4.0", "0.2.0"))
        self.trial(success=False)
        self.pbx.write_text(self.pbx.read_text().replace("0.4.0", "0.2.0"))
        self.trial(success=False)


if __name__ == "__main__":
    unittest.main()
