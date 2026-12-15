#!/usr/bin/env python3
"""Extract the in-scope turns of a session transcript (JSONL), line by line.

usage: extract_turns.py <transcript.jsonl> <work-dir> [<until: ISO time, UTC>]

Events stamped after <until> are ignored, so that a rerun on a transcript
that is still being written gives the same figures.

Writes into <work-dir> (a private scratch folder, NOT the record folder,
because turns.json holds the author's raw text, which the record never
reproduces):
  turns.json    one entry per author turn from the first turn that names
                Rosetta to the end: line, time, how it arrived, the author's
                text, the assistant's replies, tool-call counts
  agents.json   every Agent dispatch and SendMessage, and every task
                notification with its usage figures
  compactions.json   compaction boundaries in scope
  counts.json   raw event counts in scope

An author turn is a user event whose origin is human, or a human prompt that
was queued while the assistant was working (it arrives as an attachment).
A turn runs to the next author turn. Inside a turn, a task notification (a
sub-agent coming back) splits the assistant's work into segments; the reply
of a segment is its last text block.
"""
import sys, json, re, collections

# The record starts at the first author turn that names the library's folder.
# (One earlier turn, on 2026-11-24, uses the word Rosetta in passing as an
# analogy for other work; it is not the start.)
START_PAT = re.compile(r'Lean/Rosetta')


def text_of(content):
    if isinstance(content, str):
        return content
    if isinstance(content, list):
        return '\n'.join(x.get('text', '') for x in content
                         if isinstance(x, dict) and x.get('type') == 'text')
    return ''


def main():
    path, work = sys.argv[1], sys.argv[2]
    until = sys.argv[3] if len(sys.argv) > 3 else None
    turns, agents, notes, compactions = [], [], [], []
    counts = collections.Counter()
    cur = None
    started = False

    def new_turn(i, ts, how, txt):
        nonlocal cur
        cur = dict(line=i, ts=ts, how=how, author=txt, segments=[[]],
                   tools=collections.Counter(), assistant_msgs=0,
                   notifications=0, asks=0, compactions=0, msg_ids=[], text_blocks=0)
        turns.append(cur)

    for i, l in enumerate(open(path, encoding='utf-8')):
        try:
            d = json.loads(l)
        except Exception:
            continue
        if d.get('isSidechain'):
            continue
        t = d.get('type')
        ts = d.get('timestamp')
        if until and ts and ts > until:
            continue
        if t == 'user':
            c = d.get('message', {}).get('content')
            kind = (d.get('origin') or {}).get('kind')
            is_result = isinstance(c, list) and any(
                isinstance(x, dict) and x.get('type') == 'tool_result' for x in c)
            if kind == 'human' and not is_result:
                txt = text_of(c)
                if not started and START_PAT.search(txt):
                    started = True
                if started:
                    new_turn(i, ts, 'typed', txt)
                continue
            if not started:
                continue
            if d.get('isCompactSummary'):
                continue
            if kind == 'task-notification':
                txt = text_of(c)
                notes.append(parse_note(i, ts, txt))
                cur['notifications'] += 1
                cur['segments'].append([])
            continue
        if not started:
            continue
        if t == 'attachment':
            a = d.get('attachment', {})
            if a.get('type') == 'queued_command':
                kind = (a.get('origin') or {}).get('kind')
                txt = text_of(a.get('prompt'))
                if kind == 'human':
                    new_turn(i, ts, 'queued', txt)
                elif kind == 'task-notification':
                    notes.append(parse_note(i, ts, txt))
                    cur['notifications'] += 1
                    cur['segments'].append([])
            continue
        if t == 'system' and d.get('subtype') == 'compact_boundary':
            cm = d.get('compactMetadata') or {}
            compactions.append(dict(line=i, ts=ts, trigger=cm.get('trigger'),
                                    pre_tokens=cm.get('preTokens')))
            cur['compactions'] += 1
            continue
        if t == 'assistant':
            cur['assistant_msgs'] += 1
            mid = d.get('message', {}).get('id')
            if mid and mid not in cur['msg_ids']:
                cur['msg_ids'].append(mid)
            for b in d.get('message', {}).get('content', []) or []:
                bt = b.get('type')
                if bt == 'text' and b.get('text', '').strip():
                    cur['segments'][-1].append(b['text'])
                    cur['text_blocks'] += 1
                elif bt == 'tool_use':
                    cur['tools'][b['name']] += 1
                    if b['name'] == 'AskUserQuestion':
                        cur['asks'] += 1
                    if b['name'] in ('Agent', 'Task', 'SendMessage'):
                        inp = b.get('input', {})
                        agents.append(dict(
                            line=i, ts=ts, tool=b['name'], turn_line=cur['line'],
                            tool_use_id=b.get('id'),
                            description=inp.get('description') or inp.get('summary') or '',
                            subagent_type=inp.get('subagent_type') or '',
                            to=inp.get('to') or '',
                            prompt_head=(inp.get('prompt') or inp.get('message') or '')[:1500]
                            if isinstance(inp.get('prompt') or inp.get('message') or '', str) else ''))
    for tn in turns:
        tn['tools'] = dict(tn['tools'])
        tn['api_messages'] = len(tn.pop('msg_ids'))
    json.dump(turns, open(work + '/turns.json', 'w'))
    json.dump(dict(dispatches=agents, notifications=notes), open(work + '/agents.json', 'w'))
    json.dump(compactions, open(work + '/compactions.json', 'w'))
    print('author turns', len(turns), 'dispatch calls', len(agents),
          'notifications', len(notes), 'compactions', len(compactions))


def parse_note(i, ts, txt):
    def g(tag):
        m = re.search(r'<%s>(.*?)</%s>' % (tag, tag), txt, re.S)
        return m.group(1) if m else None
    def num(tag):
        v = g(tag)
        return int(v) if v and v.strip().isdigit() else None
    return dict(line=i, ts=ts, task_id=g('task-id'), tool_use_id=g('tool-use-id'),
                status=g('status'), summary=g('summary'),
                subagent_tokens=num('subagent_tokens'), total_tokens=num('total_tokens'),
                tool_uses=num('tool_uses'), duration_ms=num('duration_ms'),
                result_len=len(g('result') or ''))


if __name__ == '__main__':
    main()
