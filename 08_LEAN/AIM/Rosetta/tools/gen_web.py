#!/usr/bin/env python3
"""The web copy. Rosetta's sources keep `by ring`; the browser's Lean holds only `Init`, so it
cannot run the ring step's reader. This writes `web/`, a copy of the library in which every
`ring` and `sring` is replaced by its certificate (the two expressions and one computation the
kernel checks), the elaborator's programs are left out, and nothing is imported but Rosetta's own
modules. With `--check` it writes nothing and fails when `web/` is not what it would write.
Usage: gen_web.py <Rosetta folder> <shadow build folder> [--check]"""
import re, sys, os, subprocess, pathlib
root = pathlib.Path(sys.argv[1]).resolve(); shadow = sys.argv[2]; check = "--check" in sys.argv
web = root / "web"
env = dict(os.environ, ROSETTA_CERT="1")
stale = []; ncert = 0; files = 0
# the library is what `Rosetta.lean` imports; a file under `Rosetta/` that it does not import is
# work in progress: it is named in the output and is not part of the web copy
mods = re.findall(r"^import (Rosetta\.[\w.]+)", (root / "Rosetta.lean").read_text(), re.M)
srcs = [root / "Rosetta.lean"] + sorted(root / (m.replace(".", "/") + ".lean") for m in mods)
outside = sorted(str(f.relative_to(root)) for f in (root / "Rosetta").rglob("*.lean") if f not in srcs)
if outside: print("not in the library (not imported by Rosetta.lean): " + ", ".join(outside))
for f in srcs:
    rel = f.relative_to(root); text = f.read_text(); lines = text.split("\n")
    certs = {}
    if re.search(r"\b(s?ring)\b", text) and f.name != "Rosetta.lean":
        out = subprocess.run(["lake", "-d", shadow, "env", "lean", str(f)], env=env,
                             capture_output=True, text=True).stdout
        for m in re.finditer(r"ROSETTA-CERT (\d+):(\d+) (exact .*\(by decide \+kernel\))$", out, re.M):
            key = (int(m.group(1)), int(m.group(2)))
            if "✝" in m.group(3): sys.exit(f"gen_web: {rel}:{key[0]}:{key[1]}: the certificate names a variable the source left unnamed; name it in the pattern")
            if key in certs and certs[key] != m.group(3):
                sys.exit(f"gen_web: {rel}:{key[0]}:{key[1]}: one `ring` closes goals with different certificates; split it")
            certs[key] = m.group(3)
        if "error" in out and re.search(r": error", out): sys.exit(f"gen_web: {rel} does not compile:\n{out[:2000]}")
    for (ln, col) in sorted(certs, reverse=True):
        line = lines[ln - 1]; m = re.match(r"s?ring\b", line[col:])
        if not m: sys.exit(f"gen_web: {rel}:{ln}:{col}: no ring step at the reported place")
        lines[ln - 1] = line[:col] + certs[(ln, col)] + line[col + m.end():]
    ncert += len(certs)
    out_lines = []; skip = False
    for l in lines:
        if l.startswith("-- web:skip-begin"): skip = True; continue
        if l.startswith("-- web:skip-end"): skip = False; continue
        if skip or re.match(r"import Lean\b", l): continue
        out_lines.append(l)
    new = "\n".join(out_lines)
    left = [i + 1 for i, l in enumerate(out_lines) if re.search(r"(^|[\s;(])s?ring\s*($|[;)])", l) and "--" not in l.split("ring")[0] and not l.lstrip().startswith(("/-", "-", "*", "|")) and "`" not in l]
    tgt = web / rel; files += 1
    if check:
        if not tgt.exists() or tgt.read_text() != new: stale.append(str(rel))
    else:
        tgt.parent.mkdir(parents=True, exist_ok=True); tgt.write_text(new)
# a generated file with no source (a module deleted or no longer imported): removed on a write, a failure on a check
want = {web / f.relative_to(root) for f in srcs}
extra = sorted(str(g.relative_to(web)) for g in [web / "Rosetta.lean", *(web / "Rosetta").rglob("*.lean")] if g.exists() and g not in want)
if check and extra: sys.exit("web copy holds files with no source: " + ", ".join(extra))
if not check:
    for g in extra: (web / g).unlink()
if check and stale: sys.exit("web copy is not current: " + ", ".join(stale))
print(f"web copy: {files} files, {ncert} ring steps written as certificates" + (" (checked current)" if check else ""))
