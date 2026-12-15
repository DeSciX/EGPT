#!/usr/bin/env python3
"""The documents' lists: written from the Lean and the gate, never by hand.
Each block stands between its two marker lines (`<!-- NAME:begin -->`, `<!-- NAME:end -->`):
* README.md, `members`: every member of the source (the constructors of `Source.Member`,
  `Rosetta/Source.lean`), whether the interface holds a signature of its name, and the contracts
  its case of `Source.Member.stmt` reads (a field of `Source.Interface` that no case reads is a
  signature);
* README.md, `interface`: every field of `Source.Interface` and every definition derived on it,
  each with its own docstring and, for a field, what `Rosetta/Implementation.lean` gives it;
* README.md, `files`: every file of the library, with the names its header's `Declares:` lists
  (the header check holds that list to what the file declares);
* README.md, `gate`: the steps of the gate, the lines `# STEP:` of `tools/build.sh`;
* README.md, `lawcheck`: the clauses of the law check, the lines `* NAME:` of the header of
  `lawcheck.lean`;
* GUIDE.md, `layers`: the `--layers` arguments of the import gate's line in `tools/build.sh`;
* GUIDE.md, `mandates`: the contracts of `Source.Interface` whose docstring opens with the word
  MANDATE, each with that docstring;
* GUIDE.md, `cases`: the constructors of the inductive types of CASES below, each with its own
  docstring;
* PLAYBOOK.md, `controls`: a row for each control of the gate: for a file of `controls/`, its
  lines `-- LINE:`, `-- CHECK:` and `-- REFUSED BY:`; for a control `tools/controls.sh` makes,
  its line `# CONTROL: check | line | refusal` there;
* PLAYBOOK.md, `stone`: the stone's terms and slots (the constructors of `Stone.Term` and
  `Stone.Slot`, `Rosetta/Stone.lean`), each with its own docstring.
With `--write` the blocks are written; without it the tool fails when a block is not what it
would write.
With `--conformance <build log>` it also fails when the contracts it reads for a member (from the
text of `Source.Member.stmt`, for the block `members`) are not the contracts the conformance check
printed for that member from the proof term (the log's line `conformance reads:`), or the log has
no such line.
Usage: doc_lists.py <package folder> [--write] [--conformance <build log>]"""
import pathlib, re, sys
root = pathlib.Path(sys.argv[1]); write = "--write" in sys.argv
lib = root / "Rosetta"
one = lambda d: " ".join(d.split()).replace("|", "\\|")
iface = (lib / "Interface.lean").read_text()
body = iface[iface.index("structure Source.Interface where"):iface.index("namespace Source.Interface")]
docs = {n: one(d) for d, n in re.findall(r"/--((?:(?!-/).)*)-/\s*\n\s*(\w+) :", body, re.S)}
fields = re.findall(r"^  (\w+) :", body, re.M)
members = re.findall(r"\| (\w+)", re.search(r"^inductive Source\.Member : Type\n((?:  \| \w+\n)+)", (lib / "Source.lean").read_text(), re.M).group(1))
derived = re.findall(r"/--((?:(?!-/).)*)-/\s*\ndef (\w+) \(I : Source\.Interface\)", iface, re.S)
# the contracts each member reads: the fields its case of `Source.Member.stmt` names
stmt = (lib / "Source.lean").read_text(); stmt = stmt[stmt.index("def stmt :"):stmt.index("theorem holds")]
reads = {m: re.findall(r"implementation\.(\w+)", c) for m, c in re.findall(r"^  \| \.(\w+) =>((?:(?!^  \| ).)*)", stmt, re.M | re.S)}
sigs = [f for f in fields if not any(f in cs for cs in reads.values())]
if "--conformance" in sys.argv:
    log = pathlib.Path(sys.argv[sys.argv.index("--conformance") + 1]).read_text()
    m = re.search(r"conformance reads: (.*)$", log, re.M)
    if not m: sys.exit("doc lists: the build log has no line `conformance reads:`")
    printed = {a.strip(): sorted(x.strip() for x in b.split(",") if x.strip()) for a, b in (part.split(":") for part in m.group(1).split(";"))}
    mine = {k: sorted(v) for k, v in reads.items()}
    if printed != mine:
        for k in sorted(set(printed) | set(mine)):
            if printed.get(k) != mine.get(k): print(f"doc lists: the member {k} reads {mine.get(k)} by the text, {printed.get(k)} by the conformance check")
        sys.exit("doc lists: the members' contracts are not as the conformance check read them")
    print(f"doc lists: the contracts of {len(mine)} members are as the conformance check read them")
rows = ["| Member | Signature | Contracts |", "|---|---|---|"]
for m in members:
    cs = reads[m]
    rows.append(f"| `{m}` | {'`' + m + '`' if m in sigs else 'none'} | " + ", ".join(f"`{c}`" for c in cs) + " |")
blocks = {("README.md", "members"): "\n".join(rows)}
impl = (lib / "Implementation.lean").read_text()
given = {n: v.strip() for n, v in re.findall(r"^  (\w+)[^\n]*?:= ([^\n]+)$", impl, re.M)}
irows = ["| Name | Kind | Its docstring (`Rosetta/Interface.lean`) | In `Rosetta/Implementation.lean` |", "|---|---|---|---|"]
for f in fields:
    irows.append(f"| `{f}` | {'signature' if f in sigs else 'contract'} | {docs[f]} | `{given[f]}` |")
