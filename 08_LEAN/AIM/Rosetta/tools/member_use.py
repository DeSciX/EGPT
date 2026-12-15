#!/usr/bin/env python3
"""The member-use check: a law draws the source's own members, and its listed ones exactly.

The package's MEMBERUSE.json lists declarations, each with the members of the source it draws in
its own definition: the entries of `members := [...]` inside `def <declaration> ...`, each
written `.<name>` or `Source.Member.<name>`. It fails both ways: a listed member the declaration
does not draw, and a member the declaration draws that is not listed. A listed declaration that
is missing fails, and so does a listed name that is not a constructor of `Source.Member` (read
from the framework's `Rosetta/Source.lean`). A package with no MEMBERUSE.json lists nothing.
A key is `<file, from the library folder, without .lean>:<declaration>`.
Usage: member_use.py <package folder> <the framework's package folder>"""
import json, pathlib, re, sys
sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent)); from package import root_module
root = pathlib.Path(sys.argv[1]); core = pathlib.Path(sys.argv[2])
ROOT = root_module(root, "member use")
lib = root / ROOT
fu = root / "MEMBERUSE.json"
want = json.loads(fu.read_text()) if fu.exists() else {}
blk = re.search(r"^inductive Source\.Member : Type\n((?:  \| \w+\n)+)", (core / "Rosetta" / "Source.lean").read_text(), re.M)
members = set(re.findall(r"\| (\w+)", blk.group(1))) if blk else set()
if not members: sys.exit("member use: no member of the source found in the framework's Source.lean")
bad = []
for key, need in want.items():
    mod, name = key.split(":")
    f = lib / (mod + ".lean")
    if not f.exists(): bad.append(f"{key}: no file {f.name}"); continue
    m = re.search(r"^def " + re.escape(name) + r"\b[^\n]*\n(.*?)(?=^/--|^def |^theorem |^end |\Z)", f.read_text(), re.M | re.S)
    if not m: bad.append(f"{key}: not declared in {f.name}"); continue
    lst = re.search(r"members\s*:=\s*\[(.*?)\]", m.group(1), re.S)
    if not lst: bad.append(f"{key}: no `members := [...]` in its definition"); continue
    drawn = [re.sub(r"^(Rosetta\.)?(Source\.Member)?\.", "", x.strip()) for x in lst.group(1).split(",") if x.strip()]
    for fld in need:
        if fld not in members: bad.append(f"{key}: `{fld}` is not a member of the source")
        elif fld not in drawn: bad.append(f"{key}: does not draw Source.Member.{fld}")
    for d in drawn:
        if d not in need: bad.append(f"{key}: draws Source.Member.{d}, which its entry does not list")
for b in bad: print("MEMBER USE:", b)
print(f"member use: {len(want)} declarations listed, {len(bad)} not passing")
sys.exit(1 if bad else 0)
