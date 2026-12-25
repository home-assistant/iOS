#!/usr/bin/env python3
"""
Detect unused localization strings in the Home Assistant iOS app.

This script:
1. Parses Strings.swift to extract all L10n properties and their corresponding Localizable keys
2. Checks for usage of L10n properties in Swift source code, by their full path or through another name for an L10n enum
3. Double-checks for direct usage of Localizable keys in the codebase
4. Reports unused strings that can be safely removed
"""

import re
import subprocess
import sys
from pathlib import Path
from typing import Dict, List, NamedTuple, Set


class EnumContext(NamedTuple):
    """Represents an enum in the stack with its name and indentation level."""
    name: str
    indent: int


class L10nString:
    """Represents a localized string with its L10n property path and Localizable key."""
    
    def __init__(self, swift_property: str, localizable_key: str, line_number: int):
        self.swift_property = swift_property
        self.localizable_key = localizable_key
        self.line_number = line_number
    
    def __repr__(self):
        return f"L10nString({self.swift_property} -> {self.localizable_key})"


# An accessor may span lines when its string has arguments, so what follows its name is matched lazily.
ACCESSOR = re.compile(
    r'public static (?:var|func) `?(?P<name>\w+)`?[^{]*\{\s*return L10n\.tr\("Localizable",\s*"(?P<key>[^"]+)"'
)
METATYPE = re.compile(r'(?:let|var)\s+(?P<name>\w+)(?:\s*:[^=\n]+)?\s*=\s*(?P<path>\w+(?:\s*\.\s*\w+)*)\s*\.\s*self\b')
TYPEALIAS = re.compile(r'(?P<private>(?:file)?private\s+)?typealias (?P<name>\w+) = (?P<path>[\w.]+)')


def parse_strings_swift(strings_swift_path: Path) -> List[L10nString]:
    """
    Parse Strings.swift to extract all L10n properties and their Localizable keys.

    Returns a list of L10nString objects containing the Swift property path and
    corresponding Localizable key.
    """
    content = strings_swift_path.read_text(encoding='utf-8')
    accessors = {match.start(): match for match in ACCESSOR.finditer(content)}

    l10n_strings = []
    enum_stack: List[EnumContext] = []
    offset = 0
    for number, line in enumerate(content.split('\n'), start=1):
        indent = len(line) - len(line.lstrip())
        enum_match = re.match(r'\s*public enum (\w+)', line)
        accessor = accessors.get(offset + indent)
        if enum_match:
            # The generated file is indented consistently, so an enum ends where the indentation does.
            while enum_stack and enum_stack[-1].indent >= indent:
                enum_stack.pop()
            enum_stack.append(EnumContext(enum_match.group(1), indent))
        elif accessor:
            while enum_stack and enum_stack[-1].indent >= indent:
                enum_stack.pop()
            # The root enum is L10n itself, which is not part of the property path.
            path = [enum.name for enum in enum_stack[1:]] + [accessor.group('name')]
            l10n_strings.append(L10nString('.'.join(path), accessor.group('key'), number))
        offset += len(line) + 1

    return l10n_strings


def read_swift_files(repo_root: Path) -> List[str]:
    """
    Read every Swift file tracked by git, except the generated accessors.
    """
    result = subprocess.run(
        ['git', 'ls-files', '*.swift'],
        cwd=repo_root,
        capture_output=True,
        text=True,
        check=True
    )
    paths = [path for path in result.stdout.splitlines() if 'swiftgen' not in path.lower()]
    return [(repo_root / path).read_text(encoding='utf-8') for path in paths if (repo_root / path).exists()]


def resolve_aliases(aliases: Dict[str, str]) -> Dict[str, str]:
    """
    Keep the typealiases that lead to L10n, with the full path each stands for.
    """
    resolved = {'L10n': 'L10n'}
    pending = {name: path.removeprefix('Shared.') for name, path in aliases.items() if name != 'L10n'}
    while True:
        found = {
            name: resolved[path.split('.')[0]] + path[len(path.split('.')[0]):]
            for name, path in pending.items() if path.split('.')[0] in resolved
        }
        if not found:
            return resolved
        resolved.update(found)
        pending = {name: path for name, path in pending.items() if name not in found}