for d, n in derived:
    irows.append(f"| `Source.Interface.{n}` | derived definition | {one(d)} | |")
blocks[("README.md", "interface")] = "\n".join(irows)
frows = ["| File | Declares |", "|---|---|"]
for f in sorted(lib.rglob("*.lean")):
    m = re.search(r"Declares: (.*?)\.\n", f.read_text(), re.S)
    frows.append(f"| `Rosetta/{f.relative_to(lib)}` | " + (" ".join(m.group(1).split()) if m else "") + " |")
blocks[("README.md", "files")] = "\n".join(frows)
layers = re.search(r"--layers ([^|]*?) \|\|", (root / "tools" / "build.sh").read_text()).group(1)
blocks[("GUIDE.md", "layers")] = "`" + layers + "`"
mrows = ["| Contract | Its docstring (`Rosetta/Interface.lean`) |", "|---|---|"]
for f in fields:
    if docs[f].startswith("MANDATE"): mrows.append(f"| `{f}` | {docs[f]} |")
blocks[("GUIDE.md", "mandates")] = "\n".join(mrows)
def cases(file, ind):
    """the constructors of an inductive type of a file, each with its docstring"""
    t = (lib / file).read_text()
    blk = t[re.search(r"^inductive %s\b" % re.escape(ind), t, re.M).start():]
    nxt = re.search(r"\n(?=/--|def |theorem |end\b|deriving |namespace |mutual|open |structure )", blk[1:])
    blk = blk[:nxt.start() + 1] if nxt else blk
    return [(n, one(d)) for d, n in re.findall(r"/--((?:(?!-/).)*)-/\s*\n\s*\| (\w+)", blk, re.S)]
CASES = [("Foundation/Objects.lean", "Obj"), ("Foundation/Objects.lean", "Family"), ("Foundation/Objects.lean", "Dim"),
         ("Foundation/Objects.lean", "NumberKind"), ("Foundation/Ladder.lean", "Space"), ("Text.lean", "Alloc"), ("Text.lean", "Tex"), ("Script.lean", "Said")]
crows = ["| Type | Case | Its docstring |", "|---|---|---|"]
for file, ind in CASES:
    cs = cases(file, ind)
    if not cs: sys.exit(f"doc lists: no constructor with a docstring found for {ind} in {file}")
    for n, d in cs: crows.append(f"| `Rosetta/{file}::{ind}` | `{n}` | {d} |")
blocks[("GUIDE.md", "cases")] = "\n".join(crows)
steps = re.findall(r"^# STEP: (.*)$", (root / "tools" / "build.sh").read_text(), re.M)
blocks[("README.md", "gate")] = "\n".join(f"{i + 1}. {st}" for i, st in enumerate(steps))
lc = (root / "lawcheck.lean").read_text()
lrows = ["| Clause | The check stops when |", "|---|---|"]
for n, d in re.findall(r"^\* ([A-Z]+): (.*)$", lc[:lc.index("-/")], re.M): lrows.append(f"| {n} | {one(d).rstrip(';.')} |")
blocks[("README.md", "lawcheck")] = "\n".join(lrows)
forms = (lib / "Stone.lean").read_text()
srows = ["| The stone's name | Its docstring (`Rosetta/Stone.lean`) |", "|---|---|"]
for ind, what in (("Term", "a term"), ("Slot", "a slot")):
    blk = forms[forms.index(f"inductive {ind} : Type"):]
    blk = blk[:blk.index("\n/--")] if "\n/--" in blk else blk
    blk = blk[:blk.index("\nopen ")] if "\nopen " in blk else blk
    for d, n in re.findall(r"/--((?:(?!-/).)*)-/\s*\n\s*\| (\w+)", blk, re.S):
        srows.append(f"| `{n}` ({what}) | {one(d)} |")
blocks[("PLAYBOOK.md", "stone")] = "\n".join(srows)
krows = ["| A line | The check that meets it | It stops with | The control |", "|---|---|---|---|"]
for f in sorted((root / "controls").glob("*.lean")):
    t = f.read_text(); got = {k: re.search(r"^-- %s: (.*)$" % k, t, re.M) for k in ("LINE", "CHECK", "REFUSED BY")}
    if not all(got.values()): sys.exit(f"doc lists: controls/{f.name} lacks a line LINE, CHECK or REFUSED BY")
    krows.append("| " + " | ".join(one(got[k].group(1)) for k in ("LINE", "CHECK", "REFUSED BY")) + f" | `controls/{f.name}` |")
for chk, line, ref in re.findall(r"^# CONTROL: (.*?) \| (.*?) \| (.*)$", (root / "tools" / "controls.sh").read_text(), re.M):
    krows.append(f"| {line} | {chk} | {ref} | `tools/controls.sh` |")
blocks[("PLAYBOOK.md", "controls")] = "\n".join(krows)
bad = 0
for (doc, name), text in blocks.items():
    p = root / doc; s = p.read_text()
    a, b = f"<!-- {name}:begin -->\n", f"<!-- {name}:end -->"
    if a not in s or b not in s: print(f"doc lists: {doc} has no block `{name}`"); bad += 1; continue
    i = s.index(a) + len(a); j = s.index(b)
    if s[i:j] != text + "\n":
        if write: p.write_text(s[:i] + text + "\n" + s[j:])
        else: print(f"doc lists: {doc}, the block `{name}` is not what the Lean and the gate say"); bad += 1
if not write: print(f"doc lists: {len(blocks)} blocks, {bad} not current")
sys.exit(1 if bad and not write else 0)
