"""Shared reader for a lean4export NDJSON export."""
import json
class Export:
    def __init__(self, path):
        self.lines = open(path, encoding='utf-8').read().split('\n')
        if self.lines[-1] == '': self.lines.pop()
        self.names = {0: ''}; self.expr = {}; self.expr_line = {}; self.decl_line = {}; self.decl = {}
        for i, line in enumerate(self.lines):
            o = json.loads(line)
            if 'in' in o:
                if 'str' in o: p, s = o['str']['pre'], o['str']['str']
                else: p, s = o['num']['pre'], str(o['num']['i'])
                self.names[o['in']] = (self.names[p] + '.' if self.names[p] else '') + s
            elif 'ie' in o:
                self.expr[o['ie']] = o; self.expr_line[o['ie']] = i
            elif 'il' in o or 'meta' in o: pass
            else:
                (k, v), = o.items()
                if k == 'inductive':
                    for g in ('types', 'ctors', 'recs'):
                        for t in v[g]:
                            self.decl[self.names[t['name']]] = (k, t); self.decl_line[self.names[t['name']]] = i
                else:
                    self.decl[self.names[v['name']]] = (k, v); self.decl_line[self.names[v['name']]] = i
    def children(self, e):
        o = self.expr[e]
        for k in ('app', 'lam', 'forallE', 'letE', 'proj', 'mdata'):
            if k in o:
                v = o[k]
                return [v[f] for f in ('fn', 'arg', 'type', 'value', 'body', 'struct', 'expr') if f in v]
        return []
    def consts(self, e):
        seen = set(); out = set(); st = [e]
        while st:
            x = st.pop()
            if x in seen: continue
            seen.add(x); o = self.expr[x]
            if 'const' in o: out.add(self.names[o['const']['name']])
            st.extend(self.children(x))
        return out
    def size(self, e):
        seen = set(); st = [e]
        while st:
            x = st.pop()
            if x in seen: continue
            seen.add(x); st.extend(self.children(x))
        return len(seen)
