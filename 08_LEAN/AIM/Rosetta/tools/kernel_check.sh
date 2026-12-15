#!/bin/sh
# The kernel-only check. Run AFTER `sh tools/build.sh` has passed; it builds nothing.
# Exports the proof terms of the compiled web copy with Lean's exporter (under the Lean lock),
# rechecks the whole export and the export of one declaration with its closure (the files named
# `oneLaw`) with the stock nanoda checker (axioms propext and Quot.sound only, any other a hard
# error), makes a falsified control from the one-declaration export by swapping the proof of one
# theorem of its closure and fails if the checker accepts it, then copies the WebAssembly
# checker, its glue, the exports and the control into the showcase page and writes the entry
# `kernelCheck` of the showcase's file of the gate (`../RosettaShowcase`, by its tool `kc_write.py`). The declaration and the theorem are arguments; with none they are the source's
# one implementation and a lemma of the foundation it calls.
# Usage: sh tools/kernel_check.sh [shadow folder of the web copy] [declaration] [theorem of its closure]
DW=${1:-$(python3 -c 'import os,sys;print(os.path.realpath(sys.argv[1]))' "$(dirname "$0")/../../../../../_build/RosettaWeb")}
export ELAN_TOOLCHAIN="$(cat "$(dirname "$0")/../lean-toolchain")"
LAW=${2:-Rosetta.Source.implementation}
THM=${3:-Rosetta.Entropy.multichooseRow_log2}
die() { echo "KERNEL CHECK FAILED: $*"; exit 1; }
SELF=$(python3 -c 'import os,sys; print(os.path.realpath(sys.argv[1]))' "$0") || die "cannot resolve the script's path"
HERE=${SELF%/tools/kernel_check.sh}
WT=$(git -C "$HERE" rev-parse --show-toplevel) || die "$HERE is not in a git work tree"
REL=${HERE#"$WT"/}
# the kernel check's sources (versioned, beside this folder) and its cache folder C (outside every repository)
KS=$(python3 -c 'import os,sys; print(os.path.realpath(sys.argv[1]))' "$HERE/../RosettaShowcase/kernel") || die "cannot resolve the kernel folder"
. "$KS/tools/paths.sh"
WASM=$C/target-remap/wasm32-unknown-unknown/release/rosetta_check.wasm; GLUE=$KS/../page/kernel/rosetta_check.mjs

# 1. the commit, and no uncommitted change under Lean/AIM/Rosetta (an untracked file under tools/ is allowed)
COMMIT=$(git -C "$WT" rev-parse --short HEAD) || die "no commit"
DIRTY=$(git -C "$WT" status --porcelain -- "$REL" | grep -v "^?? $REL/tools/")
[ -z "$DIRTY" ] || die "uncommitted changes under $REL at $COMMIT:
$DIRTY"
echo "commit $COMMIT, $REL clean"

# 2. the shadow folder is the gate's: lake itself finds nothing to build for the web copy (its own
#    judgment, by content; a file's date is not read); the gate's web-copy axiom audit is there and clean
lake -d "$DW" build --no-build > "$DW/kernel_check_uptodate.log" 2>&1 || die "the shadow folder $DW is not built from the web copy (run sh tools/build.sh); see $DW/kernel_check_uptodate.log"
echo "shadow: lake finds the web copy built"
tail -1 "$DW/axioms.out.txt" | grep -q "; 0 outside propext and Quot.sound$" || die "the web copy's axiom audit ($DW/axioms.out.txt) is not clean"

# 3. the exports, under the Lean lock
TC=$(sed 's#/#--#; s#:#---#' "$HERE/web/lean-toolchain")
LB=${ELAN_HOME:-$HOME/.elan}/toolchains/$TC/bin
[ -x "$LB/lean" ] || die "no Lean at $LB (from web/lean-toolchain)"
[ -f "$C/exporter-build/Export.olean" ] || die "no $C/exporter-build/Export.olean: compile the exporter's module first"
O=$C/export
sh "$KS/tools/with_lean_lock.sh" kernel-check sh "$KS/tools/kc_lean.sh" "$LB" "$DW" "$O" "$LAW" || die "the export failed"

# 4. native checks
mkdir -p "$C/cfg"; N=$C/target/release/nanoda_bin; WN=$C/target/release/rosetta_check_native
[ -x "$N" ] && [ -x "$WN" ] || die "no checker binaries under $C/target/release"
WHOLE=$(python3 "$KS/tools/kc_native.py" "$N" "$WN" "$O/rosetta_whole.ndjson" "$C/cfg/kc_whole.json" "$C/logs/kc_native_whole.log") || die "native check of the whole export did not run"
ONE=$(python3 "$KS/tools/kc_native.py" "$N" "$WN" "$O/rosetta_oneLaw.ndjson" "$C/cfg/kc_one.json" "$C/logs/kc_native_one.log") || die "native check of the one-law export did not run"
echo "native whole: $WHOLE"; echo "native one law: $ONE"

# 5. the falsified control
CF=$C/tampered/rosetta_oneLaw_falsified.ndjson
CTL=$(python3 "$KS/tools/kc_control.py" "$O/rosetta_oneLaw.ndjson" "$CF" "$THM") || die "the control could not be made: $CTL"
echo "control made: $CTL"
CHK=$(python3 "$KS/tools/kc_native.py" "$N" "$WN" "$CF" "$C/cfg/kc_control.json" "$C/logs/kc_native_control.log") || die "native check of the control did not run"
echo "native control: $CHK"

# 6. the shipped WebAssembly checker in Node: the one-law export accepted, the control refused
NODE_ONE=$(node "$KS/tools/run_node.mjs" "$WASM" "$O/rosetta_oneLaw.ndjson"); NO=$?
NODE_CTL=$(node "$KS/tools/run_node.mjs" "$WASM" "$CF"); NC=$?
echo "wasm one law (exit $NO): $NODE_ONE"; echo "wasm control (exit $NC): $NODE_CTL"

# 7. every condition, then the copy and the showcase's entry `kernelCheck`
FACTS=$C/logs/kc_facts.json
python3 - "$FACTS" "$COMMIT" "$DW" "$LAW" "$O" "$CF" "$C" "$NO" "$NC" "$WHOLE" "$ONE" "$CTL" "$CHK" "$NODE_ONE" "$NODE_CTL" "$WASM" "$GLUE" <<'EOF' || die "a condition did not hold"
import hashlib, json, re, subprocess, sys, datetime
out, commit, dw, law, O, C, K, no, nc = sys.argv[1:10]
whole, one, ctl, chk, node_one, node_ctl = (json.loads(x) for x in sys.argv[10:16])
wasm, glue = sys.argv[16:18]
sha = lambda p: hashlib.sha256(open(p, "rb").read()).hexdigest()
meta = json.loads(open(f"{O}/rosetta_whole.ndjson").readline())["meta"]
meta1 = json.loads(open(f"{O}/rosetta_oneLaw.ndjson").readline())["meta"]
vline = open(f"{O}/lean_version.txt").read().strip(); githash = open(f"{O}/lean_githash.txt").read().strip()
cargo = open(f"{K}/fetched/nanoda_lib/Cargo.toml").read()
fail = []
def need(cond, what):
    if not cond: fail.append(what)
need(meta == meta1, "the two exports carry different metadata")
need(meta["lean"]["githash"] == githash, f"the export's Lean githash {meta['lean']['githash']} is not the toolchain's {githash}")
need(f"version {meta['lean']['version']}," in vline, f"the export's Lean version {meta['lean']['version']} is not in `{vline}`")
for name, r in (("whole", whole), ("one law", one)):
    need(r["exit"] == 0 and isinstance(r["checked"], int) and r["checked"] > 0, f"native check of the {name} export: exit {r['exit']}, checked {r['checked']}")
    need(r["axioms"] == ["propext", "Quot.sound"], f"native check of the {name} export: axioms {r['axioms']}")
need(chk["exit"] != 0, "THE CHECKER ACCEPTED THE FALSIFIED CONTROL")
w = chk.get("wrapper") or {}
need(w.get("ok") is False and w.get("declaration"), f"the wrapper did not name the refused declaration: {w}")
need(no == "0" and node_one["result"].get("ok") is True and node_one["result"].get("checked") == one["checked"], f"the shipped wasm on the one-law export: {node_one}")
need(nc != "0" and node_ctl["result"].get("ok") is False and node_ctl["result"].get("declaration") == w.get("declaration"), f"the shipped wasm on the control: {node_ctl}")
if fail:
    print("\n".join(fail)); sys.exit(1)
facts = {
    "commit": commit, "date": datetime.datetime.now(datetime.timezone.utc).strftime("%Y-%m-%dT%H:%MZ"), "shadow": __import__("os").path.basename(dw), "law": law,
    "lean_version": meta["lean"]["version"], "lean_githash": githash, "lean_version_line": vline,
    "exporter": {"name": meta["exporter"]["name"], "version": meta["exporter"]["version"], "format": meta["format"]["version"]},
    "exporter_commit": subprocess.run(["git", "-C", f"{K}/fetched/lean4export", "rev-parse", "HEAD"], capture_output=True, text=True).stdout.strip(),
    "checker_version": re.search(r'^version\s*=\s*"([^"]+)"', cargo, re.M).group(1),
    "checker_commit": subprocess.run(["git", "-C", f"{K}/fetched/nanoda_lib", "rev-parse", "HEAD"], capture_output=True, text=True).stdout.strip(),
    "wasm": wasm, "glue": glue,
    "whole": {**whole, "path": f"{O}/rosetta_whole.ndjson", "sha256": sha(f"{O}/rosetta_whole.ndjson")},
    "one": {**one, "path": f"{O}/rosetta_oneLaw.ndjson", "sha256": sha(f"{O}/rosetta_oneLaw.ndjson")},
    "control": {**ctl, "path": C, "sha256": sha(C), "exit": chk["exit"], "declaration": w["declaration"], "message": node_ctl["result"]["message"]},
}
open(out, "w").write(json.dumps(facts, indent=2) + "\n")
EOF
python3 "$KS/tools/kc_write.py" "$FACTS" > /dev/null || die "the showcase's entry kernelCheck could not be written"
python3 - "$FACTS" <<'EOF'
import json, sys
f = json.load(open(sys.argv[1]))
print(f"KERNEL CHECK OK at {f['commit']}: Lean {f['lean_version']}; whole {f['whole']['checked']} declarations in {f['whole']['ms']} ms, "
      f"one law {f['one']['checked']} in {f['one']['ms']} ms, axioms {', '.join(f['one']['axioms'])}; "
      f"control ({f['control']['kind']}) refused at {f['control']['declaration']}; the showcase's entry kernelCheck and page/kernel written")
EOF
