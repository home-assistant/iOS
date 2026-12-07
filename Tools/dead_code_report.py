#!/usr/bin/env python3
"""
Report the dead code a pull request adds.

Reads the JSON results of `periphery scan` and keeps only the findings that sit on
lines the pull request adds or changes, so a pull request is told about the unused
code it brings and not about what was already there. The result is advisory: the
script exits 0 whatever it finds, and only fails when it cannot do its job.
"""

import argparse
import json
import os
import sys
from pathlib import Path
from typing import Dict, List, NamedTuple, Sequence, Set

sys.path.insert(0, str(Path(__file__).resolve().parent))

from diff_coverage import is_ignored, parse_diff, read_diff  # noqa: E402

# Generated code, the testing helpers and the tests themselves are not reported.
DEFAULT_IGNORED_PATHS = (
    'Sources/Shared/Resources',
    'Sources/App/Resources',
    'Sources/SharedTesting',
    'Tests',
)

# Periphery's hints that mean "this can go", with how the comment words them.
REPORTED_HINTS = {
    'unused': 'Unused',
    'assignOnlyProperty': 'Assigned but never read',
    'redundantProtocol': 'Protocol never used as a type',
}

COMMENT_HEADER = '### Possibly unused code'


class Finding(NamedTuple):
    path: str
    line: int
    kind: str
    name: str
    hint: str


def kind_label(kind: str) -> str:
    """Turn Periphery's `function.method.instance` into `method`."""
    labels = {
        'class': 'class',
        'struct': 'struct',
        'enum': 'enum',
        'enumelement': 'enum case',
        'protocol': 'protocol',
        'typealias': 'typealias',
        'extension': 'extension',
        'var.parameter': 'parameter',
        'function.constructor': 'initializer',
        'function.subscript': 'subscript',
        'function.free': 'function',
        'var.global': 'global',
    }

    if kind in labels:
        return labels[kind]
    if kind.startswith('function.method'):
        return 'method'
    if kind.startswith('var.'):
        return 'property'
    if kind.startswith('extension.'):
        return 'extension'

    return kind


def parse_results(results: Path, repo_root: Path, scan_dir: Path) -> List[Finding]:
    """Read Periphery's JSON results as findings with repository-relative paths."""
    findings = []

    for result in json.loads(results.read_text(encoding='utf-8')):
        hints = [hint for hint in result.get('hints', []) if hint in REPORTED_HINTS]

        if not hints:
            continue

        file, line, *_ = result['location'].rsplit(':', 2)
        absolute = (scan_dir / file).resolve()

        try:
            path = absolute.relative_to(repo_root).as_posix()
        except ValueError:
            continue

        findings.append(Finding(path, int(line), result.get('kind', ''), result.get('name', ''), hints[0]))

    return findings


def select(
    findings: Sequence[Finding],
    changed: Dict[str, Set[int]],
    ignored: Sequence[str],
) -> List[Finding]:
    """Keep the findings on lines the pull request adds or changes, one per declaration."""
    selected = {
        (finding.path, finding.line, finding.name): finding
        for finding in findings
        if finding.line in changed.get(finding.path, set()) and not is_ignored(finding.path, ignored)
    }

    return sorted(selected.values(), key=lambda finding: (finding.path, finding.line))


def render(findings: Sequence[Finding], blob_url: str) -> str:
    """Write the pull request comment."""
    rows = []

    for finding in findings:
        location = f"{finding.path}:{finding.line}"

        if blob_url:
            location = f"[`{location}`]({blob_url}/{finding.path}#L{finding.line})"
        else:
            location = f"`{location}`"

        rows.append(
            f"| {location} | {kind_label(finding.kind)} `{finding.name}` | {REPORTED_HINTS[finding.hint]} |"
        )

    count = len(findings)
    noun = 'declaration' if count == 1 else 'declarations'

    return '\n'.join([
        COMMENT_HEADER,
        '',
        f"[Periphery](https://github.com/peripheryapp/periphery) found **{count}** {noun} this pull "
        'request adds or changes that nothing in the iOS, watchOS or Mac Catalyst builds seems to use.',
        '',
        '| Location | Declaration | Finding |',
        '| --- | --- | --- |',
        *rows,
        '',
        'Code that only tests use counts as unused here. If something is used in a way Periphery cannot '
        'see (reflection, a selector string, a type only another app target builds), mark it with '
        '`// periphery:ignore` and say why.',
        '',
    ])


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument('results', type=Path, help="periphery scan --format json output")
    parser.add_argument('--base', required=True, help='The ref the pull request is diffed against')
    parser.add_argument(
        '--scan-dir',
        type=Path,
        default=Path.cwd(),
        help='The directory periphery ran in, which its relative paths start from (default: current directory)',
    )
    parser.add_argument('--blob-url', default='', help='URL prefix for linking to a file, ending in the commit')
    parser.add_argument('--comment', type=Path, help='Write the pull request comment here when there are findings')
    parser.add_argument('--summary', type=Path, help='Append the report to this job summary')
    parser.add_argument('--github-output', type=Path, help='Append count=<findings> to this file')
    arguments = parser.parse_args()

    repo_root = Path(__file__).resolve().parent.parent
    changed = parse_diff(read_diff(arguments.base, repo_root))
    findings = select(
        parse_results(arguments.results, repo_root, arguments.scan_dir.resolve()),
        changed,
        DEFAULT_IGNORED_PATHS,
    )

    if findings:
        report = render(findings, arguments.blob_url.rstrip('/'))
    else:
        report = f"{COMMENT_HEADER}\n\nNo unused code found on the lines this pull request changes.\n"

    print(report)

    if arguments.comment and findings:
        arguments.comment.write_text(report, encoding='utf-8')

    if arguments.summary:
        with arguments.summary.open('a', encoding='utf-8') as summary:
            summary.write(report)

    if arguments.github_output:
        with arguments.github_output.open('a', encoding='utf-8') as output:
            output.write(f"count={len(findings)}{os.linesep}")

    return 0


if __name__ == '__main__':
    sys.exit(main())
