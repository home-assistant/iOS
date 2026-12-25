#!/usr/bin/env python3
"""Keep the watch app's own `Localizable.strings` in step with the strings its code uses.

The watch app has its own, much smaller `Localizable.strings`, because the app's one is too large for
the App Store's 75 MB limit on watch apps. `L10n` is generated from the app's file, so a string the
watch code uses has to be in both, or the watch shows its key.

Usage:
    python3 Tools/watch_strings.py          Add the missing strings, and remove the unused ones
    python3 Tools/watch_strings.py --check  Only fail when a string is missing
"""

import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
PROJECT = ROOT / "HomeAssistant.xcodeproj/project.pbxproj"
ACCESSORS = ROOT / "Sources/Shared/Resources/Swiftgen/Strings.swift"
APP_RESOURCES = ROOT / "Sources/App/Resources"
WATCH_RESOURCES = ROOT / "Sources/WatchApp/Resources"
TABLE = "Localizable.strings"

# The targets whose code runs on the watch and can read the table.
TARGETS = ("WatchApp", "Shared-watchOS", "Extensions-WatchWidgets")

ENTRY = re.compile(r'^"((?:[^"\\]|\\.)*)"\s*=\s*"(?:[^"\\]|\\.)*"\s*;', re.MULTILINE | re.DOTALL)
STRING_LITERAL = re.compile(r'"((?:[^"\\\n]|\\.)+)"')
REFERENCE = re.compile(r"\bL10n((?:\s*\.\s*`?\w+`?)+)")
ALIAS = re.compile(r"\b(?:typealias|let|var)\s+(\w+)\s*=\s*L10n((?:\.\w+)*?)(?:\.self)?[ \t]*$", re.MULTILINE)
PROJECT_TOKEN = re.compile(r'/\*.*?\*/|//[^\n]*|"((?:[^"\\]|\\.)*)"|([{}()=;,])|([^\s{}()=;,"]+)', re.DOTALL)


def parse_project(text):
    """Read the old-style property list Xcode writes its projects in."""
    tokens = [
        (match[2], match[1] if match[1] is not None else match[3])
        for match in PROJECT_TOKEN.finditer(text)
        if match.lastindex
    ]
    position = 0

    def value():
        nonlocal position
        symbol, word = tokens[position]
        position += 1
        if symbol == "{":
            result = {}
            while tokens[position][0] != "}":
                key = tokens[position][1]
                position += 2  # The key and its "="
                result[key] = value()
                position += 1  # ";"
            position += 1
            return result
        if symbol == "(":
            result = []
            while tokens[position][0] != ")":
                result.append(value())
                if tokens[position][0] == ",":
                    position += 1
            position += 1
            return result
        return word

    return value()


class Project:
    def __init__(self, text):
        self.objects = parse_project(text)["objects"]
        self.parents = {
            child: identifier
            for identifier, item in self.objects.items()
            for child in item.get("children", [])
        }

    def path(self, identifier):
        item = self.objects[identifier]
        own = item.get("path", "")
        if item.get("sourceTree") != "<group>" or identifier not in self.parents:
            return Path(own)
        return self.path(self.parents[identifier]) / own

    def swift_files(self, target_name):
        """The Swift files a target compiles, relative to the root of the repository."""
        identifier, target = next(
            (identifier, item)
            for identifier, item in self.objects.items()
            if item["isa"] == "PBXNativeTarget" and item["name"] == target_name
        )
        files = set()
        for phase in (self.objects[phase] for phase in target["buildPhases"]):
            if phase["isa"] == "PBXSourcesBuildPhase":
                references = (self.objects[file].get("fileRef") for file in phase["files"])
                files.update(self.path(reference) for reference in references if reference)

        # A synchronized folder of the target lists the files to leave out, and one of another target
        # the files to add.
        folders = set(target.get("fileSystemSynchronizedGroups", []))
        for folder, item in self.objects.items():
            if item["isa"] != "PBXFileSystemSynchronizedRootGroup":
                continue
            base = self.path(folder)
            exceptions = {
                base / file
                for exception in (self.objects[name] for name in item.get("exceptions", []))
                if exception.get("target") == identifier
                for file in exception.get("membershipExceptions", [])
            }
            if folder in folders:
                present = {file.relative_to(ROOT) for file in (ROOT / base).rglob("*.swift")}
                files.update(file for file in present if exceptions.isdisjoint({file, *file.parents}))
            else:
                files.update(exceptions)
        return {file for file in files if file.suffix == ".swift" and ROOT / file != ACCESSORS}


