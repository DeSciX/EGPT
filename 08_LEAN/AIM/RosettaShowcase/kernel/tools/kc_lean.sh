#!/bin/sh
# The Lean part of tools/kernel_check.sh, run under the Lean lock (with_lean_lock.sh): Lean's version
# and githash, then the whole export and the export of one declaration (the files named `oneLaw`) of the compiled shadow folder.
# Builds nothing: `lake env` supplies the environment only, the driver runs in Lean's interpreter.
# Usage: kc_lean.sh <toolchain bin> <shadow folder> <out folder> <declaration>
LB="$1"; DW="$2"; O="$3"; LAW="$4"
KS=$(python3 -c 'import os,sys; print(os.path.realpath(os.path.join(os.path.dirname(sys.argv[1]), "..")))' "$0") || exit 1
. "$KS/tools/paths.sh"
"$LB/lean" --version > "$O/lean_version.txt" || exit 1
"$LB/lean" --githash > "$O/lean_githash.txt" || exit 1
run() { # <out.ndjson> <side list> [-- const]
  OUT="$1"; SIDE="$2"; shift 2
  LEAN_NUM_THREADS=4 "$LB/lake" -d "$DW" env /bin/sh -c 'LEAN_PATH='"$C"'/exporter-build:$LEAN_PATH; export LEAN_PATH; exec "$@"' sh \
    "$LB/lean" --root="$KS/exporter" --run "$KS/exporter/RosettaExport.lean" Rosetta Rosetta "$SIDE" "$@" > "$OUT"
}
run "$O/rosetta_whole.ndjson" "$O/constants_by_module.tsv" 2> "$O/export_whole.err" || { cat "$O/export_whole.err"; exit 1; }
run "$O/rosetta_oneLaw.ndjson" "$O/constants_by_module.one.tsv" -- "$LAW" 2> "$O/export_one.err" || { cat "$O/export_one.err"; exit 1; }
cat "$O/export_whole.err" "$O/export_one.err"
