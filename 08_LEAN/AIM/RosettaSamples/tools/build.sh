#!/bin/sh
# The samples' gate. Run after the framework's gate (sh ../Rosetta/tools/build.sh) has passed.
# It calls the framework's tools with this package and its laws and scripts as arguments: the
# import gate, the member-use check (MEMBERUSE.json), the build of this package in its shadow
# folder, the level scan of the compiled constants (LEVELS.json), the axiom audit of every constant of its modules, the law check on its
# laws, and the unpaid list of its scripts against OWED.txt. Takes the Lean lock.
# Usage: sh tools/build.sh [shadow folder]
HERE=$(python3 -c 'from pathlib import Path; import sys; print(Path(sys.argv[1]).resolve().parent.parent)' "$0")
CORE=$(python3 -c 'from pathlib import Path; import sys; print((Path(sys.argv[1]).parent / "Rosetta").resolve())' "$HERE")
D=${1:-$(python3 -c 'import os,sys;print(os.path.realpath(sys.argv[1]))' "$HERE/../../../../_build/RosettaSamples")}
export ELAN_TOOLCHAIN="$(cat "$HERE/lean-toolchain")"
LAWS="RosettaSamples.WholeNumberRH.law RosettaSamples.NapierFromCounts.built RosettaSamples.NapierFromTopForm.built RosettaSamples.Satisfiability.built"
SCRIPTS="RosettaSamples.Planck.textbook RosettaSamples.Planck.station RosettaSamples.WholeNumberRH.wholeNumbers RosettaSamples.WholeNumberRH.riemannZeta RosettaSamples.NapierFromCounts.counts RosettaSamples.NapierFromTopForm.topForm RosettaSamples.Satisfiability.assignmentsScript"
LK=${LEAN_RUN_LOCK:-$HOME/.lean-run.lock}; TAG="rosetta-samples-build $$ $(date -u +%FT%TZ)"
n=0
while ! ( set -o noclobber; echo "$TAG" > $LK ) 2>/dev/null; do n=$((n+1)); [ $n -gt 720 ] && { echo "LEAN LOCK TIMEOUT (held by: $(cat $LK))"; exit 3; }; /bin/sleep 10; done
release() { [ -f $LK ] && [ "$(cat $LK)" = "$TAG" ] && rm -f $LK; }
trap release EXIT INT TERM
python3 "$CORE/tools/import_gate.py" "$HERE" --may-import Rosetta || exit 5
python3 "$CORE/tools/member_use.py" "$HERE" "$CORE" || exit 9
mkdir -p $D; for f in RosettaSamples RosettaSamples.lean lakefile.lean lean-toolchain; do ln -sfn "$HERE/$f" $D/$f; done
# the shadow folder of the framework stands beside this one, where lakefile.lean's `require` looks
[ -e "$D/../Rosetta/lakefile.lean" ] || { echo "no framework shadow folder beside $D"; exit 4; }
LEAN_NUM_THREADS=4 lake -d $D build > $D/build.log 2>&1; rc=$?
echo "samples build exit $rc"; grep -c "sorry" $D/build.log | sed 's/^/sorry mentions in build log: /'
[ $rc -eq 0 ] || exit $rc
python3 "$CORE/tools/level_scan.py" "$HERE" --locked --shadow $D || exit 8
sh "$CORE/tools/check.sh" $D "$CORE/axioms.lean" RosettaSamples > $D/axioms.out.txt 2>&1; ra=$?
tail -1 $D/axioms.out.txt | sed 's/.*axiom audit/axiom audit/'; echo "axiom audit exit $ra"
[ $ra -eq 0 ] || exit $ra
ROSETTA_LAWS="$LAWS" sh "$CORE/tools/check.sh" $D "$CORE/lawcheck.lean" RosettaSamples > $D/lawcheck.out.txt 2>&1; rl=$?
grep "law check" $D/lawcheck.out.txt | sed 's/.*law check/law check/'; echo "law check exit $rl"
[ $rl -eq 0 ] || exit $rl
# The unpaid list: every text typed by hand with nothing claimed for it, every constant written
# and not allocated, and every slot with no name, read from the scripts, must be exactly the
# reviewed list (OWED.txt).
ROSETTA_SCRIPTS="$SCRIPTS" sh "$CORE/tools/check.sh" $D "$CORE/owed.lean" RosettaSamples > $D/owed.out.txt 2>&1; ro=$?
[ $ro -eq 0 ] || { cat $D/owed.out.txt; echo "owed list exit $ro"; exit $ro; }
if ! diff "$HERE/OWED.txt" $D/owed.out.txt > $D/owed.diff.txt; then cat $D/owed.diff.txt; echo "unpaid list: NOT the reviewed list (OWED.txt)"; exit 10; fi
echo "unpaid list: as reviewed; texts typed by hand: $(grep -c '^typed: ' "$HERE/OWED.txt"); texts with a constant not allocated: $(grep -c '^owed: ' "$HERE/OWED.txt"); slots with no name: $(grep -c '^unnamed: ' "$HERE/OWED.txt")"
exit 0
