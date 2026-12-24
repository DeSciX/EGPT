#!/bin/sh
# The acceptance of the samples. Run after tools/build.sh. Takes the Lean lock.
# 1. the check on the compiled samples (acceptance.lean) must pass;
# 2. the same check, on the negative controls of its clauses (the lines `clause …` below), must
#    be refused by that clause, and each control's twin (the same file with the check's own
#    last line) must pass.
#    A control gives the check other arguments, or a declaration of its own on stdin;
#    the clause BOTH has two;
# 3. each control in controls/ must be refused by a MISMATCH, and its twin (the lines marked
#    WRONG removed, the lines marked RIGHT restored) must compile.
# Usage: sh tools/acceptance.sh [shadow folder]
HERE=$(python3 -c 'from pathlib import Path; import sys; print(Path(sys.argv[1]).resolve().parent.parent)' "$0")
D=${1:-$(python3 -c 'import os,sys;print(os.path.realpath(sys.argv[1]))' "$HERE/../../../../_build/RosettaSamples")}
export ELAN_TOOLCHAIN="$(cat "$HERE/lean-toolchain")"
LK=${LEAN_RUN_LOCK:-$HOME/.lean-run.lock}; TAG="rosetta-samples-acceptance $$ $(date -u +%FT%TZ)"
n=0
while ! ( set -o noclobber; echo "$TAG" > $LK ) 2>/dev/null; do n=$((n+1)); [ $n -gt 720 ] && { echo "LEAN LOCK TIMEOUT (held by: $(cat $LK))"; exit 3; }; /bin/sleep 10; done
release() { [ -f $LK ] && [ "$(cat $LK)" = "$TAG" ] && rm -f $LK; }
trap release EXIT INT TERM
fail=0
G=$D/acceptance-controls; rm -rf $G; mkdir -p $G
lake -d $D env lean "$HERE/acceptance.lean" > $D/acceptance.out.txt 2>&1; rc=$?
tr '\n' ' ' < $D/acceptance.out.txt | sed 's/  */ /g' | cut -c1-2400; echo
echo "acceptance check exit $rc (must be 0)"; [ $rc -eq 0 ] || fail=1
W=RosettaSamples.WholeNumberRH
REAL=$(grep '^run_cmd acceptSamples ' "$HERE/acceptance.lean")
# $1 name, $2 the clause's words, $3 the check's line in the control; declarations on stdin
clause() {
  { sed -e '/^run_cmd acceptSamples /,$d' "$HERE/acceptance.lean"; cat; } > $G/clause_$1.head
  { cat $G/clause_$1.head; echo "$3"; } > $G/clause_$1.lean
  { cat $G/clause_$1.head; echo "$REAL"; } > $G/clause_$1_twin.lean
  lake -d $D env lean $G/clause_$1.lean > $G/clause_$1.out.txt 2>&1; rc=$?
  echo "clause $1 exit $rc (must not be 0): $(grep -m1 'acceptance [A-Z ]*:' $G/clause_$1.out.txt | sed 's/.*acceptance /acceptance /' | cut -c1-230)"
  [ $rc -ne 0 ] || fail=1
  grep -qF "$2" $G/clause_$1.out.txt || { echo "  FAIL: not refused by the clause $2"; fail=1; }
  lake -d $D env lean $G/clause_$1_twin.lean > $G/clause_$1_twin.out.txt 2>&1; rc=$?
  echo "  twin of $1 exit $rc (must be 0)"; [ $rc -eq 0 ] || fail=1
}
clause statement "acceptance STATEMENT: $W.RiemannHypothesisWN is not, at every total, the statements of" "run_cmd acceptSamples \`$W.RiemannHypothesisWN [\`\`Rosetta.Source.Member.binaryTreeDepth, \`\`Rosetta.Source.Member.primeFactorsPerClass] [] [] [] []" < /dev/null
clause proof "acceptance PROOF: $W.Ctl.other does not have $W.RiemannHypothesisWN as its type" "run_cmd acceptSamples \`$W.RiemannHypothesisWN [\`\`Rosetta.Source.Member.binaryTreeDepth, \`\`Rosetta.Source.Member.primeFactorsPerClass, \`\`Rosetta.Source.Member.primeClassAndFactorCovariance] [(\`$W.Ctl.other, \`$W.RiemannHypothesisWN)] [] [] []" <<X
theorem $W.Ctl.other : $W.law.MembersStmt 0 := $W.riemannHypothesisWN_proved 0
X
clause one_call "acceptance ONE CALL: $W.Ctl.long is not one call of Rosetta.Source.Law.membersHold: its term calls 3 theorems" "run_cmd acceptSamples \`$W.RiemannHypothesisWN [\`\`Rosetta.Source.Member.binaryTreeDepth, \`\`Rosetta.Source.Member.primeFactorsPerClass, \`\`Rosetta.Source.Member.primeClassAndFactorCovariance] [] [(\`$W.Ctl.long, \`\`Rosetta.Source.Law.membersHold)] [] []" <<X
theorem $W.Ctl.long : $W.RiemannHypothesisWN := fun t =>
  ⟨@Rosetta.Source.Member.holds .binaryTreeDepth t {}, @Rosetta.Source.Member.holds .primeFactorsPerClass t {},
    @Rosetta.Source.Member.holds .primeClassAndFactorCovariance t {}⟩
