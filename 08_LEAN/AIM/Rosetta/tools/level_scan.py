#!/usr/bin/env python3
"""The level scan: every constant of a compiled package that steps a bound number or recurses is
reviewed.

It reads the COMPILED declarations, not the text: it runs the framework's `levelscan.lean` on the
package's root module in the package's shadow build folder, by `tools/check.sh` (so the package is
built first), and that file's header says which constants are read, what a candidate is and what
is not read. Each candidate must be in the package's LEVELS.json with a kind of KINDS below and a
reason, or the scan fails. A listed name that is no longer a candidate also fails (the list may
not go stale), and so does, on the framework's own package, a kind of KINDS that no entry of its
LEVELS.json uses.
A candidate's key is `<module, from the root, without it>:<the constant's name as written>`.
It takes the Lean lock (`$LEAN_RUN_LOCK`, by default `~/.lean-run.lock`) unless `--locked` says the caller holds it.
Usage: level_scan.py <package folder> [--list] [--locked] [--shadow <shadow build folder>]
       [--path <a folder of compiled modules to add to the search path>]"""
import json, os, pathlib, re, subprocess, sys, time
sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent)); from package import root_module
args = sys.argv[1:]
def opt(flag):
    if flag in args:
        i = args.index(flag); v = args[i + 1]; del args[i:i + 2]; return v
listing = "--list" in args; locked = "--locked" in args
shadow = opt("--shadow"); extra = opt("--path")
root = pathlib.Path(args[0]).resolve(); here = pathlib.Path(__file__).resolve().parent.parent
# THE KINDS, each with what it says; listed once, here
KINDS = {
    "a contract's hypothesis: a statement, not a construction":
        "a contract of the interface states the step as what it assumes of a map",
    "compiler":
        "the step stands only in a constant the compiler made for the declaration; the declaration as written states none",
    "formatter":
        "the recursion is on a text or on an author's object and produces a text: a label, which no statement reads",
    "a check of the build":
        "an elaborator program of a check: it reads terms, and states and proves nothing",
}
ROOT = root_module(root, "level scan")
shadow = shadow or str((root / ".." / ".." / ".." / ".." / "_build" / ROOT).resolve())
LK = os.environ.get("LEAN_RUN_LOCK") or os.path.expanduser("~/.lean-run.lock"); tag = f"rosetta-level-scan {os.getpid()}"
if not locked:
    for _ in range(720):
        try:
            fd = os.open(LK, os.O_CREAT | os.O_EXCL | os.O_WRONLY); os.write(fd, tag.encode()); os.close(fd); break
        except FileExistsError: time.sleep(10)
    else: sys.exit("level scan: LEAN LOCK TIMEOUT")
try:
    env = dict(os.environ)
    if extra: env["ROSETTA_PATH"] = extra
    r = subprocess.run(["sh", str(here / "tools" / "check.sh"), shadow, str(here / "levelscan.lean"), ROOT],
                       capture_output=True, text=True, env=env, timeout=600)
finally:
    if not locked and os.path.exists(LK) and open(LK).read() == tag: os.remove(LK)
out = r.stdout + r.stderr
if r.returncode != 0 or "level scan: " not in out:
    print(out[:2000]); sys.exit(f"level scan: the reader did not run on {ROOT} in {shadow} (exit {r.returncode})")
found = {}
for k, why in re.findall(r"^level scan candidate: (\S+) (\S+)$", out, re.M): found[k] = why.split(",")
read = re.search(r"level scan: (\d+ constants read[^\n]*)", out).group(1)
if listing:
    for k, v in sorted(found.items()): print(k, ",".join(v))
    sys.exit(0)
lp = root / "LEVELS.json"
listed = json.loads(lp.read_text()) if lp.exists() else {}
bad = []
for k in sorted(found):
    e = listed.get(k)
    if not e: bad.append(f"NOT REVIEWED: {k} ({', '.join(found[k])})")
    elif e.get("kind") not in KINDS or not e.get("reason", "").strip(): bad.append(f"NO KIND OR REASON: {k}")
for k in sorted(listed):
    if k not in found: bad.append(f"STALE ENTRY: {k} is listed but is no longer a candidate")
if root == here:
    for kind in KINDS:
        if not any(e.get("kind") == kind for e in listed.values()): bad.append(f"UNUSED KIND: no entry of LEVELS.json has the kind `{kind}`")
for b in bad: print("level scan:", b)
by = {}
for k in found:
    if k in listed: by[listed[k]["kind"]] = by.get(listed[k]["kind"], 0) + 1
print("level scan: %s; %d candidates; reviewed: %s; %d not passing" % (
    read, len(found), "; ".join(f"{n} {k}" for k, n in sorted(by.items())) or "none", len(bad)))
sys.exit(1 if bad else 0)
