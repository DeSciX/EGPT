#!/bin/sh
# Build the LongWay package in a shadow folder, then print the capstones' axioms.
#
# This tool is for the layout in which the lakefiles name Mathlib by the relative path
# "../../../../../../Lean/mathlib4-window" (a copy that names Mathlib by a git pin builds with
# `lake exe cache get && lake build` and does not need it). A shadow folder gives that path a target wherever the sources sit: the library and this package are
# linked into <shadow>/a/b/c/d/{EGPT,AIM/LongWay}, and <shadow>/Lean/mathlib4-window links to a
# built Mathlib. Build products go under the shadow folder, not under the sources.
#
# usage: tools/build.sh <shadow folder> [<lean toolchain bin folder>] [<built Mathlib folder>]
#   or set SHADOW_DIR, LEAN_BIN and MATHLIB_DIR in the environment (arguments win).
#   LAKE_PACKAGES (optional): a folder holding Mathlib's dependency packages (batteries, aesop,
#   ...), linked as .lake/packages so that nothing is fetched.
#
# LEAN_BIN must hold the lake of the toolchain named in lean-toolchain; the script calls that lake
# by its path, never a lake on PATH (which may resolve another toolchain).
set -eu

SHADOW_DIR=${1:-${SHADOW_DIR:-}}
LEAN_BIN=${2:-${LEAN_BIN:-}}
MATHLIB_DIR=${3:-${MATHLIB_DIR:-}}
LAKE_PACKAGES=${LAKE_PACKAGES:-}

die() { echo "build.sh: $*" >&2; exit 2; }
[ -n "$SHADOW_DIR" ] || die "no shadow folder (argument 1 or SHADOW_DIR)"
[ -n "$LEAN_BIN" ] || die "no toolchain bin folder (argument 2 or LEAN_BIN)"
[ -n "$MATHLIB_DIR" ] || die "no built Mathlib folder (argument 3 or MATHLIB_DIR)"
LAKE="$LEAN_BIN/lake"
[ -x "$LAKE" ] || die "no lake at $LAKE"
[ -d "$MATHLIB_DIR" ] || die "no Mathlib folder at $MATHLIB_DIR"

HERE=$(realpath "$(dirname -- "$0")/..")   # Lean/AIM/LongWay
LIB=$(realpath "$HERE/../../EGPT")              # Lean/EGPT

want=$(cat "$HERE/lean-toolchain")
have=$("$LAKE" --version)
case "$have" in
  *"Lean version ${want#leanprover/lean4:v}"*) ;;
  *) die "lake at $LAKE is '$have'; lean-toolchain names $want" ;;
esac

mkdir -p "$SHADOW_DIR/Lean" "$SHADOW_DIR/a/b/c/d/EGPT/.lake" "$SHADOW_DIR/a/b/c/d/AIM/LongWay/.lake"
ln -sfn "$MATHLIB_DIR" "$SHADOW_DIR/Lean/mathlib4-window"

link_pkg() { # <source folder> <shadow folder> <entries...>
  src=$1; dst=$2; shift 2
  for e in "$@"; do ln -sfn "$src/$e" "$dst/$e"; done
  cp "$src/lake-manifest.json" "$dst/lake-manifest.json"
  if [ -n "$LAKE_PACKAGES" ]; then ln -sfn "$LAKE_PACKAGES" "$dst/.lake/packages"; fi
}
link_pkg "$LIB" "$SHADOW_DIR/a/b/c/d/EGPT" InformationTheory InformationTheory.lean lakefile.lean lean-toolchain
link_pkg "$HERE" "$SHADOW_DIR/a/b/c/d/AIM/LongWay" LongWay LongWay.lean axioms.lean lakefile.lean lean-toolchain

PKG="$SHADOW_DIR/a/b/c/d/AIM/LongWay"
"$LAKE" -d "$PKG" build
"$LAKE" -d "$PKG" env lean "$PKG/axioms.lean"
