#!/usr/bin/env python3
"""The header check: a file declares what its header lists, and the header lists what it declares.
Every `.lean` file of the package's library folder opens with a module comment that holds one
sentence `Declares: ...` ending in a full stop at a line's end; the names in backticks in that
sentence must be exactly the names the file declares with `theorem`, `def`, `abbrev`,
`structure`, `class` or `inductive` (each by its last component; an instance has no name of its
own and is not listed). With `--write` the sentence is written from the declarations, at the end
of the module comment, in place of the one that is there.
Usage: header_list.py <package folder> [--write]"""
import pathlib, re, sys
sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent)); from package import root_module
root = pathlib.Path(sys.argv[1]); write = "--write" in sys.argv
ROOT = root_module(root, "header check")
lib = root / ROOT
DECL = re.compile(r"^(?:@\[[^\]]*\]\s*)?(?:private\s+|noncomputable\s+|partial\s+)*(?:theorem|def|abbrev|structure|class|inductive)\s+([^\s:({\[]+)", re.M)
SENT = re.compile(r"(?:Declares|Holds): (.*?)\.\n", re.S)
last = lambda n: n.split(".")[-1]
bad = 0; n = 0
for f in sorted(lib.rglob("*.lean")):
    n += 1; s = f.read_text(); rel = f.relative_to(lib)
    m = re.search(r"/-!(.*?)-/", s, re.S)
    if not m: bad += 1; print(f"HEADER {rel}: no module comment"); continue
    names = [x.group(1) for x in DECL.finditer(s)]
    if write:
        hdr = SENT.sub("", m.group(1)).rstrip("\n")
        line = "Declares: " + ", ".join(f"`{x}`" for x in names) + "." if names else "Declares: no named declaration."
        out = []; cur = ""
        for w in line.split(" "):
            if len(cur) + len(w) + 1 > 99: out.append(cur); cur = w
            else: cur = (cur + " " + w).strip()
        out.append(cur)
        s = s[:m.start(1)] + hdr + "\n" + "\n".join(out) + "\n" + s[m.end(1):]
        f.write_text(s); continue
    mm = SENT.search(m.group(1))
    if not mm: bad += 1; print(f"HEADER {rel}: no `Declares:` sentence"); continue
    listed = {last(x) for x in re.findall(r"`([^`]+)`", mm.group(1))}; have = {last(x) for x in names}
    if listed != have:
        bad += 1; print(f"HEADER {rel}: declared and not listed: {sorted(have - listed)}; listed and not declared: {sorted(listed - have)}")
if not write: print(f"header check: {bad} file(s) not passing of {n}")
sys.exit(1 if bad else 0)
