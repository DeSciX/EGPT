#!/usr/bin/env python3
"""kc_native.py <nanoda_bin> <wrapper native bin> <export.ndjson> <cfg out.json> <log out>
Checks one export natively with the stock nanoda_bin (permitted axioms propext, Quot.sound; hard
error on any other; Nat and String literal extensions on, which this export needs). On a refusal it
also runs the wrapper's native binary over the same file, which names the declaration in hand.
Prints one JSON line: exit, ms, checked, axioms, and on a refusal the wrapper's result."""
import json, subprocess, sys, time
nanoda, wrapper, export, cfg_path, log = sys.argv[1:6]
cfg = {
    "export_file_path": export, "use_stdin": False, "num_threads": 1,
    "permitted_axioms": ["propext", "Quot.sound"], "unpermitted_axiom_hard_error": True,
    "nat_extension": True, "string_extension": True,
    "print_axioms": True, "pp_to_stdout": True, "print_success_message": True,
}
open(cfg_path, "w").write(json.dumps(cfg, indent=2) + "\n")
t = time.perf_counter()
p = subprocess.run([nanoda, cfg_path], capture_output=True, text=True)
ms = round((time.perf_counter() - t) * 1000, 1)
open(log, "w").write(f"$ {nanoda} {cfg_path}\nexit {p.returncode}\n--- stdout\n{p.stdout}--- stderr\n{p.stderr}")
out = {"exit": p.returncode, "ms": ms, "checked": None, "axioms": []}
for line in p.stdout.splitlines():
    if line.startswith("axiom "):
        out["axioms"].append(line.split()[1].split(".{")[0])
    if line.startswith("Checked ") and line.endswith(" declarations with no errors"):
        out["checked"] = int(line.split()[1])
if p.returncode != 0:
    out["stderr_tail"] = p.stderr.strip().splitlines()[-2:]
    w = subprocess.run([wrapper, export], capture_output=True, text=True)
    # built with panic = abort: the hook writes the result to stderr, then the process aborts
    first = next((l for l in (w.stdout + w.stderr).splitlines() if l.startswith('{"ok"')), None)
    out["wrapper_exit"] = w.returncode
    out["wrapper"] = json.loads(first) if first else None
print(json.dumps(out))
