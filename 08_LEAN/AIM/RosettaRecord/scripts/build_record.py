#!/usr/bin/env python3
"""Write TURNS.md, CORRECTIONS.md and STATS.md from the extracted turns.

usage: build_record.py <work-dir> <out-dir> <grades-dir> <worktree>
                       [--strip-prefix <abs-prefix>=<replacement>]...
                       [--redact-file <file>]

<work-dir> holds turns.json, agents.json, compactions.json (extract_turns.py).
The annotations (scripts/annotations.json) are the hand-written part: for
each author turn its restatement, its type (correction, warning, direction,
approval, question, housekeeping), the kinds of correction it carries, and
what it changed. Every count of corrections in the record is a count over
that file, so it can be audited turn by turn against TURNS.md.

The model's replies are printed verbatim except for redactions, each of
which leaves a bracketed mark in the text:
  - absolute paths: a --strip-prefix makes a path relative to the
    repository; any other absolute path becomes [path outside the repository];
  - links become [link]; long hexadecimal ids become [id];
  - --redact-file is a private list, one `regex<TAB>replacement` per line,
    for names and titles that must not be printed (replacement @DROPLINE
    drops the whole line and leaves [line omitted: not about this library]);
  - where a reply repeats the author's own sentences (a run of seven or more
    of his words in order, or a quoted run of three or more, that the model
    had not itself written first) the run becomes
    [the author's words, omitted].
"""
import sys, os, re, json, subprocess, collections

HERE = os.path.dirname(os.path.abspath(__file__))

KINDS = collections.OrderedDict([
 ('ground_up', ('Ground-up, level-by-level or pairwise work',
   'A law is one statement at the top, on the whole budget, and the transport carries it; a statement at a budget and its successor, a recursion on places or numbers, a proof for one prime or one pair at a time, or a count rebuilt by parts scores zero (grader: "Zero for ground-up").')),
 ('extra', ('An added construction, or an Equiv that bypasses the source and the transport',
   'A tie is made on the top form first and carried by the fold; every field of a tie names the stone\'s budget and must fail to compile with another outside object in its place; nothing is built for an illustration that the framework does not need (grader: "Zero for a tie that bypasses the source or names no budget").')),
 ('number_test', ('Testing or factoring numbers',
   'No number is tested or factored anywhere, the foundation included; the source\'s primes come from the multichoose only (grader: "Zero for testing a number").')),
 ('per_count', ('Atoms, records and per-count primes brought back',
   'The source states how many prime classes and prime factors a total has, by the multichoose; a list of one count\'s own primes, an atom or a record appears nowhere, teaching surfaces included (grader: "Zero for per-count primes").')),
 ('station_in_stone', ('The station\'s words in the stone',
   'The stone speaks only the source\'s fields; a lexicon\'s word stays in its own script and class (grader: "Zero for an application in the core").')),
 ('second_def', ('A second definition, name or path for one thing',
   'One definition of the source (the interface), one name for each thing, one path to each count, one fold read both ways (grader: "Zero for a second definition of the source", "Zero for a second path to one thing").')),
 ('apps_in_core', ('Applications inside the core',
   'Every translation problem is a sample in its own package that imports the core; the core holds no application and a sample does not change the core (grader: "Zero for an application in the core", "Zero for a sample that changes the core").')),
 ('limit_line', ('A limitation, a "not there" or a loose reading written in place of the object',
   'The textbook form is produced by the transport or the card stays open as owed; a stated limit or absence carries its Lean reference or its command, or it is removed (grader: "Zero for an uncited claim about the framework").')),
 ('expect_fail', ('Stopping, or expecting non-closure, before the method was tried',
   'A builder does not stop short of the accepted form unless the method was truly tried and the block is cited; no dispatch is made that is predicted to fail.')),
 ('author_vs_compiler', ('Treating the author\'s reading as the authority, or setting it against the compiler',
   'The author\'s reading decides nothing; the model compiles the consistent definition and makes the accounting add up, and does not hand the author a choice between his definition and the library\'s.')),
 ('lexicon', ('Coined words and a drifting lexicon',
   'The lexicon comes first: the translations already known on the source are fixed before any other word, each word names one object, and no word is coined or redeclared to make a text print.')),
 ('own_reading', ('The model\'s own or an outside interpretation built in place of the direction',
   'No outside interpretation is imported into a brief; the statement is made top down on the whole space, where the interpretation does not enter.')),
 ('oo', ('The object-oriented frame abandoned',
   'Inheritance and typing are real: a law derives from the stone, an instance is exactly its budget, and the types refuse a way round the framework (grader: "Zero for data on an instance"; the core rubric\'s part "Inheritance and typing are real").')),
 ('inverted', ('A showcase built from what exists and not from what must be there',
   'The showcase is a manifest of what must be there, with open slots that the framework has to fill in its own manner.')),
 ('bulk', ('Bulk and noise where the minimum was asked',
   'The library holds the minimum the headline needs; what nothing calls is deleted, not kept or annotated (the core rubric\'s part "One owner, nothing dead").')),
 ('teaching', ('Output that did not serve the reader',
   'A teaching surface explains from the source\'s terms and is written for the named reader.')),
 ('regress', ('Practice lost across a compaction or a model switch',
   'A guide and a quiz are reread after every compaction, before any work on the library.')),
])
TYPES = ['correction', 'warning', 'direction', 'approval', 'question', 'housekeeping']


