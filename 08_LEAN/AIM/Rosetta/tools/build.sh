#!/bin/sh
# The framework's gate: build Rosetta in its shadow folder, on Lean's core alone. Its steps are
# the lines marked `# STEP:` below (README.md, "The gate", lists them from here). It reads this
# package and no other. Takes the Lean lock.
# Usage: sh tools/build.sh [shadow folder] [shadow folder of the web copy]
HERE=$(python3 -c 'from pathlib import Path; import sys; print(Path(sys.argv[1]).resolve().parent.parent)' "$0")
D=${1:-$(python3 -c 'import os,sys;print(os.path.realpath(sys.argv[1]))' "$HERE/../../../../_build/Rosetta")}
# the toolchain is the package's own (`lean-toolchain`), whatever folder this is run from
export ELAN_TOOLCHAIN="$(cat "$HERE/lean-toolchain")"
LK=${LEAN_RUN_LOCK:-$HOME/.lean-run.lock}; TAG="rosetta-build $$ $(date -u +%FT%TZ)"
n=0
while ! ( set -o noclobber; echo "$TAG" > $LK ) 2>/dev/null; do n=$((n+1)); [ $n -gt 720 ] && { echo "LEAN LOCK TIMEOUT (held by: $(cat $LK))"; exit 3; }; /bin/sleep 10; done
release() { [ -f $LK ] && [ "$(cat $LK)" = "$TAG" ] && rm -f $LK; }
trap release EXIT INT TERM
# STEP: the import gate, with the layers
python3 "$HERE/tools/import_gate.py" "$HERE" --skip web --layers Rosetta.Foundation.=0 Rosetta.Interface=1 Rosetta.Implementation=2 Rosetta.Source=3 Rosetta.InterfaceNames=1 Rosetta.Conformance=4 Rosetta.RowCheck=4 Rosetta.Law=4 Rosetta.Text=1 Rosetta.Stone=2 Rosetta.Built=2 Rosetta.Forms=3 Rosetta.Script=4 Rosetta.RosettaStone=5 Rosetta.TermCheck=6 Rosetta.FormCheck=6 || exit 5
# STEP: the header check (`tools/header_list.py`): every file's header lists what the file declares
python3 "$HERE/tools/header_list.py" "$HERE" || exit 11
# STEP: the documents' lists (`tools/doc_lists.py`): each block of the three documents is what the Lean and the tools say
python3 "$HERE/tools/doc_lists.py" "$HERE" || exit 12
# STEP: the member-use check (`tools/member_use.py`)
python3 "$HERE/tools/member_use.py" "$HERE" "$HERE" || exit 9
# STEP: the build (`lake build`), with the count of its output's lines that hold the word sorry
# the shadow folder reads THIS tree: link its sources every run (a shadow linked once keeps building the tree it was first linked to)
mkdir -p $D; for f in Rosetta Rosetta.lean lakefile.lean lean-toolchain; do ln -sfn "$HERE/$f" $D/$f; done
LEAN_NUM_THREADS=4 lake -d $D build > $D/build.log 2>&1; rc=$?
echo "lake build exit $rc"; grep -c "sorry" $D/build.log | sed 's/^/sorry mentions in build log: /'
[ $rc -eq 0 ] || exit $rc
# STEP: the level scan of the compiled constants (`tools/level_scan.py`, which runs `levelscan.lean` by `tools/check.sh` and compares with `LEVELS.json`)
python3 "$HERE/tools/level_scan.py" "$HERE" --locked --shadow $D || exit 8
# STEP: the axiom audit of every constant of the package's modules (`axioms.lean`, by `tools/check.sh`; `read.lean` says which constants)
sh "$HERE/tools/check.sh" $D "$HERE/axioms.lean" Rosetta > $D/axioms.out.txt 2>&1; ra=$?
tail -1 $D/axioms.out.txt; echo "axiom audit exit $ra"
# STEP: the lines of the conformance check, the term check and the form check, from the build's output; the documents' reading of each member's contracts is held to the conformance check's (`tools/doc_lists.py --conformance`)
grep "conformance" $D/build.log | sed 's/.*conformance/conformance/'
python3 "$HERE/tools/doc_lists.py" "$HERE" --conformance $D/build.log > $D/doc_lists.out.txt 2>&1 || { cat $D/doc_lists.out.txt; exit 12; }
head -1 $D/doc_lists.out.txt
grep -A2 "term check" $D/build.log | tr '\n' ' ' | sed 's/.*term check/term check/'; echo
grep -A2 "form check" $D/build.log | tr '\n' ' ' | sed 's/.*form check/form check/'; echo
[ $ra -eq 0 ] || exit $ra
# STEP: the controls of the checks, each with its twin (`tools/controls.sh`, `controls/`)
sh "$HERE/tools/controls.sh" $D; rk=$?
echo "controls exit $rk"; [ $rk -eq 0 ] || exit 13
# STEP: the web copy (`web/`, `tools/gen_web.py`): current, importing Rosetta's own modules, built, audited
DW=${2:-$(python3 -c 'import os,sys;print(os.path.realpath(sys.argv[1]))' "$HERE/../../../../_build/RosettaWeb")}
mkdir -p $DW; for f in Rosetta Rosetta.lean lakefile.lean lean-toolchain; do ln -sfn "$HERE/web/$f" $DW/$f; done
python3 "$HERE/tools/gen_web.py" "$HERE" $D --check || exit 6
if grep -rn "^import" "$HERE/web/Rosetta" "$HERE/web/Rosetta.lean" | grep -v "import Rosetta"; then echo "web copy imports outside Rosetta"; exit 7; fi
LEAN_NUM_THREADS=4 lake -d $DW build > $DW/build.log 2>&1; rw=$?
echo "web copy build exit $rw"; [ $rw -eq 0 ] || exit $rw
sh "$HERE/tools/check.sh" $DW "$HERE/axioms.lean" Rosetta > $DW/axioms.out.txt 2>&1; rwa=$?
tail -1 $DW/axioms.out.txt | sed 's/^/web copy: /'; echo "web copy axiom audit exit $rwa"
exit $rwa
