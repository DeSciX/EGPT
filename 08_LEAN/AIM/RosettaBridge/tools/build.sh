#!/bin/sh
# Build the bridge in its shadow folder against the built Mathlib (it refuses to build Mathlib)
# and the built Rosetta and samples, run the framework's law check, then report
# what each tie stands on. Takes the Lean lock.
# The shadow folder's manifest: when it is missing this script writes it, without `lake update`
# (a path entry for each `require` of lakefile.lean, and the entries of each required package's
# own manifest as inherited); then it checks that the manifest holds an entry for each `require`
# and stops, naming the missing one.
# Usage: sh tools/build.sh [shadow folder]
HERE=$(python3 -c 'from pathlib import Path; import sys; print(Path(sys.argv[1]).resolve().parent.parent)' "$0")
D=${1:-$(python3 -c 'import os,sys;print(os.path.realpath(sys.argv[1]))' "$HERE/../../../../_build/RosettaBridge")}
export ELAN_TOOLCHAIN="$(cat "$HERE/lean-toolchain")"
LK=${LEAN_RUN_LOCK:-$HOME/.lean-run.lock}; TAG="rosetta-bridge-build $$ $(date -u +%FT%TZ)"
n=0
while ! ( set -o noclobber; echo "$TAG" > $LK ) 2>/dev/null; do n=$((n+1)); [ $n -gt 720 ] && { echo "LEAN LOCK TIMEOUT (held by: $(cat $LK))"; exit 3; }; /bin/sleep 10; done
release() { [ -f $LK ] && [ "$(cat $LK)" = "$TAG" ] && rm -f $LK; }
trap release EXIT INT TERM
mkdir -p $D/.lake; for f in RosettaBridge RosettaBridge.lean lakefile.lean lean-toolchain; do ln -sfn "$HERE/$f" $D/$f; done
[ -e $D/.lake/packages ] || ln -sfn "$(dirname "$D")/EGPT/.lake/packages" $D/.lake/packages
python3 "$HERE/tools/manifest.py" "$HERE/lakefile.lean" "$D" || exit 6
lake -d $D build --no-build Mathlib > $D/mathlib-check.log 2>&1 || { echo "Mathlib not up to date from here: refusing to build it"; exit 4; }
LEAN_NUM_THREADS=4 lake -d $D build > $D/build.log 2>&1; rc=$?
echo "bridge build exit $rc"; grep -c "sorry" $D/build.log | sed 's/^/sorry mentions in build log: /'
[ $rc -eq 0 ] || exit $rc
CORE=$(python3 -c 'from pathlib import Path; import sys; print((Path(sys.argv[1]).parent / "Rosetta").resolve())' "$HERE")
ROSETTA_LAWS="" sh "$CORE/tools/check.sh" $D "$CORE/lawcheck.lean" RosettaBridge > $D/lawcheck.out.txt 2>&1; rl=$?
grep "law check" $D/lawcheck.out.txt | sed 's/.*law check/law check/'; echo "law check exit $rl"
[ $rl -eq 0 ] || exit $rl
lake -d $D env lean "$HERE/axioms.lean" > $D/axioms.out.txt 2>&1; ra=$?
cat $D/axioms.out.txt | cut -c1-1500; echo "bridge report exit $ra"
exit $ra
