#!/usr/bin/env python3
"""kc_write.py <facts.json>
The last step of tools/kernel_check.sh: copies the checker, its glue, the two exports and the
control into RosettaShowcase/page/kernel/, and writes RECORD.json's `kernelCheck` (and no other field)
from the facts the script measured. Every hash and size is of the copied file."""
import hashlib, json, os, shutil, sys
SHOWCASE = os.path.dirname(os.path.dirname(os.path.dirname(os.path.realpath(__file__))))  # <wt>/Lean/AIM/RosettaShowcase
PAGE_KERNEL = os.path.join(SHOWCASE, "page", "kernel")
RECORD = os.path.join(SHOWCASE, "RECORD.json")
f = json.load(open(sys.argv[1]))

def put(src, name):
    dst = os.path.join(PAGE_KERNEL, name)
    if os.path.realpath(src) != os.path.realpath(dst): shutil.copyfile(src, dst)  # the glue is versioned in place
    b = open(dst, "rb").read()
    return {"file": f"kernel/{name}", "bytes": len(b), "sha256": hashlib.sha256(b).hexdigest()}

os.makedirs(PAGE_KERNEL, exist_ok=True)
wanted = {"rosetta_check.wasm", "rosetta_check.mjs", "rosetta_whole.ndjson", "rosetta_oneLaw.ndjson", "rosetta_oneLaw_falsified.ndjson"}
for old in os.listdir(PAGE_KERNEL):
    if old not in wanted: os.remove(os.path.join(PAGE_KERNEL, old))
wasm = put(f["wasm"], "rosetta_check.wasm")
glue = put(f["glue"], "rosetta_check.mjs")
whole = put(f["whole"]["path"], "rosetta_whole.ndjson")
one = put(f["one"]["path"], "rosetta_oneLaw.ndjson")
ctl = put(f["control"]["path"], "rosetta_oneLaw_falsified.ndjson")
for a, b in ((whole, f["whole"]), (one, f["one"]), (ctl, f["control"])):
    if a["sha256"] != b["sha256"]: sys.exit(f"RECORD: the copy {a['file']} differs from the file checked")

kc = {
    "commit": f["commit"],
    "date": f["date"],
    "script": "sh tools/kernel_check.sh",
    "shadow": f["shadow"],
    "lean": {"version": f["lean_version"], "githash": f["lean_githash"], "versionLine": f["lean_version_line"]},
    "exporter": {"name": f["exporter"]["name"], "version": f["exporter"]["version"], "commit": f["exporter_commit"], "format": f["exporter"]["format"]},
    "checker": {"name": "nanoda_lib", "version": f["checker_version"], "commit": f["checker_commit"],
                "wrapper": "rosetta_check 0.1.0 (wasm32-unknown-unknown, opt-level 3, machine paths remapped)",
                "permittedAxioms": ["propext", "Quot.sound"], "unpermittedAxiomHardError": True,
                "natExtension": True, "stringExtension": True},
    "wasm": wasm,
    "glue": glue,
    "exports": [
        {**whole, "name": "whole", "selection": "every constant defined in a module under Rosetta, with its closure",
         "declarationsChecked": f["whole"]["checked"], "axioms": f["whole"]["axioms"], "nativeMs": f["whole"]["ms"]},
        {**one, "name": "oneLaw", "selection": f["law"] + ", with its closure",
         "declarationsChecked": f["one"]["checked"], "axioms": f["one"]["axioms"], "nativeMs": f["one"]["ms"]},
    ],
    "control": {**ctl, "from": one["file"], "kind": f["control"]["kind"], "target": f["control"]["target"],
                "change": f["control"]["tool"], "refused": True,
                "declaration": f["control"]["declaration"], "message": f["control"]["message"],
                "nativeExit": f["control"]["exit"]},
}
rec = json.load(open(RECORD))
rec["kernelCheck"] = kc
open(RECORD, "w").write(json.dumps(rec, indent=2, ensure_ascii=False) + "\n")
print(json.dumps({"wasm": wasm["sha256"], "whole": whole["sha256"], "one": one["sha256"], "control": ctl["sha256"]}))
