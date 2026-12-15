#!/usr/bin/env python3
"""The import gate, for a package given by its folder.
The package's root module is `tools/package.py::root_module`'s. A file of the package may import only the package's own modules, the modules named
after `--may-import` (a module, or a prefix ending in a dot), and the two modules of Lean's own
elaborator in ALLOWED. Any other import fails the gate. A folder at the package's top named
after `--skip` is left out (a generated copy). Where the package declares layers
(`--layers`, each `prefix=number`), a file may import its own package's modules only from its own
layer or the layers below; a file at the folder's top (the root module, a check file) is above
every layer.
Usage: import_gate.py <package folder> [--may-import <module> ...] [--skip <folder> ...] [--layers <prefix>=<n> ...]"""
import re, sys, pathlib
sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent)); from package import root_module
ALLOWED = {"Lean.Elab.Command", "Lean.Elab.Tactic", "Lake"}
root = pathlib.Path(sys.argv[1])
may = []; layers = []; skip = []; flag = None
for a in sys.argv[2:]:
    if a in ("--may-import", "--layers", "--skip"): flag = a; continue
    if flag == "--may-import": may.append(a)
    elif flag == "--skip": skip.append(a)
    elif flag == "--layers":
        pre, n = a.split("="); layers.append((pre, int(n)))
ROOT = root_module(root, "import gate")
own = ROOT
def layer(m):
    for pre, n in layers:
        if m == pre or (pre.endswith(".") and m.startswith(pre)): return n
    return max([n for _, n in layers], default=0) + 1
def allowed(m):
    return any(m == a or (a.endswith(".") and m.startswith(a)) for a in may)
bad = 0; n = 0
for f in sorted(root.rglob("*.lean")):
    rel = f.relative_to(root)
    if ".lake" in f.parts or rel.parts[0] in skip: continue
    n += 1
    top = len(rel.parts) == 1
    me = None if top else ".".join(rel.with_suffix("").parts)
    for m in re.findall(r"^\s*(?:public\s+)?(?:meta\s+)?import\s+(\S+)", f.read_text(), re.M):
        if m in ALLOWED: continue
        if m == own or m.startswith(own + "."):
            if me is not None and layers and layer(m) > layer(me):
                bad += 1; print(f"LAYER {rel}: imports {m} from a layer above")
            continue
        if allowed(m): continue
        bad += 1; print(f"IMPORT {rel}: {m}")
print(f"import gate: {bad} violation(s) in {n} file(s)")
sys.exit(1 if bad else 0)
