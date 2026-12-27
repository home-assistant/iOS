#!/usr/bin/env python3
"""Cut the watch app's own strings out of the app's: only those its code uses.

The app's `Localizable.strings` and `Frontend.strings` are too large for the App Store's 75 MB limit on
watch apps, so the watch app has a much smaller file of each. The accessors are generated from the
app's files, so a string the watch code uses has to be in the watch's file too, or the watch shows its
key. The translations are the app's: Lokalise knows nothing of these files.

Usage:
    python3 Tools/watch_strings.py          Write the files again
    python3 Tools/watch_strings.py --check  Only fail when a string is missing
"""

import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
PROJECT = ROOT / "HomeAssistant.xcodeproj/project.pbxproj"
SWIFTGEN = ROOT / "Sources/Shared/Resources/Swiftgen"
APP_RESOURCES = ROOT / "Sources/App/Resources"
WATCH_RESOURCES = ROOT / "Sources/WatchApp/Resources"
# Each table the watch has its own file of, with the enum and the file of its accessors.
TABLES = {"Localizable": ("L10n", "Strings.swift"), "Frontend": ("FrontendStrings", "FrontendStrings.swift")}

# The targets whose code runs on the watch and can read the table.
TARGETS = ("WatchApp", "Shared-watchOS", "Extensions-WatchWidgets")

# Code those targets compile for the iPhone's sake: the keys that match are never shown on the watch, unless
# another file uses them too. Take a file out of here before the watch starts to show its strings.
SHARED = "Sources/Shared/"
NOT_SHOWN = {
    "Sources/App/Settings/CarPlay/CarPlayConfig.swift": "",
    "Sources/App/Settings/CarPlay/CarPlayDashboardTab.swift": "",
    "Sources/App/Settings/Kiosk/KioskSettings.swift": "",
    SHARED + "API/Authentication/HANetworkingLocalization.swift": r"access_security_level|sensor_send_type",
    SHARED + "API/Models/WatchComplication.swift": "",
    SHARED + "API/Webhook/Sensors/CameraMotionSensor.swift": "",
    SHARED + "API/Webhook/Sensors/CameraStreamSensor.swift": "",
    SHARED + "API/Webhook/Sensors/Health/HealthKitMetricCategory.swift": "",
    SHARED + "API/Webhook/Sensors/Health/HealthKitMetricFooter.swift": "",
    SHARED + "API/Webhook/Sensors/Health/HealthKitService.swift": "",
    SHARED + "ClientEvents/Extensions/UNNotificationContent+ClientEvent.swift": "",
    SHARED + "ClientEvents/Model/ClientEvent.swift": "",
    # Complications without a name go by the style of their template.
    SHARED + "Common/Extensions/CLKComplication+Strings.swift": r"^(?!watch\.labels\.complication_template\.style\.)",
    SHARED + "Common/Extensions/XCGLogger+Export.swift": "",
    SHARED + "Domain/Domain+MainAction.swift": "",
    SHARED + "Domain/Service+Toggle.swift": "",
    # The words of the design system's components, none of which is on the watch.
    SHARED + "Environment/Environment.swift": "",
    SHARED + "Environment/ForceCloseWarningManager.swift": "",
    SHARED + "Environment/ServerAlerter.swift": "",
    SHARED + "Environment/TagManagerProtocol.swift": "",
    SHARED + "Environment/Updater.swift": "",
    SHARED + "MagicItem/MagicItem.swift": r"^widgets\.action\.name\.",
    SHARED + "Notifications/LocalPush/LocalPushManager.swift": "",
    SHARED + "Notifications/NotificationHistory.swift": "",
    SHARED + "Settings/CarPlayAssistDebugSettings.swift": "",
    SHARED + "Settings/SettingsStore.swift": "",
}

