import Lean.Elab.Command
import Rosetta
/-! A control of the gate. `tools/controls.sh` runs this file and its twin (the lines marked WRONG
removed, the lines marked RIGHT restored); `tools/doc_lists.py` writes its row of `PLAYBOOK.md`
(the block `controls`) from the lines CHECK, LINE and REFUSED BY below. -/
-- CHECK: the form check (`Rosetta/FormCheck.lean::formCheck`), clause READS
-- LINE: a term's form that sets a slot the table gives no constant, bare, where the derived definition has the total: `d = sumOver(a(costOf))`
-- REFUSED BY: form check READS: the right side of the form of Ctl.T.d does not read the body of the derived definition Ctl.I.d
namespace Ctl
structure I where
  a : Nat → List Nat
  a_spec : ∀ y : Nat, (a (2 ^ y)).length = 2 ^ y
def I.d (i : I) (n : Nat) : Nat := (i.a n).sum
inductive M | a
inductive T | a | d
inductive S | sumOver | a | costOf
open Rosetta.Tex in
def form : T → Rosetta.Tex T S
  | .a => eq (ref .a) (pow (num .flip) (num .folds))
  | .d => eq (ref .d) (call .sumOver (call .a (var .costOf))) -- WRONG
  -- RIGHT: | .d => eq (ref .d) (call .sumOver (var .a))
end Ctl
open Rosetta in
run_cmd formCheck ``Ctl.form ``Ctl.I ``Ctl.M [(``Ctl.S.sumOver, ``List.sum), (``Ctl.S.a, ``Ctl.I.a), (``Ctl.S.costOf, .anonymous)] ``Ctl.I.a
