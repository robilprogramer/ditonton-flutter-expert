"""Merge the lcov reports of every module and print line coverage.

Usage: python3 tool/coverage_summary.py [--min PERCENT]

Each module writes <module>/coverage/lcov.info with paths relative to the
module. The app report (coverage/lcov.info) also contains module files that
the app tests touched. Reports are merged per source line, so a line counts as
covered when any test suite executed it.
"""
import argparse
import sys
from collections import defaultdict
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
MODULES = ['packages/core', 'packages/movie', 'packages/tv_series', '.']


def read_report(module):
    report = ROOT / module / 'coverage' / 'lcov.info'
    if not report.exists():
        sys.exit(f'Missing {report}; run the tests with --coverage first.')
    hits = defaultdict(dict)
    source = None
    for line in report.read_text(encoding='utf-8').splitlines():
        if line.startswith('SF:'):
            path = line[3:].replace('\\', '/')
            source = path if module == '.' else f'{module}/{path}'
        elif line.startswith('DA:') and source:
            number, count = line[3:].split(',')[:2]
            previous = hits[source].get(number, 0)
            hits[source][number] = max(previous, int(count))
    return hits


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument('--min', type=float, default=0)
    args = parser.parse_args()

    merged = defaultdict(dict)
    for module in MODULES:
        for source, lines in read_report(module).items():
            for number, count in lines.items():
                merged[source][number] = max(merged[source].get(number, 0), count)

    print(f'{"Module":<22}{"Lines":>12}{"Coverage":>11}')
    total_found = total_hit = 0
    for module in MODULES:
        prefix = 'lib/' if module == '.' else f'{module}/lib/'
        files = {s: l for s, l in merged.items() if s.startswith(prefix)}
        found = sum(len(lines) for lines in files.values())
        hit = sum(1 for lines in files.values() for c in lines.values() if c)
        total_found += found
        total_hit += hit
        name = 'app' if module == '.' else module.split('/')[-1]
        print(f'{name:<22}{f"{hit}/{found}":>12}{hit / found * 100:>10.2f}%')

    total = total_hit / total_found * 100
    print(f'{"TOTAL":<22}{f"{total_hit}/{total_found}":>12}{total:>10.2f}%')
    if total < args.min:
        sys.exit(f'Coverage {total:.2f}% is below the required {args.min}%')


if __name__ == '__main__':
    main()