X
clause one_call_beta "acceptance ONE CALL: $W.Ctl.wrapped is not one call of Rosetta.Source.Law.membersHold: its term calls 2 theorems" "run_cmd acceptSamples \`$W.RiemannHypothesisWN [\`\`Rosetta.Source.Member.binaryTreeDepth, \`\`Rosetta.Source.Member.primeFactorsPerClass, \`\`Rosetta.Source.Member.primeClassAndFactorCovariance] [] [(\`$W.Ctl.wrapped, \`\`Rosetta.Source.Law.membersHold)] [] []" <<X
theorem $W.Ctl.helper (t : Nat) : $W.law.MembersStmt t :=
  ⟨@Rosetta.Source.Member.holds .binaryTreeDepth t {}, @Rosetta.Source.Member.holds .primeFactorsPerClass t {},
    @Rosetta.Source.Member.holds .primeClassAndFactorCovariance t {}⟩
theorem $W.Ctl.wrapped : $W.RiemannHypothesisWN := fun t =>
  (fun _ => $W.Ctl.helper t) (@Rosetta.Source.Law.membersHold $W.law t {})
X
clause one_call_rfl "acceptance ONE CALL: $W.Ctl.notRfl is not one \`rfl\`: its term calls 1 theorems" "run_cmd acceptSamples \`$W.RiemannHypothesisWN [\`\`Rosetta.Source.Member.binaryTreeDepth, \`\`Rosetta.Source.Member.primeFactorsPerClass, \`\`Rosetta.Source.Member.primeClassAndFactorCovariance] [] [(\`$W.Ctl.notRfl, \`\`rfl)] [] []" <<X
theorem $W.Ctl.notRfl : type_of% RosettaSamples.NapierSame.oneObject := RosettaSamples.NapierSame.oneObject
X
clause proved "acceptance PROVED: $W.Ctl.assumed depends on [sorryAx]" "run_cmd acceptSamples \`$W.RiemannHypothesisWN [\`\`Rosetta.Source.Member.binaryTreeDepth, \`\`Rosetta.Source.Member.primeFactorsPerClass, \`\`Rosetta.Source.Member.primeClassAndFactorCovariance] [(\`$W.Ctl.assumed, \`$W.RiemannHypothesisWN)] [] [] []" <<X
theorem $W.Ctl.assumed : $W.RiemannHypothesisWN := sorry
X
clause object "acceptance OBJECT: $W.wholeNumbersStone is not the object of the class $W.RiemannZeta" "run_cmd acceptSamples \`$W.RiemannHypothesisWN [\`\`Rosetta.Source.Member.binaryTreeDepth, \`\`Rosetta.Source.Member.primeFactorsPerClass, \`\`Rosetta.Source.Member.primeClassAndFactorCovariance] [] [] [(\`$W.wholeNumbersStone, \`$W.RiemannZeta)] []" < /dev/null
# the BOTH clause: a round trip written with the first law's map on both sides, named as if its
# outer map were the second law's; then the sample's own round trip, named with the two laws in
# the other order
clause both_one_law "acceptance BOTH: the outer map of the statement of RosettaSamples.NapierSame.Ctl.oneSided does not name RosettaSamples.NapierFromTopForm.built alone of the two" "run_cmd acceptSamples \`$W.RiemannHypothesisWN [\`\`Rosetta.Source.Member.binaryTreeDepth, \`\`Rosetta.Source.Member.primeFactorsPerClass, \`\`Rosetta.Source.Member.primeClassAndFactorCovariance] [] [] [] [(\`RosettaSamples.NapierSame.Ctl.oneSided, \`RosettaSamples.NapierFromTopForm.built, \`RosettaSamples.NapierFromCounts.built)]" <<X
theorem RosettaSamples.NapierSame.Ctl.oneSided (f : Nat)
    (n : Rosetta.Segment ((RosettaSamples.NapierFromCounts.built.obj .top).space f).scale) :
    ((RosettaSamples.NapierFromCounts.built.obj .top).space f).toSegment
      (((RosettaSamples.NapierFromCounts.built.obj .top).space f).toSegment.symm n) = n :=
  Rosetta.Equiv.apply_symm_apply ((RosettaSamples.NapierFromCounts.built.obj .top).space f).toSegment n
