#!/usr/bin/env python3
"""Prints every build() in lib/ that is longer than 60 lines (nothing = OK)."""
import pathlib, re
LIMIT = 60
for path in sorted(pathlib.Path('lib').rglob('*.dart')):
    lines = path.read_text().split('\n')
    for i, line in enumerate(lines):
        if re.match(r'\s*Widget build\(BuildContext context\)', line):
            depth, started = 0, False
            for j in range(i, len(lines)):
                depth += lines[j].count('{') - lines[j].count('}')
                if '{' in lines[j]:
                    started = True
                if started and depth == 0:
                    n = j - i + 1
                    if n > LIMIT:
                        print(f'{path}:{i + 1}: build() is {n} lines')
                    break
