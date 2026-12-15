#!/bin/sh
# Check the two choice-free core lists: `../../EGPT/CORE_MODULES.txt` (library modules) and
# `CORE_MODULES.txt` (modules of this package).
#
# A listed module passes when
#   1. it imports only listed modules (of either list) and modules of Lean core or Mathlib and its
#      dependencies (Init, Std, Lean, Mathlib, Batteries, Aesop, Qq, Plausible, ProofWidgets), and
#   2. every constant it declares depends on `propext` and `Quot.sound` at most (Lean's
#      `collectAxioms`, the computation behind `#print axioms`).
# Any failure prints a line beginning `CORE-FAIL` and the script exits 1.
#
# usage: tools/check_core.sh <shadow folder> <toolchain bin folder> <built Mathlib folder>
#   The shadow folder is the one `tools/build.sh` uses, after a build: this script runs build.sh's
#   linking and build first, then builds the library root (so every listed module is built), then
#   the check. In a copy whose lakefiles name Mathlib by a git pin, run `lake build` in the library
#   and in this package first; this script is for the shadow layout.
#   LAKE_PACKAGES is passed through to build.sh.
#   CORE_LIB_LIST / CORE_LW_LIST (optional) name other list files, for a control run.
set -eu

SHADOW_DIR=$1; LEAN_BIN=$2; MATHLIB_DIR=$3
HERE=$(realpath "$(dirname -- "$0")/..")   # Lean/AIM/LongWay
LIB=$(realpath "$HERE/../../EGPT")
LIB_LIST=${CORE_LIB_LIST:-$LIB/CORE_MODULES.txt}
LW_LIST=${CORE_LW_LIST:-$HERE/CORE_MODULES.txt}
PKG="$SHADOW_DIR/a/b/c/d/AIM/LongWay"

"$HERE/tools/build.sh" "$SHADOW_DIR" "$LEAN_BIN" "$MATHLIB_DIR" > "$SHADOW_DIR/check_core_build.log" 2>&1 \
  || { tail -40 "$SHADOW_DIR/check_core_build.log"; echo "CORE-FAIL build"; exit 1; }
# build.sh builds only the library modules this package imports; the library's list names others,
# so the library root is built too.
"$LEAN_BIN/lake" -d "$SHADOW_DIR/a/b/c/d/EGPT" build > "$SHADOW_DIR/check_core_libroot.log" 2>&1 \
  || { tail -40 "$SHADOW_DIR/check_core_libroot.log"; echo "CORE-FAIL build (library root)"; exit 1; }

listed=$(cat "$LIB_LIST" "$LW_LIST" | grep -Ev '^[[:space:]]*(#|$)' || true)
fail=0

# 1. imports, read from each listed module's source
for m in $listed; do
  case $m in
    InformationTheory.*) f="$LIB/$(echo "$m" | tr . /).lean" ;;
    LongWay.*) f="$HERE/$(echo "$m" | tr . /).lean" ;;
    *) echo "CORE-FAIL $m: not a module of either package"; fail=1; continue ;;
  esac
  [ -f "$f" ] || { echo "CORE-FAIL $m: no file $f"; fail=1; continue; }
  for i in $(sed -nE 's/^((public|meta|private)[[:space:]]+)*import[[:space:]]+(all[[:space:]]+)?([^[:space:]]+).*/\4/p' "$f"); do
    case $i in
      Init|Init.*|Std|Std.*|Lean|Lean.*|Mathlib|Mathlib.*|Batteries|Batteries.*|Aesop|Aesop.*|Qq|Qq.*|Plausible|Plausible.*|ProofWidgets|ProofWidgets.*) ;;
      *) echo "$listed" | grep -qx "$i" || { echo "CORE-FAIL $m imports $i, which is not listed"; fail=1; } ;;
    esac
  done
done

# 2. axioms of every constant declared in a listed module. Each list is loaded in its own
#    environment (the library's list, then this package's list, which imports library modules
#    itself): the two packages are not loaded into one environment.
axiom_check() { # <tag> <modules...>
  tag=$1; shift
  [ $# -gt 0 ] || { echo "CORE-CHECK $tag constants=0 failing=0 (empty list)"; return 0; }
  CHK="$PKG/.check_core_$tag.lean"
  {
    echo "import Lean"
    for m in "$@"; do echo "import $m"; done
    echo "open Lean Elab Command in"
    echo "#eval show CommandElabM Unit from do"
    echo "  let env ← getEnv"
    printf '  let listed : NameSet := [%s].foldl (fun s n => s.insert n) {}\n' \
      "$(for m in "$@"; do printf '`%s, ' "$m"; done | sed 's/, $//')"
    cat <<'LEAN'
  let mut n := 0
  let mut bad := 0
  for (c, _) in env.constants.map₁.toList do
    match env.getModuleIdxFor? c with
    | some idx =>
      let mod := env.header.moduleNames[idx.toNat]!
      if listed.contains mod then
        n := n + 1
        let axs ← Lean.collectAxioms c
        let extra := axs.filter (fun a => a != ``propext && a != ``Quot.sound)
        if !extra.isEmpty then
          bad := bad + 1
          IO.println s!"CORE-FAIL {mod} {c} {extra}"
    | none => pure ()
  IO.println s!"CORE-CHECK constants={n} failing={bad}"
LEAN
  } > "$CHK"
  out=$("$LEAN_BIN/lake" -d "$PKG" env lean "$CHK" 2>&1) || { echo "$out" | tail -20; echo "CORE-FAIL lean ($tag)"; return 1; }
  echo "$out" | grep -E '^(CORE-|error)' | sed "s/^CORE-CHECK/CORE-CHECK $tag/" || true
  echo "$out" | grep -q '^CORE-CHECK' || { echo "$out" | tail -20; echo "CORE-FAIL no result ($tag)"; return 1; }
  ! echo "$out" | grep -q '^CORE-FAIL'
}
lib_mods=$(grep -Ev '^[[:space:]]*(#|$)' "$LIB_LIST" || true)
lw_mods=$(grep -Ev '^[[:space:]]*(#|$)' "$LW_LIST" || true)
axiom_check library $lib_mods || fail=1
axiom_check longway $lw_mods || fail=1

n=$(echo "$listed" | wc -l | tr -d ' ')
if [ $fail -ne 0 ]; then echo "CORE-RESULT FAIL ($n modules)"; exit 1; fi
echo "CORE-RESULT PASS ($n modules)"
