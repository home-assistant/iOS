#!/usr/bin/env python3
"""
Report the changes a pull request makes to what the app stores on the device.

Reads the pull request's own diff and keeps the lines, added or removed, that touch
the GRDB schema, the records saved in it, or UserDefaults. A mistake there only shows
up on devices that update from an older version, so the reviewer is told to look. The
result is advisory: the script exits 0 whatever it finds, and only fails when it
cannot do its job.

Declarations are told apart by their indentation, which SwiftFormat keeps consistent.
"""

import argparse
import hashlib
import os
import re
import subprocess
import sys
from collections import Counter
from pathlib import Path
from typing import Dict, Iterator, List, NamedTuple, Sequence, Tuple

sys.path.insert(0, str(Path(__file__).resolve().parent))

from diff_coverage import is_ignored  # noqa: E402

# Generated code and the testing helpers store nothing on a user's device.
IGNORED_PATHS = (
    'Sources/Shared/Resources',
    'Sources/App/Resources',
    'Sources/SharedTesting',
)

HUNK_HEADER = re.compile(r'^@@ -(\d+)(?:,(\d+))? \+(\d+)(?:,(\d+))? @@')
COMMENT = re.compile(r'^\s*(//|/\*|\*)')

# Everything inside these declarations defines the schema.
SCHEMA_DECLARATION = re.compile(
    r'\bDatabaseTableProtocol\b|\benum (GRDBDatabaseTable|DatabaseTables)\b|\bextension DatabaseQueue\b'
)
SCHEMA_CHANGE = re.compile(
    r'\.(create|alter|drop|rename)\((table|index|indexOn):|\bDatabaseMigrator\b|\b(let|var) databaseTableName\b'
)

RECORD_DECLARATION = re.compile(r'\b(struct|class|enum|extension)\b.*\b(Fetchable|Persistable)Record\b')
STORED_PROPERTY = re.compile(
    r'^\s*(@\w+(\([^()]*\))?\s+)*((public|internal|private|fileprivate)(\(set\))?\s+)*(var|let) '
)
COMPUTED_PROPERTY = re.compile(r'^[^=]*\{')
CODING_KEYS = re.compile(r'\benum CodingKeys\b')

# `prefs` is the app group's UserDefaults, and most stores name theirs `defaults`.
DEFAULTS_ACCESS = re.compile(
    r'\bUserDefaults(\.standard\b|\((?!suiteName: "preview"))'
    r'|@(AppStorage|SceneStorage)\b'
    r'|\bUserDefaultsValueSync(<\w+>)?\(|\bsettingsKey: "'
    r'|(\b|(?<=[a-z]))([dD]efaults|[pP]refs)[?!]?\.'
    r'(set|setValue|register|remove\w+|object|string|bool|integer|double|float|data|array|stringArray|dictionary|url'
    r'|value)\('
)
DEFAULTS_KEYS = re.compile(r'\benum \w*UserDefaults?Keys?\b')
NESTED_KEYS = re.compile(r'\benum Keys?\b')
KEY_DECLARATION = re.compile(r'^\s*(case|(\w+ )*static (let|var|func)) ')
KEY_NAME = r'(?!\w*([kK]eychain|[uU]serInfo))(\w*Key|key)(s|Prefix)?\b'
KEY_CONSTANT = re.compile(r'\b(let|var) ' + KEY_NAME + r'[^="]*[={]\s*(return )?"')
KEY_HELPER = re.compile(r'\b(func|var) ' + KEY_NAME + r'.*\{$')

COMMENT_HEADER = '### ⚠️ This pull request changes how the app stores data'

# Keeps the comment below GitHub's limit of 65,536 characters.
MAX_FILES = 15
MAX_LINES_PER_FILE = 10
MAX_LINE_LENGTH = 160


class Change(NamedTuple):
    path: str
    line: int
    added: bool
    text: str


class Section(NamedTuple):
    title: str
    checks: Sequence[str]


GRDB = Section('GRDB database', (
    'A column that is no longer declared is dropped with its data on the first launch after updating. A rename is a '
    'drop too, unless the old values are copied first.',
    'A new table has to be listed in `DatabaseQueue.tables()`, and a removed one in `deleteOldTables`.',
    'On existing installs `migrateColumns` adds a new column without the type, `NOT NULL` or default that '
    '`create(table:)` declares, so its rows hold `NULL` until they are saved again.',
    'A changed type or constraint only applies to new installs.',
))
USER_DEFAULTS = Section('UserDefaults', (
    'A renamed key, another suite or another value type loses the stored value, unless the old one is migrated.',
    'A new key has no value on existing installs, so the fallback has to be right for them too.',
    'Widgets, the watch app and other extensions may read the same key.',
))


