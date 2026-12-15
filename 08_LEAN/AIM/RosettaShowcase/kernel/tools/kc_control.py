#!/usr/bin/env python3
"""kc_control.py <one-declaration export> <control out> <theorem>
Makes the falsified control from the one-declaration export with tamper.py, by a proof-term swap:
the proof term of the theorem named, which the export must hold, becomes the proof term of the
nearest earlier theorem of
the export whose statement is a different expression with the same universe parameters, so the
checker refuses on the statement and not on a mismatch of parameters. Fails loud when the target is not a theorem of the export or no earlier
theorem with another statement exists. Prints one JSON line: kind, target, the tool's own line."""
import json, os, subprocess, sys
sys.path.insert(0, os.path.dirname(__file__))
from explib import Export
src, dst, X = sys.argv[1:4]
E = Export(src)
here = os.path.dirname(os.path.abspath(__file__))
if E.decl.get(X, (None,))[0] != "thm":
    sys.exit(f"CONTROL: {X} is not a theorem of the one-declaration export")
tx = E.decl[X][1]["type"]; vx = E.decl[X][1]["value"]; ux = E.decl[X][1].get("levelParams")
earlier = sorted(((E.decl_line[n], n) for n, (k, v) in E.decl.items()
                  if k == "thm" and E.decl_line[n] < E.decl_line[X] and v["type"] != tx and v["value"] != vx and v.get("levelParams") == ux), reverse=True)
if not earlier:
    sys.exit(f"CONTROL: no earlier theorem with another statement than {X}")
Y = earlier[0][1]
p = subprocess.run([sys.executable, os.path.join(here, "tamper.py"), "swap", src, dst, X, Y], capture_output=True, text=True)
if p.returncode != 0:
    sys.exit(f"CONTROL: tamper.py failed: {p.stdout}{p.stderr}")
print(json.dumps({"kind": "swap", "target": X, "tool": p.stdout.strip()}))