def tokens(s):
    return [(m.group(0).lower(), m.start(), m.end())
            for m in re.finditer(r"[A-Za-z0-9_'’^=*+/-]+", s)]


def grams(toks, n):
    return {tuple(t[0] for t in toks[i:i + n]) for i in range(len(toks) - n + 1)}


class Scrub:
    def __init__(self, strip, redact):
        self.strip, self.redact = strip, redact
        self.counts = collections.Counter()

    def __call__(self, s):
        out = []
        for line in s.split('\n'):
            drop = False
            for pat, rep in self.redact:
                if rep == '@DROPLINE':
                    if pat.search(line):
                        drop = True
                        break
            if drop:
                out.append('[line omitted: not about this library]')
                self.counts['lines omitted'] += 1
                continue
            for pre, rep in self.strip:
                self.counts['paths made relative to the repository'] += line.count(pre)
                line = line.replace(pre, rep)
            for pat, rep in self.redact:
                if rep != '@DROPLINE':
                    line, n = pat.subn(rep, line)
                    self.counts['names and titles'] += n
            line, n = re.subn(r'(?:file://)?/(?:Users|private|home|tmp|var)/[^\s`"\')\]>]+', '[path outside the repository]', line)
            self.counts['paths outside the repository'] += n
            line, n = re.subn(r'https?://[^\s`"\')\]>]+', '[link]', line)
            self.counts['links'] += n
            line, n = re.subn(r'\b[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f-]{12,}\b|\btoolu_\w+|\b[0-9a-f]{16,}\b|\b[\w.+-]+@[\w-]+\.[\w.]+\b', '[id]', line)
            self.counts['ids'] += n
            out.append(line)
        return '\n'.join(out)


def redact_echo(reply, author_grams7, author_tokseqs, counter):
    toks = tokens(reply)
    mark = [False] * len(toks)
    N = 7
    for i in range(len(toks) - N + 1):
        if tuple(t[0] for t in toks[i:i + N]) in author_grams7:
            for j in range(i, i + N):
                mark[j] = True
    # quoted runs of three or more words that are the author's
    for m in re.finditer(r'["“]([^"“”\n]{6,400})["”]', reply):
        q = [t for t in toks if m.start(1) <= t[1] and t[2] <= m.end(1)]
        if len(q) >= 3:
            key = ' ' + ' '.join(t[0] for t in q) + ' '
            if any(key in seq for seq in author_tokseqs):
                for k, t in enumerate(toks):
                    if m.start(1) <= t[1] and t[2] <= m.end(1):
                        mark[k] = True
    if not any(mark):
        return reply
    out, pos, i = [], 0, 0
    while i < len(toks):
        if mark[i]:
            j = i
            while j + 1 < len(toks) and mark[j + 1]:
                j += 1
            out.append(reply[pos:toks[i][1]])
            out.append("[the author's words, omitted]")
            pos = toks[j][2]
            counter['runs of the author\'s words'] += 1
            i = j + 1
        else:
            i += 1
    out.append(reply[pos:])
    return ''.join(out)


def clip(s, head=40, tail=15):
    L = s.strip('\n').split('\n')
    if len(L) <= head + tail + 5:
        return '\n'.join(L), False
    return '\n'.join(L[:head] + ['[…]'] + L[-tail:]), True