def git(repo_root: Path, *arguments: str) -> str:
    result = subprocess.run(
        ['git', '-c', 'core.quotePath=false', *arguments],
        capture_output=True,
        encoding='utf-8',
        errors='replace',
        cwd=repo_root,
    )

    if result.returncode != 0:
        print(f"git {' '.join(arguments)} failed:\n{result.stderr}", file=sys.stderr)
        sys.exit(1)

    return result.stdout


def split_lines(text: str) -> List[str]:
    """Split on newlines only, as git counts them; `splitlines` also splits on rarer separators."""
    return text.split('\n')


def parse_diff(diff: str) -> Iterator[Change]:
    """
    Yield every line the diff adds or removes, with its number in the new or the old file.

    A removed line carries the old path, which differs from the new one after a rename.
    Hunks are read by the line counts in their header, so source that looks like a diff
    header is not mistaken for one.
    """
    old_path = new_path = ''
    old_line = new_line = old_left = new_left = 0

    for line in split_lines(diff):
        if old_left and line.startswith('-'):
            yield Change(old_path, old_line, False, line[1:])
            old_line, old_left = old_line + 1, old_left - 1
        elif new_left and line.startswith('+'):
            yield Change(new_path, new_line, True, line[1:])
            new_line, new_left = new_line + 1, new_left - 1
        elif line.startswith('--- '):
            old_path = line[4:].rstrip('\t').removeprefix('a/')
        elif line.startswith('+++ '):
            new_path = line[4:].rstrip('\t').removeprefix('b/')
        elif hunk := HUNK_HEADER.match(line):
            old_line, new_line = int(hunk[1]), int(hunk[3])
            old_left, new_left = int(hunk[2] or 1), int(hunk[4] or 1)


def indentation(line: str) -> int:
    return len(line) - len(line.lstrip())


def enclosing_lines(lines: Sequence[str], number: int) -> List[str]:
    """The lines that open the scopes around a line, innermost first."""
    enclosing = []
    level = indentation(lines[number - 1])

    for line in reversed(lines[:number - 1]):
        if level == 0:
            break
        if line.strip() and indentation(line) < level and not COMMENT.match(line):
            enclosing.append(line)
            level = indentation(line)

    return enclosing


def changes_database(text: str, enclosing: Sequence[str]) -> bool:
    if SCHEMA_CHANGE.search(text) or any(SCHEMA_DECLARATION.search(line) for line in [text, *enclosing]):
        return True

    # A record's stored properties are its columns, or the JSON saved in one.
    if enclosing and RECORD_DECLARATION.search(enclosing[0]):
        return bool(STORED_PROPERTY.match(text)) and not COMPUTED_PROPERTY.match(text)

    return len(enclosing) > 1 and bool(CODING_KEYS.search(enclosing[0]) and RECORD_DECLARATION.search(enclosing[1]))


def statement(text: str, enclosing: Sequence[str]) -> str:
    """The line after the start of the call it continues, when that is wrapped over several lines."""
    joined = text.strip()

    for line in enclosing:
        if not joined.startswith('.') and not line.endswith('('):
            break
        joined = line.strip() + joined

    return joined


def changes_user_defaults(text: str, enclosing: Sequence[str], file_uses_defaults: bool) -> bool:
    if DEFAULTS_ACCESS.search(statement(text, enclosing)):
        return True

    if enclosing and KEY_DECLARATION.match(text) and (
        DEFAULTS_KEYS.search(enclosing[0]) or (file_uses_defaults and NESTED_KEYS.search(enclosing[0]))
    ):
        return True

    if not file_uses_defaults:
        return False

    # A helper that builds a key is named after it, or is in the enum of the keys.
    in_key_helper = any(
        KEY_HELPER.search(line) or DEFAULTS_KEYS.search(line) or NESTED_KEYS.search(line) for line in enclosing[:3]
    )
    return bool(KEY_CONSTANT.search(text)) or ('"' in text and in_key_helper)


def uses_defaults(lines: Sequence[str]) -> bool:
    return any('UserDefaults' in line or DEFAULTS_ACCESS.search(line) for line in lines)


def drop_moved(changes: Sequence[Tuple[str, Change]]) -> List[Change]:
    """
    Leave out lines that were removed in one place and added in another with the same text.

    Each change comes with the scope that has to be the same too. Only the indentation may
    differ: a space inside a line can be part of a key.
    """
    keys = [(scope, change.text.strip()) for scope, change in changes]
    added = Counter(key for key, (_, change) in zip(keys, changes) if change.added)
    removed = Counter(key for key, (_, change) in zip(keys, changes) if not change.added)
    moved = {True: added & removed, False: added & removed}
    kept = []

    for key, (_, change) in zip(keys, changes):
        if moved[change.added][key] > 0:
            moved[change.added][key] -= 1
        else:
            kept.append(change)

    return kept


