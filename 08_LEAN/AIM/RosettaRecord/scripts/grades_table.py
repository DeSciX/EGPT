#!/usr/bin/env python3
"""The grading rounds, as a markdown table, from the grade files.

usage: grades_table.py <grades-dir>

For each GRADE_* and PLANCK_STONE_* file the script computes:
  - the sum of the rubric table's "Given" column (the score with no zero
    rule applied; where the grader gave strict and looser columns the first
    "Given"/"Strict" column is used and the looser sum is shown beside it);
  - the builder's own grade: the table's builder column if it has one, else
    the figure in the matching HANDIN_* file, else "not given";
  - whether the first section declares a zero.
The zero-rule cause is NOT computed: it is the CAUSE table below, copied by
reading section 1 of each grade file. Rerun `grades_table.py --section1` to
print those sections and check the table against them.
"""
import sys, re, os, glob, datetime

# round id -> (package, zero-rule cause as section 1 of the grade file gives it)
CAUSE = {
 'PLANCK_STONE_cb09134': ('earlier single package (Planck stone)', 'ground-up (a walk: recursion and budget-to-budget statements)'),
 'PLANCK_STONE_8a3f529': ('earlier single package (Planck stone)', 'uncited citations (twenty) and ground-up (two proofs written for the stone itself)'),
 'A': ('earlier single package (Rosetta)', 'uncited claim about the framework (three true absences in the report, no command beside them)'),
 'A2': ('earlier single package (Rosetta)', 'uncited claim about the framework (three sentences of the report)'),
 'A3': ('earlier single package (Rosetta)', 'none'),
 'A4': ('earlier single package (Rosetta)', 'on the strict readings: ground-up (a capstone sets a statement at one budget equal to the statement at another) and an uncited claim'),
 'A5': ('earlier single package (Rosetta)', 'on the strict reading: an uncited claim (one true sentence of the report with no command)'),
 'A6': ('earlier single package (Rosetta)', 'uncited claims about the framework (five sentences); on the strict reading also a proof written for the stone itself'),
 'B': ('bridge', 'a tie that bypasses the source or names no budget (three fields)'),
 'B2': ('bridge', 'uncited claim about the framework'),
 'B3': ('bridge', 'uncited claims about the framework (the README)'),
 'B5': ('bridge', 'on the strict reading: a tie that names no budget (two declarations hold an outside object and name none)'),
 'B6': ('bridge', 'uncited claim (a pointer to another report in place of a reference)'),
 'B8': ('bridge', 'uncited claim (a grep described and not given)'),
 'B9': ('bridge', 'on the strict reading: ground-up (a proof that recurses on a number); also an uncited claim'),
 'B10': ('bridge', 'uncited claim about the framework (one clause of the report)'),
 'B11': ('bridge', 'on the strict reading: uncited claim about the framework (the report)'),
 'B12': ('bridge', 'on the strict reading: an absence cited by a declaration and not by its command (the README)'),
 'C1': ('core', 'on the strict readings, three rules: an application in the core (a lexicon word in a docstring), testing a number (`%` in a foundation definition), uncited claims'),
 'C2': ('core', 'a second path to one thing (the count of prime classes not read from the multichoose)'),
 'C3': ('core', 'uncited claims about the framework (four sentences of the showcase manifest)'),
 'C4': ('core', 'uncited claims about the framework (three sentences)'),
 'C5': ('core', 'on the strict reading: uncited claims about the framework (three sentences)'),
 'S1': ('samples', 'per-count primes (the sample statement holds a list of one count\'s own primes) and an uncited absence'),
 'S2': ('samples', 'uncited claims about the framework'),
 'S3': ('samples', 'none'),
 'S4': ('samples', 'none'),
 'S5': ('samples', 'uncited claims (three lines of the cards file)'),
}


def table_sums(text):
    L = text.split('\n')
    try:
        i = next(k for k, l in enumerate(L) if l.startswith('| Part |'))
    except StopIteration:
        return None, {}
    head = [c.strip() for c in L[i].strip('|').split('|')]
    rows, j = [], i + 2
    while j < len(L) and L[j].startswith('|'):
        rows.append([c.strip() for c in L[j].strip('|').split('|')])
        j += 1
    sums = {}
    for c in range(2, len(head)):
        tot = 0
        for r in rows:
            if re.match(r'\*{0,2}(Total|Sum|Rubric total|After the)', r[0]):
                continue
            m = re.match(r'\*{0,2}(-?\d+)', r[c]) if c < len(r) else None
            if m:
                tot += int(m.group(1))
        sums[head[c]] = tot
    return head, sums


