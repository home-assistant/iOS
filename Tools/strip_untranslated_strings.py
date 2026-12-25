#!/usr/bin/env python3
"""Drop the untranslated text from the `Localizable.strings` of a built app.

Lokalise exports the English text for every key a language has no translation for, so each language
carries its own copy of the English. `LocalizedManager` falls back to English when a key is missing,
which makes those copies redundant. The watch app runs this at build time to stay under the App
Store's 75 MB limit.

Usage:
    python3 Tools/strip_untranslated_strings.py <path to the built app's resources>
"""

import plistlib
import subprocess
import sys
from pathlib import Path

TABLE = "Localizable.strings"

# The system reads these straight from the bundle, without the fallback of `LocalizedManager`.
KEPT_PREFIXES = ("app_intents.", "app_shortcuts.", "widgets.")


def read_strings(path):
    xml = subprocess.run(
        ["/usr/bin/plutil", "-convert", "xml1", "-o", "-", str(path)],
        check=True,
        stdout=subprocess.PIPE,
    ).stdout
    return plistlib.loads(xml)


def translated(strings, english):
    return {
        key: value
        for key, value in strings.items()
        if key.startswith(KEPT_PREFIXES) or english.get(key) != value
    }


def main():
    if len(sys.argv) != 2:
        print(__doc__, file=sys.stderr)
        return 2

    resources = Path(sys.argv[1])
    english_path = resources / "en.lproj" / TABLE
    if not english_path.is_file():
        print(f"error: {english_path} does not exist", file=sys.stderr)
        return 1

    english = read_strings(english_path)
    saved = 0
    for path in sorted(resources.glob(f"*.lproj/{TABLE}")):
        if path == english_path:
            continue
        size = path.stat().st_size
        strings = translated(read_strings(path), english)
        path.write_bytes(plistlib.dumps(strings, fmt=plistlib.FMT_BINARY))
        saved += size - path.stat().st_size

    print(f"Removed {saved / 1_000_000:.1f} MB of untranslated strings from {resources.name}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
