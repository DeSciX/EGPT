#!/bin/sh
# Usage: run_export.sh <out.ndjson> <side list> [-- const ...]
# Runs the driver through lean's interpreter with the web copy's lake environment
# (lake env only supplies the environment; nothing is built), plus the exporter's own olean.
OUT="$1"; SIDE="$2"; shift 2
KS=$(python3 -c 'import os,sys; print(os.path.realpath(os.path.join(os.path.dirname(sys.argv[1]), "..")))' "$0") || exit 1
. "$KS/tools/paths.sh"
LEAN_NUM_THREADS=4 lake -d "$C/../RosettaWeb" env /bin/sh -c 'LEAN_PATH='"$C"'/exporter-build:$LEAN_PATH; export LEAN_PATH; exec "$@"' sh "${ELAN_HOME:-$HOME/.elan}"/toolchains/leanprover--lean4---v4.36.0/bin/lean --root="$KS/exporter" --run "$KS/exporter/RosettaExport.lean" Rosetta Rosetta "$SIDE" "$@" > "$OUT"
