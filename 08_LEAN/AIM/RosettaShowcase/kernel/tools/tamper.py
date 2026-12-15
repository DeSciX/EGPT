#!/usr/bin/env python3
"""tamper.py <mode> <in.ndjson> <out.ndjson> <args...>
  swap   <thm X> <thm Y>   : X's proof term (the "value" index on X's line) := Y's proof term
  remove <decl X>          : delete X's declaration line
  lit    <thm X> <old> <new>: in X's statement AND proof term, the last element of the one list
                              ending `List.cons Nat (OfNat.ofNat Nat #old (instOfNatNat #old)) (List.nil Nat)`
                              becomes #new; new expression lines are inserted before X's line and
                              every later expression index is shifted.
Prints what was changed. Refuses if the target is not unique."""
import sys, json
sys.path.insert(0, __import__('os').path.dirname(__file__))
from explib import Export
mode, src, dst = sys.argv[1:4]; args = sys.argv[4:]
E = Export(src); L = list(E.lines)
dump = lambda o: json.dumps(o, separators=(',', ':'), ensure_ascii=False, sort_keys=True)
if mode == 'swap':
    x, y = args
    kx, vx = E.decl[x]; ky, vy = E.decl[y]
    assert kx == 'thm' and ky == 'thm'
    assert E.decl_line[y] < E.decl_line[x], 'Y must come before X so its proof term is already defined'
    i = E.decl_line[x]; o = json.loads(L[i]); old = o['thm']['value']; o['thm']['value'] = vy['value']
    assert old != vy['value']
    L[i] = dump(o)
    print(f"swap: line {i+1} (thm {x}): \"value\":{old} -> \"value\":{vy['value']} (the proof term of {y}, line {E.decl_line[y]+1}); no other line changed")
elif mode == 'remove':
    x, = args
    i = E.decl_line[x]
    users = sorted((E.decl_line[n] + 1, n) for n, (k, v) in E.decl.items()
                   if k in ('thm', 'def', 'opaque') and (x in E.consts(v['type']) or x in E.consts(v['value'])))
    print(f"remove: line {i+1} deleted ({E.decl[x][0]} {x}, {len(L[i])} bytes); first later declarations that name it: {users[:3]}")
    assert users and users[0][0] > i + 1
    del L[i]
elif mode == 'lit':
    x, old, new = args
    kx, vx = E.decl[x]; assert kx == 'thm'
    i = E.decl_line[x]
    key = lambda o: dump({k: v for k, v in o.items() if k != 'ie'})
    existing = {key(o): ix for ix, o in E.expr.items() if E.expr_line[ix] < i}
    base = 10**9  # temporary indices for the new lines; the pass below renumbers
    newlines = []
    def intern(o):
        k = key(o)
        if k in existing: return existing[k]
        ix = base + len(newlines); o = dict(o); o['ie'] = ix
        existing[k] = ix; newlines.append(dump(o)); return ix
    def cname(e):
        o = E.expr[e]; return E.names[o['const']['name']] if 'const' in o else None
    def is_target(e):
        # app(app(app(List.cons, Nat), HEAD), app(List.nil, Nat)) with HEAD = OfNat.ofNat Nat #old (instOfNatNat #old)
        try:
            a = E.expr[e]['app']; b = E.expr[a['fn']]['app']; c = E.expr[b['fn']]['app']
            if cname(c['fn']) != 'List.cons' or cname(E.expr[a['arg']]['app']['fn']) != 'List.nil': return False
            h = E.expr[b['arg']]['app']; h2 = E.expr[h['fn']]['app']
            return E.expr[h2['arg']].get('natVal') == old and cname(E.expr[h2['fn']]['app']['fn']) == 'OfNat.ofNat'
        except (KeyError, TypeError): return False
    FIELDS = ('fn', 'arg', 'type', 'value', 'body', 'struct', 'expr')
    hits = set(); memo = {}
    def rebuild(e, inside):
        if (e, inside) in memo: return memo[(e, inside)]
        o = E.expr[e]
        if inside and o.get('natVal') == old:
            r = intern({'natVal': new})
        else:
            ins = inside
            if is_target(e): hits.add(e)
            kind = [k for k in o if k != 'ie'][0]; v = o[kind]
            if isinstance(v, dict) and any(f in v for f in FIELDS):
                nv = dict(v)
                for f in FIELDS:
                    if f in v:
                        # only the HEAD of the target cons is rewritten "inside"
                        child_inside = ins or (is_target(e) and False)
                        nv[f] = rebuild(v[f], child_inside)
                if is_target(e):
                    b = E.expr[v['fn']]['app']
                    newhead = rebuild(b['arg'], True)
                    nfn = intern({'app': {'fn': b['fn'], 'arg': newhead}})
                    nv = {'fn': nfn, 'arg': v['arg']}
                r = e if nv == v else intern({kind: nv})
            else: r = e
        memo[(e, inside)] = r; return r
    nt = rebuild(vx['type'], False); nvl = rebuild(vx['value'], False)
    assert len(hits) == 1, f"target not unique: {hits}"
    assert nt != vx['type'] and nvl != vx['value']
    k = len(newlines)
    o = json.loads(L[i]); o['thm']['type'] = nt; o['thm']['value'] = nvl
    # One pass over the whole file: number expressions in order of appearance, and drop a later
    # line that repeats an expression already given (the checker refuses a repeated expression).
    seq = L[:i] + newlines + [dump(o)] + L[i + 1:]
    remap = {}; seen = {}; out = []; dropped = 0; nxt = 0
    for l in seq:
        q = json.loads(l)
        if 'ie' in q:
            oldix = q['ie']; kind = [z for z in q if z != 'ie'][0]; v = q[kind]
            if isinstance(v, dict):
                for f in FIELDS:
                    if f in v: v[f] = remap[v[f]]
            kk = key(q)
            if kk in seen: remap[oldix] = seen[kk]; dropped += 1; continue
            seen[kk] = nxt; remap[oldix] = nxt; q['ie'] = nxt; nxt += 1
            out.append(dump(q))
        elif 'in' in q or 'il' in q or 'meta' in q: out.append(l)
        else:
            (kind, v), = q.items()
            if kind == 'inductive':
                for g in ('types', 'ctors', 'recs'):
                    for t in v[g]:
                        t['type'] = remap[t['type']]
                        for r in t.get('rules', []): r['rhs'] = remap[r['rhs']]
            else:
                v['type'] = remap[v['type']]
                if 'value' in v: v['value'] = remap[v['value']]
            out.append(dump(q))
    L = out
    print(f"lit: thm {x} (line {i+1} of the input): {k} new expression lines inserted at lines {i+1}..{i+k}; "
          f"the theorem's line is now {i+k+1} with type {vx['type']}->{remap[nt]} and value {vx['value']}->{remap[nvl]}; "
          f"list element #{old} -> #{new} at expression {sorted(hits)[0]}; later expression lines renumbered in order of appearance, "
          f"{dropped} later line(s) that repeated a newly inserted expression dropped")
else: sys.exit("unknown mode")
open(dst, 'w', encoding='utf-8').write('\n'.join(L) + '\n')