def find_used_properties(swift_files: List[str]) -> Set[str]:
    """
    Find the L10n properties the code names, directly or through another name for one of L10n's enums:
    a typealias, or a constant like `let logbook = L10n.NativeHome.Logbook.self`.

    Only the full path counts. The last component alone is not enough: `strings.title = ...` says
    nothing about any of the L10n properties called `title`. A path that ends in `self` stands for
    everything in that enum, because nothing tells where the code takes it.
    """
    shared_aliases = {
        match['name']: match['path']
        for content in swift_files for match in TYPEALIAS.finditer(content) if not match['private']
    }
    used = set()
    for content in swift_files:
        own_aliases = {
            match['name']: re.sub(r'\s', '', match['path'])
            for pattern in (METATYPE, TYPEALIAS) for match in pattern.finditer(content)
        }
        # Those are followed by name instead, so they do not stand for the whole enum.
        content = METATYPE.sub('', content)
        aliases = resolve_aliases({**shared_aliases, **own_aliases})
        usage = re.compile(r'(?<![\w.])(?:Shared\.)?(%s)((?:\s*\.\s*`?\w+`?)+)' % '|'.join(map(re.escape, aliases)))
        for match in usage.finditer(content):
            path = aliases[match.group(1)] + re.sub(r'[\s`]', '', match.group(2))
            components = path.split('.')[1:]
            # What follows the property, as in `L10n.okLabel.capitalized`, is not part of its path.
            used.update('.'.join(components[:end]) for end in range(1, len(components) + 1))
    return used


def is_used(string: L10nString, used: Set[str]) -> bool:
    """
    Whether the code names the string's property, or takes one of the enums it is in as a whole.
    """
    components = string.swift_property.split('.')
    enums = ('.'.join(components[:end]) for end in range(1, len(components)))
    return string.swift_property in used or any(f'{enum}.self' in used for enum in enums)


def find_unused_strings(repo_root: Path, strings_swift_path: Path) -> List[L10nString]:
    """
    Find L10n strings that are not used anywhere in the codebase.

    Returns a list of unused L10nString objects.
    """
    l10n_strings = parse_strings_swift(strings_swift_path)
    print(f"Found {len(l10n_strings)} L10n strings")

    swift_files = read_swift_files(repo_root)
    print(f"Read {len(swift_files)} Swift files")

    used = find_used_properties(swift_files)
    content = '\n'.join(swift_files)
    return [
        string for string in l10n_strings
        # App Intents name the key itself.
        if not is_used(string, used) and f'"{string.localizable_key}"' not in content
    ]


def main():
    """Main entry point for the script."""
    # Determine repository root
    repo_root = Path(__file__).parent.parent
    
    # Path to Strings.swift
    strings_swift_path = repo_root / "Sources/Shared/Resources/Swiftgen/Strings.swift"
    
    if not strings_swift_path.exists():
        print(f"Error: Strings.swift not found at {strings_swift_path}", file=sys.stderr)
        sys.exit(1)
    
    # Find unused strings
    unused_strings = find_unused_strings(repo_root, strings_swift_path)
    
    # Report results
    print(f"\n{'='*80}")
    print(f"UNUSED STRINGS REPORT")
    print(f"{'='*80}\n")
    
    if not unused_strings:
        print("✅ No unused strings found!")
        sys.exit(0)
    
    print(f"Found {len(unused_strings)} unused strings:\n")
    
    # Group by prefix for better readability
    grouped: Dict[str, List[L10nString]] = {}
    for unused in unused_strings:
        parts = unused.swift_property.split('.')
        prefix = parts[0] if len(parts) > 1 else "root"
        if prefix not in grouped:
            grouped[prefix] = []
        grouped[prefix].append(unused)
    
    for prefix in sorted(grouped.keys()):
        print(f"\n{prefix.upper()}:")
        for unused in sorted(grouped[prefix], key=lambda x: x.swift_property):
            print(f"  - L10n.{unused.swift_property}")
            print(f"    Key: {unused.localizable_key}")
            print(f"    Line: {unused.line_number}")
    
    print(f"\n{'='*80}")
    print(f"Total unused: {len(unused_strings)}")
    print(f"{'='*80}\n")
    
    # Copy-paste list for the "Lokalise: Delete Keys" workflow. The CI job reads
    # the last non-empty line of this output to build the PR-comment keys block.
    keys_csv = ",".join(sorted({s.localizable_key for s in unused_strings}))
    print(f"{'='*80}")
    print('Copy-paste these keys into the "Lokalise: Delete Keys" workflow (keys input):')
    print(f"{'='*80}")
    print(keys_csv)

    # Exit with error code to indicate unused strings were found
    sys.exit(1)


if __name__ == "__main__":
    main()
