#!/usr/bin/env python3
"""export_stats.py <export.ndjson> <constants_by_module.tsv>
Counts an NDJSON export's declarations and classes them by defining module."""
import sys, json, collections
exp, tsv = sys.argv[1], sys.argv[2]
mod = {}
for line in open(tsv, encoding='utf-8'):
    line = line.rstrip('\n')
    if '\t' in line:
        n, m = line.rsplit('\t', 1); mod[n] = m
names = {0: ''}
kinds = collections.Counter(); lines = collections.Counter()
decl = []  # (kind, name)
def nm(i): return names[i]
for line in open(exp, encoding='utf-8'):
    o = json.loads(line)
    if 'in' in o:
        if 'str' in o: p, s = o['str']['pre'], o['str']['str']
        else: p, s = o['num']['pre'], str(o['num']['i'])
        names[o['in']] = (names[p] + '.' if names[p] else '') + s
        lines['name'] += 1
    elif 'il' in o: lines['level'] += 1
    elif 'ie' in o: lines['expr'] += 1
    elif 'meta' in o: lines['meta'] += 1
    else:
        lines['declaration line'] += 1
        (k, v), = o.items()
        if k == 'inductive':
            for t in v['types']: decl.append(('inductive type', nm(t['name'])))
            for t in v['ctors']: decl.append(('constructor', nm(t['name'])))
            for t in v['recs']: decl.append(('recursor', nm(t['name'])))
        else:
            decl.append((k, nm(v['name'])))
print('lines by sort:', dict(lines))
tot = collections.Counter(); own = collections.Counter(); core = collections.Counter(); unk = []
coremods = collections.Counter(); pref = 0
for k, n in decl:
    tot[k] += 1
    m = mod.get(n)
    if m is None: unk.append(n); continue
    if m == 'Rosetta' or m.startswith('Rosetta.'): own[k] += 1
    else: core[k] += 1; coremods[m.split('.')[0]] += 1
    if n.startswith('Rosetta.'): pref += 1
print('declarations (each inductive type, constructor and recursor counted as one):', sum(tot.values()))
print('  by kind:', dict(tot))
print('  defined in a Rosetta module:', sum(own.values()), dict(own))
print('  defined outside Rosetta modules:', sum(core.values()), dict(core))
print('  outside, by top module name:', dict(coremods))
print('  name begins "Rosetta.":', pref)
print('  not found in the side list:', len(unk), unk[:10])
axioms = [n for k, n in decl if k == 'axiom']
print('axiom declarations in the export:', axioms)