ENTRY = re.compile(r'^"((?:[^"\\]|\\.)*)"\s*=\s*"(?:[^"\\]|\\.)*"\s*;', re.MULTILINE | re.DOTALL)
STRING_LITERAL = re.compile(r'"((?:[^"\\\n]|\\.)+)"')
# A key whose last part is only known when the app runs: `"state::default::\\(state)"`.
STRING_PREFIX = re.compile(r'"((?:\w+::)+)\\\(')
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
        accessors = {SWIFTGEN / file for _, file in TABLES.values()}
        return {file for file in files if file.suffix == ".swift" and ROOT / file not in accessors}


def accessor_keys(text, enum, table):
    """The key of each accessor SwiftGen writes, such as `Watch.Home.title`."""
    call = re.compile(rf'{enum}\.tr\("{table}", "((?:[^"\\]|\\.)*)"')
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
        if match := call.search(line):
            keys[".".join([outer for outer, _ in enums[1:]] + [name])] = match[1]
    return keys


def expand_aliases(source, enum, accessors):
    """Write out what goes through `typealias Strings = L10n.Watch` or `let strings = L10n.Watch.self`."""
    alias = re.compile(
        rf"\b(?:typealias|let|var)\s+(\w+)\s*=\s*{enum}((?:\.\w+)*?)(?:\.self)?[ \t]*$", re.MULTILINE
    )
    expanded = set()
    while True:
        aliases = {
            name: path
            for name, path in alias.findall(source)
            if name not in expanded and path[1:] not in accessors
        }
        if not aliases:
            return source
        for name, path in aliases.items():
            source = re.sub(rf"(?<![\w.]){name}(?=\s*\.)", f"{enum}{path}", source)
            expanded.add(name)


def used_keys(source, enum, accessors, known):
    source = expand_aliases(source, enum, accessors)
    used = {key for key in STRING_LITERAL.findall(source) if key in known}
    prefixes = tuple(STRING_PREFIX.findall(source))
    used.update(key for key in known if prefixes and key.startswith(prefixes))
    for reference in re.findall(rf"\b{enum}((?:\s*\.\s*`?\w+`?)+)", source):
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


def write(table, keys):
    for source in sorted(APP_RESOURCES.glob(f"*.lproj/{table}.strings")):
        entries = read_entries(source)
        path = WATCH_RESOURCES / source.parent.name / source.name
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_text("".join(f"{entries[key]}\n" for key in sorted(keys) if key in entries), encoding="utf-8")


def main():
    arguments = sys.argv[1:]
    if arguments not in ([], ["--check"]):
        print(__doc__, file=sys.stderr)
        return 2

    project = Project(PROJECT.read_text(encoding="utf-8"))
    files = set().union(*(project.swift_files(target) for target in TARGETS))
    sources = {file: (ROOT / file).read_text(encoding="utf-8") for file in files}
    failed = False
    for table, (enum, file_name) in TABLES.items():
        accessors = accessor_keys((SWIFTGEN / file_name).read_text(encoding="utf-8"), enum, table)
        known = read_entries(APP_RESOURCES / "en.lproj" / f"{table}.strings").keys()
        keys = set()
        for file, source in sources.items():
            used = used_keys(source, enum, accessors, known) & known
            hidden = NOT_SHOWN.get(file.as_posix())
            keys.update(key for key in used if hidden is None or not re.search(hidden, key))

        if not arguments:
            write(table, keys)
            print(f"The watch app uses {len(keys)} strings of {table}.strings")
        elif missing := sorted(keys - read_entries(WATCH_RESOURCES / "en.lproj" / f"{table}.strings").keys()):
            failed = True
            print(f"The watch app uses strings its {table}.strings doesn't have:", file=sys.stderr)
            print("\n".join(f"  {key}" for key in missing), file=sys.stderr)
    if failed:
        print("Run `python3 Tools/watch_strings.py` to add them.", file=sys.stderr)
    return int(failed)


if __name__ == "__main__":
    sys.exit(main())