def collect(base: str, head: str, repo_root: Path) -> Dict[Section, List[Change]]:
    """Find the changes to stored data between the commit `head` branched from and `head`."""
    merge_base = git(repo_root, 'merge-base', base, head).strip()
    diff = git(
        repo_root, 'diff', '--unified=0', '--find-renames', '--no-color', '--no-ext-diff', merge_base, head,
        '--', 'Sources/*.swift',
    )
    files: Dict[Tuple[str, str], Tuple[List[str], bool]] = {}
    database: List[Tuple[str, Change]] = []
    user_defaults: List[Tuple[str, Change]] = []

    for change in parse_diff(diff):
        path, text = change.path, change.text
        if is_ignored(path, IGNORED_PATHS) or path.endswith('+Preview.swift'):
            continue
        # Blank lines, lone braces and comments store nothing.
        if not re.search(r'\w', text) or COMMENT.match(text):
            continue

        revision = head if change.added else merge_base
        if (revision, path) not in files:
            source = split_lines(git(repo_root, 'show', f"{revision}:{path}"))
            files[revision, path] = source, uses_defaults(source)
        lines, file_uses_defaults = files[revision, path]
        enclosing = enclosing_lines(lines, change.line)

        if changes_database(text, enclosing):
            # Two tables can have a column of the same name, so a line only counts as moved within one.
            database.append((enclosing[0].strip() if enclosing else '', change))
        elif changes_user_defaults(text, enclosing, file_uses_defaults):
            user_defaults.append(('', change))

    return {GRDB: drop_moved(database), USER_DEFAULTS: drop_moved(user_defaults)}


def code_fence(text: str, minimum: int) -> str:
    """Backticks enough to quote text that has some itself, so a pull request cannot write outside of it."""
    return '`' * max(minimum, 1 + max(map(len, re.findall('`+', text)), default=0))


def render_file(path: str, changes: Sequence[Change], files_url: str) -> List[str]:
    """Write one file's changes as a diff, under a link to them in the pull request."""
    quote = code_fence(path, 1)
    title = f"{quote}{path}{quote}"

    if files_url:
        first = changes[0]
        anchor = hashlib.sha256(path.encode()).hexdigest()
        title = f"[{title}]({files_url}#diff-{anchor}{'R' if first.added else 'L'}{first.line})"

    shown = [
        f"{'+' if change.added else '-'} {change.text.strip()[:MAX_LINE_LENGTH]}"
        for change in changes[:MAX_LINES_PER_FILE]
    ]
    hidden = len(changes) - len(shown)
    fence = code_fence('\n'.join(shown), 3)

    return [
        title,
        f"{fence}diff",
        *shown,
        fence,
        *([f"…and {hidden} more changed {'line' if hidden == 1 else 'lines'}.", ''] if hidden else []),
    ]


def render(sections: Dict[Section, List[Change]], files_url: str) -> str:
    """Write the pull request comment."""
    output = [
        COMMENT_HEADER,
        '',
        'Please check what happens to people who update from the current version, not only to new installs.',
        '',
    ]

    for section, changes in sections.items():
        if not changes:
            continue

        by_file: Dict[str, List[Change]] = {}
        for change in changes:
            by_file.setdefault(change.path, []).append(change)

        noun = 'file' if len(by_file) == 1 else 'files'
        output += [f"#### {section.title}", '', *(f"- {check}" for check in section.checks), '']
        output += ['<details>', f"<summary>Changes in {len(by_file)} {noun}</summary>", '']
        for path, file_changes in list(by_file.items())[:MAX_FILES]:
            output += render_file(path, file_changes, files_url)
        if len(by_file) > MAX_FILES:
            output.append(f"…and {len(by_file) - MAX_FILES} more files.")
        output += ['', '</details>', '']

    return '\n'.join(output)


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument('--base', required=True, help='The ref the pull request is diffed against')
    parser.add_argument('--head', default='HEAD', help='The last commit of the pull request (default: HEAD)')
    parser.add_argument('--files-url', default='', help="URL of the pull request's changed files, to link to them")
    parser.add_argument('--comment', type=Path, help='Write the pull request comment here when there are changes')
    parser.add_argument('--summary', type=Path, help='Append the report to this job summary')
    parser.add_argument('--github-output', type=Path, help='Append count=<changed lines> to this file')
    arguments = parser.parse_args()

    sections = collect(arguments.base, arguments.head, Path(__file__).resolve().parent.parent)
    count = sum(len(changes) for changes in sections.values())
    report = render(sections, arguments.files_url) if count else 'No changes to GRDB or UserDefaults found.\n'

    print(report)

    if arguments.comment and count:
        arguments.comment.write_text(report, encoding='utf-8')

    if arguments.summary:
        with arguments.summary.open('a', encoding='utf-8') as summary:
            summary.write(report)

    if arguments.github_output:
        with arguments.github_output.open('a', encoding='utf-8') as output:
            output.write(f"count={count}{os.linesep}")

    return 0


if __name__ == '__main__':
    sys.exit(main())
