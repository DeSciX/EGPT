#!/bin/sh
# Rebuild TURNS.md, CORRECTIONS.md and STATS.md. Read only on every source.
# usage: run_all.sh <transcript.jsonl> <work-dir> <record-dir> <grades-dir> <worktree> <redact-file> [<strip-prefix>=<replacement>]...
#   <work-dir>     a private scratch folder (it receives the author's raw text; never the record folder)
#   <redact-file>  a private list of `regex<TAB>replacement` lines (names, titles); see build_record.py
#   <strip-prefix> absolute prefixes of the repository, made relative in the printed replies
# The cut-off below fixes the end of the record so that a rerun gives the same figures.
set -e
HERE=$(dirname "$0")
T="$1"; WORK="$2"; OUT="$3"; G="$4"; W="$5"; RED="$6"; shift 6
UNTIL="${UNTIL:-2026-12-14T18:25:00Z}"
mkdir -p "$WORK"
python3 "$HERE/extract_turns.py" "$T" "$WORK" "$UNTIL"
set -- $(for p in "$@"; do printf -- '--strip-prefix %s ' "$p"; done)
python3 "$HERE/build_record.py" "$WORK" "$OUT" "$G" "$W" "$@" --redact-file "$RED"
