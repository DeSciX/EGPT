# Sourced, never run. The caller sets KS to this kernel folder (<work tree>/Lean/AIM/RosettaShowcase/kernel);
# this file is the one owner of C, the cache folder outside every repository: the fetched clones, the
# cargo home, the cargo targets, the exporter's olean, the exports, the controls and the logs.
C=$(python3 -c 'import os,sys; print(os.path.realpath(os.path.join(sys.argv[1], "..", "..", "..", "..", "..", "_build", "RosettaKernel")))' "$KS") || exit 1
[ -d "$C" ] || { echo "no cache folder $C: fetch it again as kernel/SOURCES.md says"; exit 1; }
