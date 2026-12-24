#!/bin/sh
# The acceptance of the tie. Run after tools/build.sh. Takes the Lean lock.
# 1. the check on the compiled bridge (acceptance.lean) must pass;
# 2. each control in controls/ must be refused by a MISMATCH, and its twin (the lines marked
#    WRONG removed, the lines marked RIGHT restored) must compile;
# 3. the same check, on the negative controls of its clauses, must be refused by the clause
#    named; a control followed by a line `twin …` has a twin that the same check must accept.
# 4. a file made to die by a timeout must be caught by the timeout rule;
# 5. the check's report on Mathlib's zeta function, on a root whose proof names `riemannZeta`,
#    must say OCCURS.
# A refusal by a timeout refuses nothing: any "timeout" or "heartbeats" in the output of the
# check, a control, a twin or a clause fails the run.
HERE=$(python3 -c 'from pathlib import Path; import sys; print(Path(sys.argv[1]).resolve().parent.parent)' "$0")
D=${1:-$(python3 -c 'import os,sys;print(os.path.realpath(sys.argv[1]))' "$HERE/../../../../_build/RosettaBridge")}
export ELAN_TOOLCHAIN="$(cat "$HERE/lean-toolchain")"
LK=${LEAN_RUN_LOCK:-$HOME/.lean-run.lock}; TAG="rosetta-bridge-acceptance $$ $(date -u +%FT%TZ)"
n=0
while ! ( set -o noclobber; echo "$TAG" > $LK ) 2>/dev/null; do n=$((n+1)); [ $n -gt 720 ] && { echo "LEAN LOCK TIMEOUT (held by: $(cat $LK))"; exit 3; }; /bin/sleep 10; done
release() { [ -f $LK ] && [ "$(cat $LK)" = "$TAG" ] && rm -f $LK; }
trap release EXIT INT TERM
fail=0
G=$D/acceptance-controls; rm -rf $G; mkdir -p $G
timedout() { grep -qiE 'timeout|heartbeats' "$1"; }
notimeout() { if timedout "$1"; then echo "  FAIL: $(basename $1) died by a timeout, which refuses nothing"; fail=1; fi; }

# 1. the check on the tie
lake -d $D env lean "$HERE/acceptance.lean" > $D/acceptance.out.txt 2>&1; rc=$?
tr '\n' ' ' < $D/acceptance.out.txt | sed 's/  */ /g' | cut -c1-2600; echo
grep -q "NO object of Mathlib's zeta function" $D/acceptance.out.txt && echo "report: NO object of Mathlib's zeta function is named by a statement or a proof the tie reaches (reported, not required)"
grep -q "zeta function OCCURS" $D/acceptance.out.txt && echo "report: an object of Mathlib's zeta function OCCURS in the tie (reported, not required)"
echo "acceptance check exit $rc (must be 0)"; [ $rc -eq 0 ] || fail=1
notimeout $D/acceptance.out.txt