def run(cmd):
    return subprocess.run(cmd, capture_output=True, text=True).stdout.rstrip()


def main():
    a = sys.argv[1:]
    work, out, grades, wt = a[0], a[1], a[2], a[3]
    strip, redact = [], []
    i = 4
    while i < len(a):
        if a[i] == '--strip-prefix':
            pre, rep = a[i + 1].split('=', 1)
            strip.append((pre, rep))
            i += 2
        elif a[i] == '--redact-file':
            for line in open(a[i + 1], encoding='utf-8'):
                line = line.rstrip('\n')
                if line and not line.startswith('#'):
                    pat, rep = line.split('\t')
                    redact.append((re.compile(pat), rep))
            i += 2
        else:
            raise SystemExit('unknown argument ' + a[i])
    turns = json.load(open(work + '/turns.json'))
    ag = json.load(open(work + '/agents.json'))
    comp = json.load(open(work + '/compactions.json'))
    ann = {x['n']: x for x in json.load(open(HERE + '/annotations.json'))}
    assert len(ann) == len(turns), (len(ann), len(turns))
    scrub = Scrub(strip, redact)

    # the author's word runs that the model had not written first
    seen_assistant = set()
    author_grams, author_seqs = set(), []
    per_turn_author = []
    for t in turns:
        toks = tokens(t['author'])
        g = {x for x in grams(toks, 7) if x not in seen_assistant}
        per_turn_author.append((g, ' ' + ' '.join(x[0] for x in toks) + ' '))
        for seg in t['segments']:
            for txt in seg:
                seen_assistant |= grams(tokens(txt), 7)

    # ---------------- TURNS.md
    T = []
    T.append('# Rosetta: the turn-by-turn log\n')
    T.append('From the first turn in which the author asked for the library (2026-12-08) to the '
             'end of the transcript as read (2026-12-14). Times are UTC. Produced by '
             '`scripts/extract_turns.py` and `scripts/build_record.py`; the restatements, the turn '
             'types and the notes are `scripts/annotations.json`, written by hand from each turn.\n')
    T.append('How to read an entry:\n')
    T.append('- **Directed (restated)** is a restatement, in the third person, of the rule or request '
             'the author\'s turn set. His sentences are not reproduced anywhere in this file.')
    T.append('- **The model\'s reply** is the assistant\'s text, verbatim, in a fenced block: the last text '
             'it wrote before the next event (the author\'s next turn, or a sub-agent coming back). '
             'Where sub-agents came back during the turn, the last reply before the author\'s next turn '
             'is given as well. A reply of more than 60 lines is cut to its first 40 and last 15, with `[…]` between.')
    T.append('- A bracketed mark inside a reply is a redaction made for this record (a path outside the '
             'repository, a link, an id, a name or title, a line not about this library, or a run of '
             'the author\'s own words that the reply repeated). Nothing else in a reply was changed.')
    T.append('- The replies are the model\'s statements at the time. They are not checked here. '
             'Many of the claims in them were later graded and found wanting (see `STATS.md`). '
             'A reply that says something compiled reports the model\'s own run; no reply says '
             'Mathlib\'s `RiemannHypothesis` compiled, and it is not compiled.')
    T.append('- **Counts** gives the tool calls of the turn by tool, without their content.\n')
    clipped = 0
    for k, t in enumerate(turns, 1):
        an = ann[k]
        author_grams |= per_turn_author[k - 1][0]
        author_seqs.append(per_turn_author[k - 1][1])
        how = 'typed' if t['how'] == 'typed' else 'sent while the model was working'
        T.append(f"## Turn {k} · {t['ts'][:10]} {t['ts'][11:16]} · {an['type']}\n")
        kinds = ''
        if an['kinds']:
            kinds = ' Kind: ' + '; '.join(KINDS[x][0].lower() for x in an['kinds']) + '.'
        T.append(f"**Directed (restated; {how}).** {an['restate']}{kinds}\n")
        segs = [s for s in t['segments'] if s]
        replies = []
        if segs:
            replies.append(("The model's reply (verbatim)", segs[0][-1]))
            if len(segs) > 1 and segs[-1][-1] != segs[0][-1]:
                replies.append((f"The model's last reply before the author's next turn, after "
                                f"{t['notifications']} sub-agent or background return(s) (verbatim)", segs[-1][-1]))
        if not replies:
            T.append('**The model\'s reply.** No text before the author\'s next turn.\n')
        for label, txt in replies:
            txt = redact_echo(txt, author_grams, author_seqs, scrub.counts)
            txt = scrub(txt)
            txt, was = clip(txt)
            clipped += was
            fence = '~~~~'
            while fence in txt:
                fence += '~'
            T.append(f'**{label}.**\n')
            T.append(f'{fence}text\n{txt}\n{fence}\n')
        tools = ', '.join(f'{n} {c}' for n, c in sorted(
            ((re.sub(r'^mcp__.*__', 'connector:', n), c) for n, c in t['tools'].items()), key=lambda x: -x[1]))
        total = sum(t['tools'].values())
        extra = []
        if t['notifications']:
            extra.append(f"{t['notifications']} sub-agent or background return(s)")
        if t['asks']:
            extra.append(f"{t['asks']} prompt(s) put to the author and answered")
        if t['compactions']:
            extra.append(f"{t['compactions']} compaction(s)")
        T.append(f"**Counts.** {total} tool call(s)" + (f' ({tools})' if tools else '') +
                 ('; ' + '; '.join(extra) if extra else '') + f"; {len(segs)} reply segment(s).\n")
        T.append(f"**What the turn changed.** {an['note']}\n")
    open(out + '/TURNS.md', 'w', encoding='utf-8').write('\n'.join(T))

    # ---------------- CORRECTIONS.md
    by = collections.OrderedDict((k, {'correction': [], 'warning': []}) for k in KINDS)
    for k in sorted(ann):
        an = ann[k]
        if an['type'] in ('correction', 'warning'):
            for kind in an['kinds']:
                by[kind][an['type']].append(k)
    date = {k: turns[k - 1]['ts'][:10] for k in ann}
    n_corr = sum(1 for x in ann.values() if x['type'] == 'correction')
    n_warn = sum(1 for x in ann.values() if x['type'] == 'warning')
    C = []
    C.append('# Rosetta: the corrections the author had to give\n')
    C.append('Counted from the transcript by `scripts/build_record.py` over `scripts/annotations.json`, '
             'in which each of the author\'s turns was read and tagged by hand. The turn numbers are those of `TURNS.md`.\n')
    C.append('- A **correction** is a turn in which the author told the model that something it had built, '
             'written or said was wrong. A **warning** is a turn in which he restated a rule before the work, '
             'to head off a habit he had already corrected. Go-aheads, questions and new directions are not counted.')
    C.append('- One turn can carry more than one kind, so the kinds sum to more than the turns.')
    C.append(f'- In scope: {len(turns)} author turns, of which **{n_corr} were corrections** and {n_warn} were warnings.')
    C.append('- The tagging is a reading. Where a turn was only a question that exposed a fault, or a refinement '
             'offered as a clarification, it was not counted as a correction; a stricter reader would count more.')
    C.append('- The last column is the rule as the library\'s grader file (`.claude/agents/rosetta-grader.md`) '
             'or the session\'s notes now state it, restated here.\n')
    C.append('| Kind | Corrections | Dates of corrections (turns) | Warnings (turns) | The rule as it stands now |')
    C.append('|---|---|---|---|---|')

    def cell(ks):
        d = collections.OrderedDict()
        for k in ks:
            d.setdefault(date[k][5:], []).append(str(k))
        return '; '.join(f"{dd} ({', '.join(v)})" for dd, v in d.items()) or '—'
    order = sorted(KINDS, key=lambda k: -len(by[k]['correction']))
    for kind in order:
        b = by[kind]
        C.append(f"| {KINDS[kind][0]} | {len(b['correction'])} | {cell(b['correction'])} | "
                 f"{len(b['warning'])}: {cell(b['warning'])} | {KINDS[kind][1]} |")
    C.append('')
    C.append('## Kinds named in the request for this record that have no counted turn in scope\n')
    C.append('- **Restating instead of building** and **predicting failure**, as habits corrected by name, '
             'were corrected before 2026-12-08, in work outside this record; the session\'s notes hold those '
             'rules. In scope the nearest counted kinds are the limitation line written in place of the object '
             f"({len(by['limit_line']['correction'])} corrections) and stopping or expecting non-closure "
             f"({len(by['expect_fail']['correction'])} correction, {len(by['expect_fail']['warning'])} warning).")
    C.append('- Nothing was estimated: a kind with no tagged turn is reported as zero in scope.\n')
    C.append('## Corrections that came as answers to prompts\n')
    C.append('The model put 30 interactive prompts to the author in scope. Most answers chose an offered option. '
             'Six were written out by the author in place of a choice (read by hand from the tool results). '
             'Three of those redirected or corrected the model and are restated here; the second and third are counted as corrections with their turns:\n')
    C.append('- Turn 97 (12-10): he asked why there was not one temperature object passed to both sides, so that both work on the same budget.')
    C.append('- Turn 175 (12-12): he confirmed that the stone was to be purged of the station\'s words and the station made an instance or formatter of the stone.')
    C.append('- Turn 183 (12-12): he confirmed that the multichoose is the only way to the counts of prime classes and prime factors, and questioned any second or third path.\n')
    C.append('## Every correction, in order\n')
    C.append('| Turn | Date | Kinds | What it corrected |')
    C.append('|---|---|---|---|')
    for k in sorted(ann):
        an = ann[k]
        if an['type'] == 'correction':
            C.append(f"| {k} | {date[k]} | {'; '.join(KINDS[x][0] for x in an['kinds'])} | {an['note']} |")
    C.append('')
    C.append('## Corrections per day\n')
    C.append('| Date | Author turns | Corrections | Warnings |')
    C.append('|---|---|---|---|')
    days = collections.OrderedDict()
    for k in sorted(ann):
        d = days.setdefault(date[k], [0, 0, 0])
        d[0] += 1
        d[1] += ann[k]['type'] == 'correction'
        d[2] += ann[k]['type'] == 'warning'
    for d, v in days.items():
        C.append(f'| {d} | {v[0]} | {v[1]} | {v[2]} |')
    open(out + '/CORRECTIONS.md', 'w', encoding='utf-8').write('\n'.join(C) + '\n')

    # ---------------- STATS.md
    S = []
    S.append('# Rosetta: the numbers\n')
    S.append('Every figure below was printed by a script in `scripts/`; the command is given with each. '
             '`T` is the session transcript (a JSONL file outside the repository, given on the command line), '
             '`WORK` a private scratch folder, `G` the grades folder `_briefs/rosetta-builders/grades`, '
             '`W` the library\'s worktree. Nothing is estimated; where a figure could not be had it says so.\n')
    S.append('```\npython3 scripts/extract_turns.py T WORK 2026-12-14T18:25:00Z\n'
             'python3 scripts/build_record.py WORK . G W --strip-prefix … --redact-file …\n'
             'python3 scripts/grades_table.py G\nsh scripts/git_stats.sh W origin/main\n```\n')
    S.append('## Scope\n')
    S.append(f"- First turn in scope: {turns[0]['ts'][:16]} UTC, the first turn that names the library's folder. "
             'One earlier turn (2026-11-24) uses the word Rosetta in passing, as an analogy inside other work; it is not in scope.')
    S.append(f"- Last event read: 2026-12-14T18:25 UTC (the cut-off given to `extract_turns.py`; the session was still open). "
             f"Last author turn: {turns[-1]['ts'][:16]} UTC.")
    S.append('- No author turn after the first was about other work, so none was skipped.\n')
    S.append('## Turns (`extract_turns.py`, `build_record.py`)\n')
    typed = sum(1 for t in turns if t['how'] == 'typed')
    S.append('| Figure | Count |')
    S.append('|---|---|')
    S.append(f'| Author turns | {len(turns)} ({typed} typed at a prompt, {len(turns) - typed} sent while the model was working) |')
    for ty in TYPES:
        S.append(f"| … of type {ty} | {sum(1 for x in ann.values() if x['type'] == ty)} |")
    S.append(f"| Assistant replies (a reply = the text that closes a stretch of work before the author's next turn or a sub-agent's return) | {sum(1 for t in turns for s in t['segments'] if s)} |")
    S.append(f"| Assistant messages at the API level (distinct message ids) | {sum(t['api_messages'] for t in turns)} |")
    S.append(f"| Assistant text blocks | {sum(t['text_blocks'] for t in turns)} |")
    tools = collections.Counter()
    for t in turns:
        tools.update(t['tools'])
    S.append(f"| Tool calls by the orchestrating model | {sum(tools.values())} |")
    S.append(f"| … shell commands | {tools.get('Bash', 0)} |")
    S.append(f"| … sub-agent dispatches (new agents) | {tools.get('Agent', 0)} |")
    S.append(f"| … messages to running sub-agents | {tools.get('SendMessage', 0)} |")
    S.append(f"| … interactive prompts put to the author | {tools.get('AskUserQuestion', 0)} |")
    S.append(f"| Replies cut for length in `TURNS.md` | {clipped} |")
    S.append('')
    S.append('Author turns per day (UTC):\n')
    S.append('| Date | Author turns | Corrections | Warnings |')
    S.append('|---|---|---|---|')
    for d, v in days.items():
        S.append(f'| {d} | {v[0]} | {v[1]} | {v[2]} |')
    S.append('')
    S.append('## Corrections by kind (`build_record.py` over `annotations.json`)\n')
    S.append(f'{n_corr} of the {len(turns)} author turns were corrections; {n_warn} more were warnings. '
             'A turn can carry more than one kind.\n')
    S.append('| Kind | Corrections | Warnings |')
    S.append('|---|---|---|')
    for kind in order:
        S.append(f"| {KINDS[kind][0]} | {len(by[kind]['correction'])} | {len(by[kind]['warning'])} |")
    S.append('')
    S.append('## Compactions (`extract_turns.py`)\n')
    trig = collections.Counter(c['trigger'] for c in comp)
    S.append(f"{len(comp)} compactions of the model's context in scope: " +
             ', '.join(f'{v} {k}' for k, v in trig.items()) + '. Per day: ' +
             ', '.join(f'{d} {n}' for d, n in sorted(collections.Counter(c['ts'][:10] for c in comp).items())) + '.\n')
    pre = [c['pre_tokens'] for c in comp if c.get('pre_tokens')]
    if pre:
        S.append(f'Context size recorded at the {len(pre)} compactions that carry one: least {min(pre)}, most {max(pre)} tokens.\n')
    S.append('## Sub-agents (`extract_turns.py`, from the dispatch calls and the task notifications)\n')
    disp = [d for d in ag['dispatches'] if d['tool'] == 'Agent']

    def klass(desc):
        if re.match(r'(Strict )?(re)?grade\b', desc, re.I):
            return 'grader'
        if re.match(r'(Review|Rosetta guide clean test|Leak review|Inventory|Build Rosetta interaction record)', desc):
            return 'reviewer, tester or record-keeper'
        return 'builder'
    cls = {d['tool_use_id']: klass(d['description']) for d in disp}
    notes = ag['notifications']
    by_task = collections.OrderedDict()
    for n in notes:
        if n['subagent_tokens'] is None:
            continue
        c = cls.get(n['tool_use_id'])
        by_task.setdefault(n['task_id'], dict(cls=c, runs=[]))
        if c and not by_task[n['task_id']]['cls']:
            by_task[n['task_id']]['cls'] = c
        by_task[n['task_id']]['runs'].append(n)
    S.append('| Class (by the dispatch\'s description) | Agents dispatched | Agents that reported usage | Notifications with usage | Tokens, summed over notifications | Tokens, greatest single notification per agent, summed | Tool uses, summed over notifications | Duration, summed over notifications (hours) |')
    S.append('|---|---|---|---|---|---|---|---|')
    tot = [0] * 7
    for c in ['builder', 'grader', 'reviewer, tester or record-keeper', None]:
        nd = sum(1 for d in disp if cls[d['tool_use_id']] == c) if c else 0
        tasks = [v for v in by_task.values() if v['cls'] == c]
        runs = [r for v in tasks for r in v['runs']]
        row = [nd, len(tasks), len(runs), sum(r['subagent_tokens'] for r in runs),
               sum(max(r['subagent_tokens'] for r in v['runs']) for v in tasks),
               sum(r['tool_uses'] or 0 for r in runs), sum(r['duration_ms'] or 0 for r in runs)]
        tot = [x + y for x, y in zip(tot, row)]
        if c == 'builder':
            c = 'builder (Lean, pages, ports, tools)'
        name = c or 'not matched to a dispatch in scope (dispatched before the first turn, or resumed by message)'
        S.append(f'| {name} | {row[0]} | {row[1]} | {row[2]} | {row[3]:,} | {row[4]:,} | {row[5]:,} | {row[6] / 3.6e6:.1f} |')
    S.append(f'| **All** | {tot[0]} | {tot[1]} | {tot[2]} | {tot[3]:,} | {tot[4]:,} | {tot[5]:,} | {tot[6] / 3.6e6:.1f} |')
    S.append('')
    S.append('- The transcript does not say whether an agent\'s `subagent_tokens` figure is for one run or is cumulative '
             'over its resumptions. Both sums are therefore given: over every notification, and the greatest single '
             'notification per agent. The true total lies between them.')
    S.append(f"- {sum(1 for n in notes if n['subagent_tokens'] is None)} of the {len(notes)} task notifications carry no usage figures "
             '(background shell commands, agents stopped when a session ended, notices); they are in no sum.')
    S.append('- The orchestrating model\'s own token use is not in the task notifications and was not extracted.')
    S.append('- Seven agents were dispatched in the last turn (the merge preparation, including three strict graders '
             'of the sixth hand-ins and the agent that wrote this record); those that had not reported back by the cut-off are counted as dispatched and not in the usage columns.\n')
    S.append('## Grading rounds (`grades_table.py G`)\n')
    S.append(run([sys.executable, HERE + '/grades_table.py', grades]))
    S.append('')
    S.append('Notes on the table:\n')
    S.append('- "Strict verdict" is the headline of the grade file. Under the dispatch\'s order the stricter reading '
             'of every case the rubric did not settle was the headline.')
    S.append('- "Sum with no zero rule" is the sum of the rubric table\'s points column as the grader gave it, shown '
             'only so a round can be compared with the next; under a zero the grader\'s file reports no score. '
             'In rounds A6 and S1 the grader entered 0 for each part a zero rule touched, so those sums (12, 13) '
             'are not comparable with the others. In the core rounds C1 to C4 the column was given with the '
             'zero questions read the lenient way.')
    S.append('- Two rounds of the earlier single package read ACCEPT (93) on the looser readings only (A4, A5); '
             'their strict verdict was ZERO. No grade file gives a strict verdict of ACCEPT.')
    S.append('- The builder\'s own grade was required from round A6 on (the rule of turn 176: hand back only at 85 or more). '
             'In every graded round where it was given it was 84 or more, and the grader did not bear it out.')
    S.append('- The sixth hand-ins of the core, the samples and the bridge (C6, S6, B13) were handed in on 2026-12-14. '
             'Their grading was dispatched in the last turn in scope; no grade file for them was in the folder when this was written.\n')
    S.append('## Git (`git_stats.sh W origin/main`)\n')
    S.append('Dates here are commit author dates in the machine\'s local time, not UTC.\n')
    S.append('```\n' + run(['sh', HERE + '/git_stats.sh', wt, 'origin/main']) + '\n```\n')
    S.append('- "Lines of Lean now" counts every tracked `.lean` file under the package\'s folder, which for `Lean/Rosetta` '
             'includes its check files, controls and web copy as well as the library proper.')
    S.append('- How many declarations were deleted cannot be had exactly from the history without compiling each commit. '
             'What the history gives simply is the count of diff lines that open a declaration, above: a moved or '
             'renamed declaration is counted once as removed and once as added, so "removed" is an upper bound on deletions.\n')
    S.append('## Redactions made in `TURNS.md` (`build_record.py`)\n')
    for k, v in sorted(scrub.counts.items()):
        S.append(f'- {k}: {v}')
    S.append('')
    S.append('## Not extracted\n')
    S.append('- The orchestrating model\'s own tokens and cost.')
    S.append('- Sub-agent usage for agents that had not returned by the cut-off, and for notifications that carry no usage block.')
    S.append('- An exact count of deleted declarations (see Git).')
    S.append('- The content of the 30 prompt answers, other than the three written-out answers restated in `CORRECTIONS.md`.')
    S.append('- Wall-clock time the author spent; the transcript gives the times of his turns only.')
    open(out + '/STATS.md', 'w', encoding='utf-8').write('\n'.join(S) + '\n')
    print('turns', len(turns), 'corrections', n_corr, 'warnings', n_warn, 'clipped', clipped)
    print(dict(scrub.counts))


if __name__ == '__main__':
    main()
