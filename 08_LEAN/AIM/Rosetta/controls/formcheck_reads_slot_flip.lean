import Lean.Elab.Command
import Rosetta
/-! A control of the gate. `tools/controls.sh` runs this file and its twin (the lines marked WRONG
removed, the lines marked RIGHT restored); `tools/doc_lists.py` writes its row of `PLAYBOOK.md`
(the block `controls`) from the lines CHECK, LINE and REFUSED BY below. -/
-- CHECK: the form check (`Rosetta/FormCheck.lean::formCheck`), clause READS
-- LINE: a term's form with the cost's slot bare, the flip it is read at gone: `a = folds costOf`
-- REFUSED BY: form check READS: the right side of the form of Ctl.T.a reads the right side of no contract of the name a in Ctl.I
namespace Ctl
structure I where
  a : Nat → Nat
  a_cost : ∀ (y : Nat) (c : Nat → Nat), c (2 ^ y) = a (2 ^ y) * c 2
inductive M | a
inductive T | a
inductive S | costOf
open Rosetta.Tex in
def form : T → Rosetta.Tex T S
  | .a => eq (ref .a) (mul (num .folds) (var .costOf)) -- WRONG
  -- RIGHT: | .a => eq (ref .a) (mul (num .folds) (call .costOf (num .flip)))
end Ctl
open Rosetta in
run_cmd formCheck ``Ctl.form ``Ctl.I ``Ctl.M [(``Ctl.S.costOf, .anonymous)] ``Ctl.I.a