def accessor_keys(text):
    """The key of each accessor SwiftGen writes, such as `Watch.Home.title`."""
    keys = {}
    enums = []
    name = None
    for line in text.splitlines():
        indentation = len(line) - len(line.lstrip())
        if line.strip() == "}":
            while enums and enums[-1][1] >= indentation:
                enums.pop()
        elif match := re.match(r"\s*public enum (\w+)", line):
            enums.append((match[1], indentation))
        elif match := re.match(r"\s*public static (?:var|func) `?(\w+)", line):
            name = match[1]
        if match := re.search(r'L10n\.tr\("Localizable", "((?:[^"\\]|\\.)*)"', line):
            keys[".".join([enum for enum, _ in enums[1:]] + [name])] = match[1]
    return keys


def expand_aliases(source, accessors):
    """Write out what goes through `typealias Strings = L10n.Watch` or `let strings = L10n.Watch.self`."""
    expanded = set()
    while True:
        aliases = {
            name: path
            for name, path in ALIAS.findall(source)
            if name not in expanded and path[1:] not in accessors
        }
        if not aliases:
            return source
        for name, path in aliases.items():
            source = re.sub(rf"(?<![\w.]){name}(?=\s*\.)", f"L10n{path}", source)
            expanded.add(name)


def used_keys(sources, accessors, known):
    used = set()
    for source in sources:
        source = expand_aliases(source, accessors)
        used.update(key for key in STRING_LITERAL.findall(source) if key in known)
        for reference in REFERENCE.findall(source):
            parts = re.findall(r"\w+", reference)
            names = (".".join(parts[:count]) for count in range(len(parts), 0, -1))
            accessor = next((name for name in names if name in accessors), None)
            if accessor:
                used.add(accessors[accessor])
    return used


def read_entries(path):
    if not path.is_file():
        return {}
    return {match[1]: match[0] for match in ENTRY.finditer(path.read_text(encoding="utf-8"))}


def update(keys):
    for app_path in sorted(APP_RESOURCES.glob(f"*.lproj/{TABLE}")):
        path = WATCH_RESOURCES / app_path.parent.name / TABLE
        app, watch = read_entries(app_path), read_entries(path)
        # The English text is the app's, and the translations are what Lokalise has for the watch app.
        entries = {**watch, **app} if app_path.parent.name == "en.lproj" else {**app, **watch}
        path.parent.mkdir(parents=True, exist_ok=True)
        lines = [entries[key] for key in sorted(keys) if key in entries]
        path.write_text("\n".join(lines) + "\n", encoding="utf-8")


def main():
    arguments = sys.argv[1:]
    if arguments not in ([], ["--check"]):
        print(__doc__, file=sys.stderr)
        return 2

    project = Project(PROJECT.read_text(encoding="utf-8"))
    files = set().union(*(project.swift_files(target) for target in TARGETS))
    sources = [(ROOT / file).read_text(encoding="utf-8") for file in sorted(files)]
    accessors = accessor_keys(ACCESSORS.read_text(encoding="utf-8"))
    known = read_entries(APP_RESOURCES / "en.lproj" / TABLE).keys()
    keys = used_keys(sources, accessors, known) & known

    if not arguments:
        update(keys)
        print(f"The watch app uses {len(keys)} strings")
        return 0

    missing = sorted(keys - read_entries(WATCH_RESOURCES / "en.lproj" / TABLE).keys())
    if missing:
        print("The watch app uses strings its Localizable.strings doesn't have:", file=sys.stderr)
        print("\n".join(f"  {key}" for key in missing), file=sys.stderr)
        print("Run `python3 Tools/watch_strings.py` to add them.", file=sys.stderr)
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main())