X
clause both_other_order "acceptance BOTH: the outer map of the statement of RosettaSamples.NapierSame.foldedThenUnfolded does not name RosettaSamples.NapierFromCounts.built alone of the two" "run_cmd acceptSamples \`$W.RiemannHypothesisWN [\`\`Rosetta.Source.Member.binaryTreeDepth, \`\`Rosetta.Source.Member.primeFactorsPerClass, \`\`Rosetta.Source.Member.primeClassAndFactorCovariance] [] [] [] [(\`RosettaSamples.NapierSame.foldedThenUnfolded, \`RosettaSamples.NapierFromCounts.built, \`RosettaSamples.NapierFromTopForm.built)]" < /dev/null
# 3. the controls of controls/ and their twins
for c in "$HERE"/controls/*.lean; do
  b=$(basename $c .lean)
  lake -d $D env lean "$c" > $G/$b.out.txt 2>&1; rc=$?
  echo "control $b exit $rc (must not be 0): $(grep -m1 -i 'error' $G/$b.out.txt | cut -c1-160)"
  [ $rc -ne 0 ] || fail=1
  grep -qi 'mismatch' $G/$b.out.txt || { echo "  FAIL: $b is not refused by a mismatch"; fail=1; }
  grep -q -- '-- WRONG$' "$c" && grep -q -- '-- RIGHT: ' "$c" || { echo "  FAIL: $b has no WRONG and RIGHT lines"; fail=1; }
  sed -e '/-- WRONG$/d' -e 's/^\( *\)-- RIGHT: /\1/' "$c" > $G/${b}_twin.lean
  lake -d $D env lean $G/${b}_twin.lean > $G/${b}_twin.out.txt 2>&1; rc=$?
  echo "  twin of $b exit $rc (must be 0)"; [ $rc -eq 0 ] || fail=1
done

# Semantic occurrence controls: unused expressions and type arguments are not maps.
clause both_dead "acceptance BOTH:" "run_cmd acceptSamples \`RosettaSamples.WholeNumberRH.RiemannHypothesisWN [\`\`Rosetta.Source.Member.binaryTreeDepth, \`\`Rosetta.Source.Member.primeFactorsPerClass, \`\`Rosetta.Source.Member.primeClassAndFactorCovariance] [] [] [] [(\`Plant.dead, \`RosettaSamples.NapierFromTopForm.built, \`RosettaSamples.NapierFromCounts.built)]" <<'ASTRA_CONTROL'
open Rosetta RosettaSamples
theorem Plant.dead (f : Nat) (n : Segment ((Obj.ofKind .complex).space f).scale) :
    (Function.const (Built NapierFromTopForm.Word) ((Obj.ofKind .complex).space f).toSegment NapierFromTopForm.built)
      (Function.const (Built NapierFromCounts.Word) (((Obj.ofKind .complex).space f).toSegment.symm n) NapierFromCounts.built) = n :=
  Equiv.apply_symm_apply _ n
ASTRA_CONTROL
clause both_typeArg "acceptance BOTH:" "run_cmd acceptSamples \`RosettaSamples.WholeNumberRH.RiemannHypothesisWN [\`\`Rosetta.Source.Member.binaryTreeDepth, \`\`Rosetta.Source.Member.primeFactorsPerClass, \`\`Rosetta.Source.Member.primeClassAndFactorCovariance] [] [] [] [(\`Plant.typeArg, \`RosettaSamples.NapierFromTopForm.built, \`RosettaSamples.NapierFromCounts.built)]" <<'ASTRA_CONTROL'
open Rosetta RosettaSamples
theorem Plant.typeArg (f : Nat) (n : Segment ((Obj.ofKind .complex).space f).scale) :
    @Equiv.toFun ((NapierFromTopForm.built.obj .top).space f).Carrier (Segment ((NapierFromTopForm.built.obj .top).space f).scale)
        ((Obj.ofKind .complex).space f).toSegment
      (@Equiv.toFun (Segment ((NapierFromCounts.built.obj .top).space f).scale) ((NapierFromCounts.built.obj .top).space f).Carrier
        ((Obj.ofKind .complex).space f).toSegment.symm n) = n :=
  Equiv.apply_symm_apply _ n
ASTRA_CONTROL
clause both_letDead "acceptance BOTH:" "run_cmd acceptSamples \`RosettaSamples.WholeNumberRH.RiemannHypothesisWN [\`\`Rosetta.Source.Member.binaryTreeDepth, \`\`Rosetta.Source.Member.primeFactorsPerClass, \`\`Rosetta.Source.Member.primeClassAndFactorCovariance] [] [] [] [(\`Plant.letDead, \`RosettaSamples.NapierFromTopForm.built, \`RosettaSamples.NapierFromCounts.built)]" <<'ASTRA_CONTROL'
open Rosetta RosettaSamples
theorem Plant.letDead (f : Nat) (n : Segment ((Obj.ofKind .complex).space f).scale) :
    ((NapierFromTopForm.built.obj .top).space f).toSegment
      (let _u := NapierFromCounts.built; ((Obj.ofKind .complex).space f).toSegment.symm n) = n :=
  Equiv.apply_symm_apply _ n
ASTRA_CONTROL

clause both_nested "acceptance BOTH:" "run_cmd acceptSamples \`RosettaSamples.WholeNumberRH.RiemannHypothesisWN [\`\`Rosetta.Source.Member.binaryTreeDepth, \`\`Rosetta.Source.Member.primeFactorsPerClass, \`\`Rosetta.Source.Member.primeClassAndFactorCovariance] [] [] [] [(\`Plant.nested, \`RosettaSamples.NapierFromTopForm.built, \`RosettaSamples.NapierFromCounts.built)]" <<'ASTRA_CONTROL'
open Rosetta RosettaSamples
def Plant.fake {A B : Type} (a : A) (b : B) : B := Function.const A b a
theorem Plant.nested (f : Nat) (n : Segment ((Obj.ofKind .complex).space f).scale) :
    (Plant.fake NapierFromTopForm.built ((Obj.ofKind .complex).space f).toSegment)
      (Plant.fake NapierFromCounts.built (((Obj.ofKind .complex).space f).toSegment.symm n)) = n :=
  Equiv.apply_symm_apply _ n
ASTRA_CONTROL
[ $fail -eq 0 ] && echo "ACCEPTANCE PASSED" || echo "ACCEPTANCE FAILED"
exit $fail
