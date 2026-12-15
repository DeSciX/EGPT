#!/bin/sh
# Run one of the framework's check files (axioms.lean, lawcheck.lean, levelscan.lean, owed.lean)
# on a compiled package. The file run is: the check file's imports, with its line `import Rosetta`
# replaced by the import of the package's root module; the reader (`read.lean`, from its line
# `open Lean in`); the check file's other lines. `ROSETTA_ROOT` is set to the root module; the
# check's other arguments are environment variables the caller sets (each check file's header
# names its own). `ROSETTA_PATH`, when set, is a folder of compiled modules added to the search
# path. Takes no lock: the caller holds the Lean lock.
# With `--reader` alone it prints the reader's lines and runs nothing (`tools/controls.sh` writes
# them in front of a check's command in a control).
# Usage: check.sh <shadow build folder> <check file> <root module>
#        check.sh --reader
HERE=$(python3 -c 'from pathlib import Path; import sys; print(Path(sys.argv[1]).resolve().parent.parent)' "$0")
reader() { sed -n '/^open Lean in$/,$p' "$HERE/read.lean"; }
[ "$1" = "--reader" ] && { reader; exit 0; }
D="$1"; F="$2"; ROOT="$3"
[ -n "$ROOT" ] || { echo "usage: check.sh <shadow build folder> <check file> <root module>"; exit 2; }
export ELAN_TOOLCHAIN="$(cat "$HERE/lean-toolchain")"
G="$D/$(basename "$F" .lean).$ROOT.lean"
{ grep '^import ' "$F" | sed "s/^import Rosetta\$/import $ROOT/"
  reader
  grep -v '^import ' "$F"; } > "$G" || exit 2
ROSETTA_ROOT="$ROOT" CHECK_FILE="$G" lake -d "$D" env sh -c 'LEAN_PATH="$LEAN_PATH${ROSETTA_PATH:+:$ROSETTA_PATH}" exec lean "$CHECK_FILE"'