# 2. the controls and their twins
for c in "$HERE"/controls/*.lean; do
  b=$(basename $c .lean)
  lake -d $D env lean "$c" > $G/$b.out.txt 2>&1; rc=$?
  echo "control $b exit $rc (must not be 0): $(grep -m1 -i 'error' $G/$b.out.txt | cut -c1-160)"
  [ $rc -ne 0 ] || fail=1
  grep -qi 'mismatch' $G/$b.out.txt || { echo "  FAIL: $b is not refused by a mismatch"; fail=1; }
  notimeout $G/$b.out.txt
  grep -q -- '-- WRONG$' "$c" && grep -q -- '-- RIGHT: ' "$c" || { echo "  FAIL: $b has no WRONG and RIGHT lines"; fail=1; }
  sed -e '/-- WRONG$/d' -e 's/^\( *\)-- RIGHT: /\1/' "$c" > $G/${b}_twin.lean
  lake -d $D env lean $G/${b}_twin.lean > $G/${b}_twin.out.txt 2>&1; rc=$?
  echo "  twin of $b exit $rc (must be 0)"; [ $rc -eq 0 ] || fail=1
  notimeout $G/${b}_twin.out.txt
done

# 3. one negative control for each clause of the check. $1 name, $2 the clause's words, $3 the
# root, $4 the structure; the declarations come on stdin.
clause() {
  { echo 'import RosettaBridge'; echo 'import Mathlib.NumberTheory.LSeries.RiemannZeta'; cat
    sed -e '1d' -e "s/^run_cmd acceptCountAndLogTie .*/run_cmd acceptCountAndLogTie \`$3 \`$4/" "$HERE/acceptance.lean"
  } > $G/clause_$1.lean
  lake -d $D env lean $G/clause_$1.lean > $G/clause_$1.out.txt 2>&1; rc=$?
  echo "clause $1 exit $rc (must not be 0): $(grep -m1 'acceptance [A-Z ]*:' $G/clause_$1.out.txt | cut -c1-230)"
  [ $rc -ne 0 ] || fail=1
  grep -q "$2" $G/clause_$1.out.txt || { echo "  FAIL: not refused by the clause $2"; fail=1; }
  notimeout $G/clause_$1.out.txt
}
clause gone 'acceptance GONE: RosettaBridge.completed_by_formation is back' RosettaBridge.countAndLogTie RosettaBridge.CountAndLogAligned <<'X'
theorem RosettaBridge.completed_by_formation (s : ℂ) :
    completedRiemannZeta s = (HurwitzZeta.hurwitzEvenFEPair 0).Λ (s / 2) / 2 := rfl
X
clause sorry 'acceptance SORRY: RosettaBridge.sorryTie depends on sorryAx' RosettaBridge.sorryTie RosettaBridge.CountAndLogAligned <<'X'
theorem RosettaBridge.sorryTie (t : ℕ) : RosettaBridge.CountAndLogAligned t := sorry
X
clause statement 'acceptance STATEMENT: a statement the tie reaches names' RosettaBridge.restrictedTie RosettaBridge.CountAndLogAligned <<'X'
theorem RosettaBridge.restrictedTie (s : ℂ) (hs : 1 < s.re) :
    riemannZeta s = ∑' n : ℕ, 1 / ((n : ℂ) + 1) ^ s := zeta_eq_tsum_one_div_nat_add_one_cpow hs
X
clause proof 'acceptance PROOF: a proof the tie reaches uses' RosettaBridge.proofTie RosettaBridge.CountAndLogAligned <<'X'
theorem RosettaBridge.proofTie (t : ℕ) : RosettaBridge.CountAndLogAligned t :=
  (fun _ => RosettaBridge.countAndLogTie t)
    (zeta_eq_tsum_one_div_nat_add_one_cpow (s := 2) (by simp))
X
clause reach_statement 'acceptance REACH: no statement the tie reaches names' RosettaBridge.thinTie RosettaBridge.CountAndLogAligned <<'X'
theorem RosettaBridge.thinTie (t : ℕ) :
    type_of% (RosettaSamples.WholeNumberRH.riemannHypothesisWN_proved
      (1 * ((Rosetta.Obj.ofKind .complex).space t).scale)) :=
  RosettaSamples.WholeNumberRH.riemannHypothesisWN_proved _
X
clause reach_proof 'acceptance REACH: the tie does not reach' RosettaBridge.hollowTie RosettaBridge.CountAndLogAligned <<'X'
theorem RosettaBridge.hollowTie (t : ℕ) (_ : RosettaBridge.CountAndLogAligned t) :
    True := trivial
X
# the FIELD clause: a structure without the tie's field `cell`
clause field_own 'acceptance FIELD: RosettaBridge.TermsTie has no field cell' RosettaBridge.termsTie RosettaBridge.TermsTie <<'X'
structure RosettaBridge.TermsTie (t : ℕ) : Prop where
  iidEventsTotal : RosettaBridge.CountAndLogAligned t
  binaryTreeDepth : True
theorem RosettaBridge.termsTie (t : ℕ) : RosettaBridge.TermsTie t :=
  ⟨RosettaBridge.countAndLogTie t, trivial⟩
X
# the TOTAL clause: a structure with the tie's four field names whose `iidEventsTotal` is stated,
# and proved, at one fold more than the stone's folds; its other three fields are the tie's
clause total 'acceptance TOTAL: the field iidEventsTotal of RosettaBridge.WrongAligned is not' RosettaBridge.wrongTie RosettaBridge.WrongAligned <<'X'
structure RosettaBridge.WrongAligned (t : ℕ) : Prop where
  cell : type_of% (RosettaBridge.countAndLogTie t).cell
  iidEventsTotal :
    Nat.card (Rosetta.Segment (1 * ((Rosetta.Obj.ofKind .complex).space t).scale + 1))
      = (Rosetta.ShortestCode.allAddr (1 * ((Rosetta.Obj.ofKind .complex).space t).scale + 1)).length
  binaryTreeDepth : type_of% (RosettaBridge.countAndLogTie t).binaryTreeDepth
  wholeNumberRH : type_of% (RosettaBridge.countAndLogTie t).wholeNumberRH
theorem RosettaBridge.wrongTie (t : ℕ) : RosettaBridge.WrongAligned t :=
  ⟨(RosettaBridge.countAndLogTie t).cell,
   by rw [Rosetta.Source.implementation.iidEventsTotal]; exact Nat.card_fin _,
   (RosettaBridge.countAndLogTie t).binaryTreeDepth, (RosettaBridge.countAndLogTie t).wholeNumberRH⟩
X
# the BINARY TREE DEPTH clause: the tie's four field names, with `binaryTreeDepth` written with the stone's
# folds as its multiplier in the place of the source's `binaryTreeDepth` at the stone's total
clause binary_tree_depth 'acceptance BINARY TREE DEPTH: the field binaryTreeDepth of RosettaBridge.FoldsAligned is not' RosettaBridge.foldsTie RosettaBridge.FoldsAligned <<'X'
structure RosettaBridge.FoldsAligned (t : ℕ) : Prop where
  cell : type_of% (RosettaBridge.countAndLogTie t).cell
  iidEventsTotal : type_of% (RosettaBridge.countAndLogTie t).iidEventsTotal
  binaryTreeDepth : ∀ s : ℂ,
    s * Complex.log
        ((Nat.card (Rosetta.Segment (1 * ((Rosetta.Obj.ofKind .complex).space t).scale)) : ℕ) : ℂ)
      = ((1 * ((Rosetta.Obj.ofKind .complex).space t).scale : ℕ) : ℂ) * (s * Complex.log 2)
  wholeNumberRH : type_of% (RosettaBridge.countAndLogTie t).wholeNumberRH
theorem RosettaBridge.foldsTie (t : ℕ) : RosettaBridge.FoldsAligned t :=
  ⟨(RosettaBridge.countAndLogTie t).cell, (RosettaBridge.countAndLogTie t).iidEventsTotal,
   fun s => by
     have h := (RosettaBridge.countAndLogTie t).binaryTreeDepth s
     rw [Rosetta.Source.implementation.binaryTreeDepth_spec] at h; exact h,
   (RosettaBridge.countAndLogTie t).wholeNumberRH⟩
X
# the twin of a clause's control: $1 name, $2 the root, $3 the structure; declarations on stdin.
# The same check must accept it.
twin() {
  { echo 'import RosettaBridge'; echo 'import Mathlib.NumberTheory.LSeries.RiemannZeta'; cat
    sed -e '1d' -e "s/^run_cmd acceptCountAndLogTie .*/run_cmd acceptCountAndLogTie \`$2 \`$3/" "$HERE/acceptance.lean"
  } > $G/twin_$1.lean
  lake -d $D env lean $G/twin_$1.lean > $G/twin_$1.out.txt 2>&1; rc=$?
  echo "  twin of $1 exit $rc (must be 0): $(grep -o -m1 "ACCEPTED $2" $G/twin_$1.out.txt)"
  [ $rc -eq 0 ] && grep -q "ACCEPTED $2" $G/twin_$1.out.txt || fail=1
  notimeout $G/twin_$1.out.txt
}
# TOTAL again: the tie's four field names, with `iidEventsTotal` the tie's equation under the
# hypothesis `False`, which states nothing. Its twin: the same structure with the equation itself
clause total_hypothesis 'acceptance TOTAL: the field iidEventsTotal of RosettaBridge.VacuousAligned is not' RosettaBridge.vacuousTie RosettaBridge.VacuousAligned <<'X'
structure RosettaBridge.VacuousAligned (t : ℕ) : Prop where
  cell : type_of% (RosettaBridge.countAndLogTie t).cell
  iidEventsTotal : False →
    Nat.card (Rosetta.Segment (1 * ((Rosetta.Obj.ofKind .complex).space t).scale))
      = (Rosetta.ShortestCode.allAddr (1 * ((Rosetta.Obj.ofKind .complex).space t).scale)).length
  binaryTreeDepth : type_of% (RosettaBridge.countAndLogTie t).binaryTreeDepth
  wholeNumberRH : type_of% (RosettaBridge.countAndLogTie t).wholeNumberRH
theorem RosettaBridge.vacuousTie (t : ℕ) : RosettaBridge.VacuousAligned t :=
  ⟨(RosettaBridge.countAndLogTie t).cell, fun h => h.elim, (RosettaBridge.countAndLogTie t).binaryTreeDepth, (RosettaBridge.countAndLogTie t).wholeNumberRH⟩
X
twin total_hypothesis RosettaBridge.plainTie RosettaBridge.PlainAligned <<'X'
structure RosettaBridge.PlainAligned (t : ℕ) : Prop where
  cell : type_of% (RosettaBridge.countAndLogTie t).cell
  iidEventsTotal : type_of% (RosettaBridge.countAndLogTie t).iidEventsTotal
  binaryTreeDepth : type_of% (RosettaBridge.countAndLogTie t).binaryTreeDepth
  wholeNumberRH : type_of% (RosettaBridge.countAndLogTie t).wholeNumberRH
theorem RosettaBridge.plainTie (t : ℕ) : RosettaBridge.PlainAligned t :=
  ⟨(RosettaBridge.countAndLogTie t).cell, (RosettaBridge.countAndLogTie t).iidEventsTotal, (RosettaBridge.countAndLogTie t).binaryTreeDepth, (RosettaBridge.countAndLogTie t).wholeNumberRH⟩
X
# BINARY TREE DEPTH again: the field `binaryTreeDepth` under the hypothesis `False`; the same twin
clause binary_tree_depth_hypothesis 'acceptance BINARY TREE DEPTH: the field binaryTreeDepth of RosettaBridge.VacuousDepthAligned is not' RosettaBridge.vacuousDepthTie RosettaBridge.VacuousDepthAligned <<'X'
structure RosettaBridge.VacuousDepthAligned (t : ℕ) : Prop where
  cell : type_of% (RosettaBridge.countAndLogTie t).cell
  iidEventsTotal : type_of% (RosettaBridge.countAndLogTie t).iidEventsTotal
  binaryTreeDepth : False → type_of% (RosettaBridge.countAndLogTie t).binaryTreeDepth
  wholeNumberRH : type_of% (RosettaBridge.countAndLogTie t).wholeNumberRH
theorem RosettaBridge.vacuousDepthTie (t : ℕ) : RosettaBridge.VacuousDepthAligned t :=
  ⟨(RosettaBridge.countAndLogTie t).cell, (RosettaBridge.countAndLogTie t).iidEventsTotal, fun h => h.elim, (RosettaBridge.countAndLogTie t).wholeNumberRH⟩
X
twin binary_tree_depth_hypothesis RosettaBridge.plainTie RosettaBridge.PlainAligned <<'X'
structure RosettaBridge.PlainAligned (t : ℕ) : Prop where
  cell : type_of% (RosettaBridge.countAndLogTie t).cell
  iidEventsTotal : type_of% (RosettaBridge.countAndLogTie t).iidEventsTotal
  binaryTreeDepth : type_of% (RosettaBridge.countAndLogTie t).binaryTreeDepth
  wholeNumberRH : type_of% (RosettaBridge.countAndLogTie t).wholeNumberRH
theorem RosettaBridge.plainTie (t : ℕ) : RosettaBridge.PlainAligned t :=
  ⟨(RosettaBridge.countAndLogTie t).cell, (RosettaBridge.countAndLogTie t).iidEventsTotal, (RosettaBridge.countAndLogTie t).binaryTreeDepth, (RosettaBridge.countAndLogTie t).wholeNumberRH⟩
X
# the PARAMETER clause: the tie's four fields in a structure that takes a range of budgets as a
# second argument; the same twin
clause parameter 'acceptance PARAMETER: RosettaBridge.RangeAligned takes an argument other than the one budget' RosettaBridge.rangeTie RosettaBridge.RangeAligned <<'X'
structure RosettaBridge.RangeAligned (t : ℕ) (h : 3 < t) : Prop where
  cell : type_of% (RosettaBridge.countAndLogTie t).cell
  iidEventsTotal : type_of% (RosettaBridge.countAndLogTie t).iidEventsTotal
  binaryTreeDepth : type_of% (RosettaBridge.countAndLogTie t).binaryTreeDepth
  wholeNumberRH : type_of% (RosettaBridge.countAndLogTie t).wholeNumberRH
theorem RosettaBridge.rangeTie (t : ℕ) (h : 3 < t) : RosettaBridge.RangeAligned t h :=
  ⟨(RosettaBridge.countAndLogTie t).cell, (RosettaBridge.countAndLogTie t).iidEventsTotal, (RosettaBridge.countAndLogTie t).binaryTreeDepth, (RosettaBridge.countAndLogTie t).wholeNumberRH⟩
X
twin parameter RosettaBridge.plainTie RosettaBridge.PlainAligned <<'X'
structure RosettaBridge.PlainAligned (t : ℕ) : Prop where
  cell : type_of% (RosettaBridge.countAndLogTie t).cell
  iidEventsTotal : type_of% (RosettaBridge.countAndLogTie t).iidEventsTotal
  binaryTreeDepth : type_of% (RosettaBridge.countAndLogTie t).binaryTreeDepth
  wholeNumberRH : type_of% (RosettaBridge.countAndLogTie t).wholeNumberRH
theorem RosettaBridge.plainTie (t : ℕ) : RosettaBridge.PlainAligned t :=
  ⟨(RosettaBridge.countAndLogTie t).cell, (RosettaBridge.countAndLogTie t).iidEventsTotal, (RosettaBridge.countAndLogTie t).binaryTreeDepth, (RosettaBridge.countAndLogTie t).wholeNumberRH⟩
X
# the ROOT clause: the tie stated at the one budget `0`; then the tie under a hypothesis on the
# budget. The twin of both: the tie at every budget, under another name
clause root_one_budget 'acceptance ROOT: the statement of RosettaBridge.oneBudgetTie is not RosettaBridge.CountAndLogAligned at every budget' RosettaBridge.oneBudgetTie RosettaBridge.CountAndLogAligned <<'X'
theorem RosettaBridge.oneBudgetTie : RosettaBridge.CountAndLogAligned 0 := RosettaBridge.countAndLogTie 0
X
clause root_hypothesis 'acceptance ROOT: the statement of RosettaBridge.someBudgetsTie is not RosettaBridge.CountAndLogAligned at every budget' RosettaBridge.someBudgetsTie RosettaBridge.CountAndLogAligned <<'X'
theorem RosettaBridge.someBudgetsTie (t : ℕ) (_ : 3 < t) : RosettaBridge.CountAndLogAligned t := RosettaBridge.countAndLogTie t
X
twin root RosettaBridge.everyTie RosettaBridge.CountAndLogAligned <<'X'
theorem RosettaBridge.everyTie (t : ℕ) : RosettaBridge.CountAndLogAligned t := RosettaBridge.countAndLogTie t
X

# 4. the timeout rule itself: a file that dies by a timeout must be caught by the rule above
{ echo 'import RosettaBridge'
  echo 'set_option maxHeartbeats 1 in'
  echo 'example (t : ℕ) : RosettaBridge.CountAndLogAligned t := by'
  echo '  have h := RosettaBridge.countAndLogTie t'
  echo '  simp_all'
} > $G/timeout_rule.lean
lake -d $D env lean $G/timeout_rule.lean > $G/timeout_rule.out.txt 2>&1; rc=$?
if timedout $G/timeout_rule.out.txt; then echo "timeout rule: a file that dies by a timeout (exit $rc) is caught (must be caught)"
else echo "  FAIL: the timeout rule did not catch a timeout (exit $rc)"; fail=1; fi

# 5. the report on Mathlib's zeta function is read off the walk: on a root that is the tie at
# every budget, with a proof that names `riemannZeta`, the same check must pass and must say OCCURS
{ echo 'import RosettaBridge'; echo 'import Mathlib.NumberTheory.LSeries.RiemannZeta'
  echo 'theorem RosettaBridge.namingTie (t : ℕ) : RosettaBridge.CountAndLogAligned t :='
  echo '  (fun _ : riemannZeta = riemannZeta => RosettaBridge.countAndLogTie t) rfl'
  sed -e '1d' -e 's/^run_cmd acceptCountAndLogTie .*/run_cmd acceptCountAndLogTie `RosettaBridge.namingTie/' "$HERE/acceptance.lean"
} > $G/report_rule.lean
lake -d $D env lean $G/report_rule.lean > $G/report_rule.out.txt 2>&1; rc=$?
if [ $rc -eq 0 ] && grep -q "zeta function OCCURS" $G/report_rule.out.txt && ! grep -q "NO object of Mathlib's zeta function" $G/report_rule.out.txt
then echo "report rule: on a root that names riemannZeta the check (exit $rc) says OCCURS (must say so)"
else echo "  FAIL: the report on the zeta function is not read off the walk (exit $rc)"; fail=1; fi
notimeout $G/report_rule.out.txt
[ $fail -eq 0 ] && echo "ACCEPTANCE PASSED" || echo "ACCEPTANCE FAILED"
exit $fail