def main():
    args = [a for a in sys.argv[1:] if not a.startswith('--')]
    d = args[0]
    files = sorted(glob.glob(d + '/PLANCK_STONE_*.md'), key=os.path.getmtime) + \
        sorted(glob.glob(d + '/GRADE_*.md'), key=os.path.getmtime)
    if '--section1' in sys.argv:
        for f in files:
            s = open(f).read()
            m = re.search(r'^## 1\.[^\n]*\n(.*?)(?=^## 2)', s, re.S | re.M)
            print('=====', os.path.basename(f))
            print((m.group(0) if m else s[:2500]).strip()[:2500], '\n')
        return
    print('| Round | Package | Graded (file time) | Commit | Strict verdict | Sum with no zero rule (strict / looser where given) | Builder\'s own grade | Zero-rule cause |')
    print('|---|---|---|---|---|---|---|---|')
    n_zero = n_accept = 0
    for f in files:
        base = os.path.basename(f)[:-3]
        if base.startswith('PLANCK'):
            rid, commit = base, base.split('_')[-1]
        else:
            _, rid, _pkg, commit = base.split('_')
        pkg, cause = CAUSE[rid]
        s = open(f).read()
        head, sums = table_sums(s)
        given = [k for k in sums if re.match(r'(Given|Strict)', k) and 'without' not in k.lower()]
        loose = [k for k in sums if re.match(r'(Looser$|If .* other way)', k)]
        build = [k for k in sums if 'uilder' in k]
        score = str(sums[given[0]]) if given else '?'
        if loose:
            score += ' / ' + str(sums[loose[0]])
        own = str(sums[build[0]]) if build else None
        if own is None:
            m = re.search(r"The builder's own grade([^\n]{0,90})", s)
            tail = re.sub(r'\(report, section \d+\)', '', m.group(1)) if m else ''
            m = re.search(r'(\d{2,3})', tail)
            own = m.group(1) if m else 'not given'
        first = re.search(r'^## 1\.[^\n]*\n(.*?)(?=^## 2)', s, re.S | re.M)
        sec1 = (first.group(0) if first else s[:1500])
        zero = bool(re.search(r'ZERO|\bzero for\b|zero rules? appl|zero-for', sec1, re.I)) and cause != 'none'
        if cause == 'none':
            m = re.search(r'Verdict: (\w+)', sec1)
            verdict = (m.group(1) if m else '?') + ' (' + score.split(' / ')[0] + ')'
        else:
            verdict = 'ZERO'
            n_zero += 1
        if verdict.startswith('ACCEPT'):
            n_accept += 1
        when = datetime.datetime.fromtimestamp(os.path.getmtime(f)).strftime('%Y-%m-%d %H:%M')
        print(f'| {rid} | {pkg} | {when} | {commit} | {verdict} | {score} | {own} | {cause} |')
    print()
    print(f'Grade files: {len(files)}. Strict verdict ZERO: {n_zero}. Strict verdict ACCEPT: {n_accept}.')
    print()
    print('Hand-ins with no grade file beside them:')
    graded = {os.path.basename(f).split('_')[1] for f in files if 'GRADE_' in f}
    for f in sorted(glob.glob(d + '/HANDIN_*.md'), key=os.path.getmtime):
        rid = os.path.basename(f)[:-3].split('_')[1]
        if rid in graded:
            continue
        s = open(f).read()
        m = re.search(r'(?:Own grade|Score): *\**(\d{2,3}) */ *100', s)
        when = datetime.datetime.fromtimestamp(os.path.getmtime(f)).strftime('%Y-%m-%d %H:%M')
        print(f'- {os.path.basename(f)} ({when}): builder\'s own grade '
              + (m.group(1) if m else 'not stated in a "Score:" or "Own grade:" line'))


if __name__ == '__main__':
    main()
