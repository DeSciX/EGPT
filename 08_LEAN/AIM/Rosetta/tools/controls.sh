#!/bin/sh
# The negative controls of the framework's own checks, each with its twin. Called by
# tools/build.sh after the build; the caller holds the Lean lock.
# * each file of controls/ must be refused with the words of its line `-- REFUSED BY:`; its twin
#   (the lines marked WRONG removed, the lines marked RIGHT restored) must pass. A file named
#   lawcheck_* gets the reader (`read.lean`) and the law check's own command appended, and is run
#   with the laws of its line `-- LAWS:`; a file named axioms_* gets the reader, the law check's
#   command and the axiom audit's, and the law check must not stop on it (one plant, both checks);
# * the controls made here, each on a package or a module this script writes: their lines
#   `# CONTROL:` below say the check, the line and the words of the refusal
#   (tools/doc_lists.py copies them into PLAYBOOK.md, the block `controls`).
# Usage: sh tools/controls.sh <shadow build folder>
HERE=$(python3 -c 'from pathlib import Path; import sys; print(Path(sys.argv[1]).resolve().parent.parent)' "$0")
export ELAN_TOOLCHAIN="$(cat "$HERE/lean-toolchain")"
D="$1"; [ -n "$D" ] || { echo "usage: controls.sh <shadow build folder>"; exit 2; }
G=$D/controls; rm -rf $G; mkdir -p $G; fail=0
reader() { sh "$HERE/tools/check.sh" --reader; }
cmdof() { sed -n '/^open Lean Elab Command.* in$/,$p' "$HERE/$1"; }
lawcmd() { reader; cmdof lawcheck.lean; }
for c in "$HERE"/controls/*.lean; do
  b=$(basename $c .lean); want=$(sed -n 's/^-- REFUSED BY: //p' "$c"); laws=$(sed -n 's/^-- LAWS: //p' "$c")
  [ -n "$want" ] || { echo "  FAIL: $b has no line REFUSED BY"; fail=1; }
  cp "$c" $G/$b.control.lean
  sed -e '/-- WRONG$/d' -e 's/^\( *\)-- RIGHT: /\1/' "$c" > $G/$b.twin.lean
  for v in control twin; do
    case $b in lawcheck_*) lawcmd >> $G/$b.$v.lean;; axioms_*) { lawcmd; cmdof axioms.lean; } >> $G/$b.$v.lean;; esac
    ROSETTA_LAWS="$laws" lake -d "$D" env lean $G/$b.$v.lean > $G/$b.$v.out.txt 2>&1
    echo $? > $G/$b.$v.rc
  done
  rc=$(cat $G/$b.control.rc); rt=$(cat $G/$b.twin.rc)
  if [ $rc -ne 0 ] && grep -qF "$want" $G/$b.control.out.txt; then echo "control $b: refused (exit $rc) by: $want"
  else echo "  FAIL: control $b (exit $rc) is not refused by: $want"; fail=1; fi
  case $b in axioms_*) if grep -q "error: law check" $G/$b.control.out.txt; then echo "  FAIL: the law check stops on $b"; fail=1; else echo "  the law check on $b: $(grep -c 'error: law check' $G/$b.control.out.txt) clauses stop on it"; fi;; esac
  if [ $rt -eq 0 ]; then echo "  twin of $b: passes (exit 0)"; else echo "  FAIL: the twin of $b does not pass (exit $rt)"; fail=1; fi
done
# a module of this script, compiled beside the framework: $1 folder, $2 module (as a path, no .lean)
module() { lake -d "$D" env sh -c "LEAN_PATH=\"\$LEAN_PATH:$1\" lean -R $1 -o $1/$2.olean $1/$2.lean"; }
# a file run with a folder of compiled modules on the search path: $1 folder, $2 file
withpath() { lake -d "$D" env sh -c "LEAN_PATH=\"\$LEAN_PATH:$1\" lean $2"; }
# CONTROL: the law check (`lawcheck.lean`), clause FORMS | forms a package writes by the tactic `constructor` in a second module, `Other.Made`, whose name is outside the names of the package's modules | law check FORMS: a constant read names the constructor of Rosetta.Forms
M=$G/module; mkdir -p $M/control/Other $M/twin/Other
printf 'import Rosetta\ninductive Other.W | a | b\ndef Other.forms : Rosetta.Forms Other.W Empty := by\n  constructor\n  case form => exact fun _ => .eq (.ref .b) (.mul (.num .flip) (.num .flip))\n  case budgetWord => exact .a\n  case formsAreForms => intro k; rfl\n' > $M/control/Other/Made.lean
printf 'import Rosetta\ninductive Other.W | a | b\ndef Other.forms : Rosetta.Forms Other.W Empty := Rosetta.Built.forms { words := [.a, .b], obj := fun _ => .budget, budgetWord := .a }\n' > $M/twin/Other/Made.lean
{ printf 'import Lean.Elab.Command\nimport Other.Made\ndef Ctl.script : Rosetta.Script Other.forms :=\n  { name := "c", symbol := fun _ => "a made-up word", slot := nofun, says := fun _ => .produced }\ntheorem Ctl.stone : Rosetta.RosettaStone Ctl.script 3 5 := {}\n'; lawcmd; } > $M/main.lean
for v in control twin; do
  module $M/$v Other/Made > $M/$v.module.out.txt 2>&1 || { echo "  FAIL: the module Other.Made ($v) does not compile"; fail=1; }
  ROSETTA_LAWS="" withpath $M/$v $M/main.lean > $M/$v.out.txt 2>&1; echo $? > $M/$v.rc
done
want='law check FORMS: a constant read names the constructor of Rosetta.Forms'
rc=$(cat $M/control.rc); rt=$(cat $M/twin.rc)
if [ $rc -ne 0 ] && grep -qF "$want" $M/control.out.txt; then echo "control module_outside_the_package: refused (exit $rc) by: $want"
else echo "  FAIL: control module_outside_the_package (exit $rc) is not refused by: $want"; fail=1; fi
if [ $rt -eq 0 ] && grep -q "modules: Other.Made$" $M/twin.out.txt; then echo "  twin of module_outside_the_package: passes (exit 0), the module read"; else echo "  FAIL: the twin of module_outside_the_package (exit $rt)"; fail=1; fi
# CONTROL: the axiom audit (`axioms.lean`) | a theorem proved by `sorry` in a compiled module of the package, `Other.Claim` (the root module given), that imports no module of the framework | AXIOM Other.claim: [sorryAx]
A=$G/axioms_module; mkdir -p $A/control/Other $A/twin/Other
echo 'theorem Other.claim : (2 : Nat) + 2 = 5 := sorry' > $A/control/Other/Claim.lean
echo 'theorem Other.claim : (2 : Nat) + 2 = 4 := rfl' > $A/twin/Other/Claim.lean
{ printf 'import Lean.Elab.Command\nimport Other.Claim\n'; reader; cmdof axioms.lean; } > $A/main.lean
for v in control twin; do
  module $A/$v Other/Claim > $A/$v.module.out.txt 2>&1 || { echo "  FAIL: the module Other.Claim ($v) does not compile"; fail=1; }
  ROSETTA_ROOT=Other.Claim withpath $A/$v $A/main.lean > $A/$v.out.txt 2>&1; echo $? > $A/$v.rc
done
want='AXIOM Other.claim: [sorryAx]'
rc=$(cat $A/control.rc); rt=$(cat $A/twin.rc)
if [ $rc -ne 0 ] && grep -qF "$want" $A/control.out.txt; then echo "control axioms_module: refused (exit $rc) by: $want"
else echo "  FAIL: control axioms_module (exit $rc) is not refused by: $want"; fail=1; fi
if [ $rt -eq 0 ] && grep -qF "modules read: 1: [Other.Claim]" $A/twin.out.txt; then echo "  twin of axioms_module: passes (exit 0), the module read"; else echo "  FAIL: the twin of axioms_module (exit $rt)"; fail=1; fi
# CONTROL: the level scan (`tools/level_scan.py`, `levelscan.lean`) | a compiled module of sixteen statements: a variable beside its successor spelled `t + 1`, `1 + t`, `t.succ`, `Nat.succ t`, `t+1`, `succ t`, beside `t + 2`, its double `2 * t` and its predecessor `t - 1`; in a private theorem, a protected one, one in a namespace, a structure's field, a signature past a default value, a match on `n+1`; and an `example`, which it does not read | level scan: NOT REVIEWED, for each of the fifteen it reads (sixteen declarations listed in all, the field's structure among them; no line for the example)
L=$G/levelscan; mkdir -p $L/control/Ctl $L/twin/Ctl
cat > $L/control/Ctl/Law.lean <<'Y'
theorem plus (P : Nat → Prop) (t : Nat) (step : P t → P (t + 1)) : P t → P (t + 1) := step
theorem onePlus (P : Nat → Prop) (t : Nat) (step : P t → P (1 + t)) : P t → P (1 + t) := step
theorem dotSucc (P : Nat → Prop) (t : Nat) (step : P t → P t.succ) : P t → P t.succ := step
theorem natSucc (P : Nat → Prop) (t : Nat) (step : P t → P (Nat.succ t)) : P t → P (Nat.succ t) := step
theorem tight (P : Nat → Prop) (t : Nat) (step : P t → P (t+1)) : P t → P (t+1) := step
open Nat in
theorem opened (P : Nat → Prop) (t : Nat) (step : P t → P (succ t)) : P t → P (succ t) := step
private theorem hidden (P : Nat → Prop) (t : Nat) (step : P t → P (t + 1)) : P t → P (t + 1) := step
protected theorem Kept.guarded (P : Nat → Prop) (t : Nat) (step : P t → P (t + 1)) : P t → P (t + 1) := step
namespace Deep
  theorem indented (P : Nat → Prop) (t : Nat) (step : P t → P (t + 1)) : P t → P (t + 1) := step
end Deep
example (P : Nat → Prop) (t : Nat) (step : P t → P (t + 1)) : P t → P (t + 1) := step
structure Held (P : Nat → Prop) : Prop where
  field : ∀ t : Nat, P t → P (t + 1)
theorem defaulted (P : Nat → Prop) (t : Nat) (k : Nat := 0) (step : P t → P (t + 1)) : P t → P (t + 1) := step
def matched : Nat → Nat
  | 0 => 0
  | n+1 => matched n
theorem plusTwo (P : Nat → Prop) (t : Nat) (step : P t → P (t + 2)) : P t → P (t + 2) := step
theorem doubled (P : Nat → Prop) (t : Nat) (step : P t → P (2 * t)) : P t → P (2 * t) := step
theorem less (P : Nat → Prop) (t : Nat) (step : P t → P (t - 1)) : P t → P (t - 1) := step
Y
echo 'theorem same (P : Nat → Prop) (t : Nat) (h : P t) : P t := h' > $L/twin/Ctl/Law.lean
for v in control twin; do
  echo 'import Ctl.Law' > $L/$v/Ctl.lean
  module $L/$v Ctl/Law > $L/$v.module.out.txt 2>&1 || { echo "  FAIL: the module Ctl.Law ($v) does not compile"; fail=1; }
  module $L/$v Ctl >> $L/$v.module.out.txt 2>&1 || { echo "  FAIL: the module Ctl ($v) does not compile"; fail=1; }
  python3 "$HERE/tools/level_scan.py" $L/$v --locked --shadow "$D" --path $L/$v > $L/$v.out.txt 2>&1; echo $? > $L/$v.rc
done
rc=$(cat $L/control.rc); rt=$(cat $L/twin.rc)
ok=1; for n in plus onePlus dotSucc natSucc tight opened hidden Kept.guarded Deep.indented Held Held.field defaulted matched plusTwo doubled less; do grep -qF "level scan: NOT REVIEWED: Law:$n (" $L/control.out.txt || ok=0; done
if [ $rc -eq 1 ] && [ $ok -eq 1 ] && [ "$(grep -c 'NOT REVIEWED' $L/control.out.txt)" = 16 ] && [ "$(grep -c 'example' $L/control.out.txt)" = 0 ]; then echo "control level_scan_spellings: refused (exit $rc): $(grep -c 'NOT REVIEWED' $L/control.out.txt) declarations listed, not reviewed; lines of the output that name the example: $(grep -c 'example' $L/control.out.txt)"
else echo "  FAIL: control level_scan_spellings (exit $rc)"; fail=1; fi
if [ $rt -eq 0 ] && grep -qF "0 candidates" $L/twin.out.txt; then echo "  twin of level_scan_spellings: passes (exit 0)"; else echo "  FAIL: the twin of level_scan_spellings (exit $rt)"; fail=1; fi
# CONTROL: the level scan (`tools/level_scan.py`, `levelscan.lean`) | a compiled module of four recursions (a proof by the tactic `induction`, a proof by `Nat.rec`, a recursion on a list, a recursion on `n / 2`), with seven statements the scan does not read (`t + one` with `one` a definition, `Nat.succ (id t)`, `t + u`, `t / 2`, `2 ^ t`, `t <<< 1`, a statement over `List.range fuel`) and a module `Ctl.Foundation.Walk` that states `t + 1` | level scan: NOT REVIEWED, for each of the four recursions (four declarations listed; no line for the seven statements or for the module under Foundation)
V=$G/levelrec; mkdir -p $V/control/Ctl/Foundation $V/twin/Ctl/Foundation
cat > $V/twin/Ctl/Law.lean <<'Y'
def one : Nat := 1
theorem viaDef (P : Nat → Prop) (t : Nat) (step : P t → P (t + one)) : P t → P (t + one) := step
theorem viaId (P : Nat → Prop) (t : Nat) (step : P t → P (Nat.succ (id t))) : P t → P (Nat.succ (id t)) := step
theorem twoBudgets (P : Nat → Prop) (t u : Nat) (step : P t → P (t + u)) : P t → P (t + u) := step
theorem halfBudget (P : Nat → Prop) (t : Nat) (step : P (t / 2) → P t) : P (t / 2) → P t := step
theorem powBudget (P : Nat → Prop) (t : Nat) (step : P t → P (2 ^ t)) : P t → P (2 ^ t) := step
theorem shifted (P : Nat → Prop) (t : Nat) (step : P t → P (t <<< 1)) : P t → P (t <<< 1) := step
theorem depth (fuel : Nat) : (List.range fuel).length = fuel := List.length_range
Y
{ cat $V/twin/Ctl/Law.lean; cat <<'Y'
theorem byInduction (t : Nat) : True := by
  induction t with
  | zero => trivial
  | succ n ih => exact ih
theorem byRec (P : Nat → Prop) (h : ∀ n, P n) (t : Nat) : P t := Nat.rec (motive := P) (h 0) (fun n _ => h (Nat.add n one)) t
def total : List Nat → Nat
  | [] => 0
  | x :: xs => x + total xs
def halve (n : Nat) : Nat := if h : n < 2 then 0 else halve (n / 2)
decreasing_by omega
Y
} > $V/control/Ctl/Law.lean
for v in control twin; do
  echo 'theorem Walk.plus (P : Nat → Prop) (t : Nat) (step : P t → P (t + 1)) : P t → P (t + 1) := step' > $V/$v/Ctl/Foundation/Walk.lean
  printf 'import Ctl.Law\nimport Ctl.Foundation.Walk\n' > $V/$v/Ctl.lean
  for m in Ctl/Law Ctl/Foundation/Walk Ctl; do module $V/$v $m >> $V/$v.module.out.txt 2>&1 || { echo "  FAIL: the module $m ($v) does not compile"; fail=1; }; done
  python3 "$HERE/tools/level_scan.py" $V/$v --locked --shadow "$D" --path $V/$v > $V/$v.out.txt 2>&1; echo $? > $V/$v.rc
done
rc=$(cat $V/control.rc); rt=$(cat $V/twin.rc)
ok=1; for n in byInduction byRec total halve; do grep -qF "level scan: NOT REVIEWED: Law:$n (" $V/control.out.txt || ok=0; done
none=0; for n in one viaDef viaId twoBudgets halfBudget powBudget shifted depth Walk.plus; do none=$((none + $(grep -c "NOT REVIEWED: [A-Za-z/]*:$n " $V/control.out.txt))); done
if [ $rc -eq 1 ] && [ $ok -eq 1 ] && [ "$(grep -c 'NOT REVIEWED' $V/control.out.txt)" = 4 ] && [ $none -eq 0 ]; then echo "control level_scan_recursions: refused (exit $rc): $(grep -c 'NOT REVIEWED' $V/control.out.txt) declarations listed, not reviewed (byInduction, byRec, total, halve); lines that list one of viaDef, viaId, twoBudgets, halfBudget, powBudget, shifted, depth, Walk.plus: $none"
else echo "  FAIL: control level_scan_recursions (exit $rc)"; fail=1; fi
if [ $rt -eq 0 ] && grep -qF "0 candidates" $V/twin.out.txt; then echo "  twin of level_scan_recursions: passes (exit 0): the seven statements and the module under Foundation, 0 candidates"; else echo "  FAIL: the twin of level_scan_recursions (exit $rt)"; fail=1; fi
# CONTROL: the documents' lists (`tools/doc_lists.py --conformance`) | a build log whose line `conformance reads:` gives the contract `binaryTreeDepth_ofCost` to the member `iidEventsTotal` | doc lists: the members' contracts are not as the conformance check read them
C=$G/conformance_reads; mkdir -p $C
grep "conformance reads:" $D/build.log | head -1 | sed 's/.*conformance reads:/conformance reads:/' > $C/twin.log
sed -e 's/binaryTreeDepth: binaryTreeDepth_spec, binaryTreeDepth_ofCost/binaryTreeDepth: binaryTreeDepth_spec/' -e 's/iidEventsTotal: iidEventsTotal/iidEventsTotal: iidEventsTotal, binaryTreeDepth_ofCost/' $C/twin.log > $C/control.log
python3 "$HERE/tools/doc_lists.py" "$HERE" --conformance $C/control.log > $C/control.out.txt 2>&1; rc=$?
python3 "$HERE/tools/doc_lists.py" "$HERE" --conformance $C/twin.log > $C/twin.out.txt 2>&1; rt=$?
want='doc lists: the members'"'"' contracts are not as the conformance check read them'
if [ $rc -ne 0 ] && grep -qF "$want" $C/control.out.txt; then echo "control conformance_reads: refused (exit $rc) by: $want"
else echo "  FAIL: control conformance_reads (exit $rc) is not refused by: $want"; fail=1; fi
if [ $rt -eq 0 ]; then echo "  twin of conformance_reads: passes (exit 0)"; else echo "  FAIL: the twin of conformance_reads (exit $rt)"; fail=1; fi
# the member-use check, both ways, on a package of one law that draws `binaryTreeDepth` and `dimensions`
# CONTROL: the member-use check (`tools/member_use.py`) | a law's entry of `MEMBERUSE.json` that lists a member the law leaves out | does not draw Source.Member.noShorterCode
# CONTROL: the member-use check (`tools/member_use.py`) | a law that draws a member its entry of `MEMBERUSE.json` leaves out | draws Source.Member.dimensions, which its entry does not list
P=$G/memberuse; mkdir -p $P/Ctl
echo 'import Ctl.Law' > $P/Ctl.lean
printf 'def law : Source.Law where\n  members := [.binaryTreeDepth, .dimensions]\n' > $P/Ctl/Law.lean
mu() { # $1 name, $2 the list, $3 the exit wanted, $4 the words wanted
  echo "{\"Law:law\": $2}" > $P/MEMBERUSE.json
  python3 "$HERE/tools/member_use.py" $P "$HERE" > $G/memberuse_$1.out.txt 2>&1; rc=$?
  if [ $rc -eq $3 ] && grep -qF "$4" $G/memberuse_$1.out.txt; then echo "member use $1: exit $rc: $(head -1 $G/memberuse_$1.out.txt)"
  else echo "  FAIL: member use $1: exit $rc"; fail=1; fi
}
mu listed_not_drawn '["binaryTreeDepth", "dimensions", "noShorterCode"]' 1 'does not draw Source.Member.noShorterCode'
mu drawn_not_listed '["binaryTreeDepth"]' 1 'draws Source.Member.dimensions, which its entry does not list'
mu twin '["binaryTreeDepth", "dimensions"]' 0 '1 declarations listed, 0 not passing'
[ $fail -eq 0 ] && echo "controls: all refused, all twins pass" || echo "CONTROLS FAILED"
exit $fail
