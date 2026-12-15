#!/bin/sh
# Run one command under the Lean lock (the same lock and pattern as Lean/AIM/Rosetta/tools/build.sh).
# Usage: with_lean_lock.sh <tag word> <command> [args...]
L=${LEAN_RUN_LOCK:-$HOME/.lean-run.lock}
W="$1"; shift
TAG="kernel-only $W $$ $(date -u +%FT%TZ)"
n=0; while ! ( set -o noclobber; echo "$TAG" > $L ) 2>/dev/null; do n=$((n+1)); [ $n -gt 360 ] && { echo "LEAN LOCK TIMEOUT (held by: $(cat $L))"; exit 3; }; /bin/sleep 5; done
trap '[ -f $L ] && [ "$(cat $L)" = "$TAG" ] && rm -f $L' EXIT INT TERM
echo "lock taken: $TAG (waited $n x 5s)" >&2
"$@"; rc=$?
exit $rc
