#!/usr/bin/env python3
"""Create an isolated Xcode project using this checkout, without changing the app pin."""
import argparse
import json
from pathlib import Path
import re
import shutil
import tempfile

PACKAGE = re.compile(
    r'isa = XCRemoteSwiftPackageReference;\s*'
    r'repositoryURL = "https://github.com/ermanakar/LubaUI(?:\.git)?";\s*'
    r'requirement = \{\s*kind = upToNextMajorVersion;\s*minimumVersion = ([^;]+);\s*\};'
)
SITES = {"App/AppShellView.swift": 1, "Features/Screening/ScreeningView.swift": 2}
FIELD = re.compile(r"(?m)^[ \t]*(WirkraumTextField|LubaTextField)\s*\(")
WRAPPER = "Design/WirkraumTextField.swift"


def version(value):
    if not isinstance(value, str) or not re.fullmatch(r"[0-9]+\.[0-9]+\.[0-9]+", value):
        raise ValueError(f"Expected a stable LubaUI version, found {value!r}")
    return tuple(map(int, value.split(".")))


def verify_pin(project, minimum):
    lock = project / "project.xcworkspace/xcshareddata/swiftpm/Package.resolved"
    pins = [pin for pin in json.loads(lock.read_text())["pins"] if pin["identity"] == "lubaui"]
    if len(pins) != 1 or pins[0]["kind"] != "remoteSourceControl" or pins[0]["location"] not in (
        "https://github.com/ermanakar/LubaUI", "https://github.com/ermanakar/LubaUI.git"
    ):
        raise ValueError("Expected one published LubaUI pin in Package.resolved")
    state = pins[0]["state"]
    resolved = version(state["version"])
    if resolved < minimum or resolved[0] != minimum[0] or not re.fullmatch("[0-9a-f]{40}", state["revision"]):
        raise ValueError("Package.resolved does not match the project's LubaUI requirement")


def uses_wrapper(app, pbx, minimum):
    # Refuse partial migrations and unexpected call sites before modifying a copy.
    calls = {}
    for path in app.rglob("*.swift"):
        code = path.read_text()
        names = FIELD.findall(code)
        if names != re.findall(r"\b(WirkraumTextField|LubaTextField)\s*\(", code):
            raise ValueError(f"Review unexpected inline text field references in {path.name}")
        if names:
            calls[path.relative_to(app).as_posix()] = names
    legacy = {path: ["WirkraumTextField"] * count for path, count in SITES.items()}
    migrated = {path: ["LubaTextField"] * count for path, count in SITES.items()}
    if calls not in (legacy, migrated):
        raise ValueError("Expected one address field and two screening fields of the same type")
    old = calls == legacy
    if (app / WRAPPER).is_file() != old or ("WirkraumTextField.swift" in pbx) != old:
        raise ValueError("Wrapper source and Xcode references do not match the field migration")
    if not old and minimum < (0, 4, 0):
        raise ValueError("Migrated inputs require a minimum LubaUI version of 0.4.0")
    return old


parser = argparse.ArgumentParser()
parser.add_argument("repository", type=Path, help="Wirkraum repository root")
parser.add_argument("--use-library-fields", action="store_true",
                    help="Copy and verify all three inputs, replacing legacy wrappers only in the copy")
args = parser.parse_args()
source = args.repository.resolve()
library = Path(__file__).resolve().parents[1]
project = source / "ios/Wirkraum.xcodeproj"
if not project.is_dir():
    parser.error("Expected ios/Wirkraum.xcodeproj in the supplied repository")

try:
    text = (project / "project.pbxproj").read_text()
    references = PACKAGE.findall(text)
    if len(references) != 1:
        parser.error("Expected one LubaUI package reference with an upToNextMajorVersion requirement")
    minimum = version(references[0])
    verify_pin(project, minimum)
    migrate = args.use_library_fields and uses_wrapper(source / "ios/Wirkraum", text, minimum)
except (OSError, ValueError, KeyError, TypeError) as error:
    parser.error(str(error))

destination = Path(tempfile.mkdtemp(prefix="lubaui-wirkraum-"))
(destination / "ios").mkdir()
for child in (source / "ios").iterdir():
    if child.name == "Wirkraum" and args.use_library_fields:
        target = destination / "ios" / child.name
        shutil.copytree(child, target)
        if migrate:
            for name in SITES:
                path = target / name
                path.write_text(FIELD.sub(lambda m: m[0].replace(m[1], "LubaTextField"), path.read_text()))
            # Keep the legacy project file reference, but compile without the wrapper.
            (target / WRAPPER).write_text("// Using LubaTextField in this isolated build.\n")
    elif child.name != "Wirkraum.xcodeproj":
        (destination / "ios" / child.name).symlink_to(child, target_is_directory=child.is_dir())
for name in ("dist", "data"):
    (destination / name).symlink_to(source / name, target_is_directory=True)
copied = destination / "ios/Wirkraum.xcodeproj"
shutil.copytree(project, copied, ignore=shutil.ignore_patterns("xcuserdata", "project.xcworkspace"))
local_path = json.dumps(str(library), ensure_ascii=False)
replacement = f"isa = XCLocalSwiftPackageReference;\n\t\t\trelativePath = {local_path};"
text = PACKAGE.sub(lambda _: replacement, text)
(copied / "project.pbxproj").write_text(text.replace(
    'XCRemoteSwiftPackageReference "LubaUI"', 'XCLocalSwiftPackageReference "LubaUI"'
))
print(destination)
