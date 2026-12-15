import Lean.Elab.Command
import Rosetta
/-! A control of the gate. `tools/controls.sh` runs this file and its twin (the lines marked WRONG
removed, the lines marked RIGHT restored); `tools/doc_lists.py` writes its row of `PLAYBOOK.md`
(the block `controls`) from the lines CHECK, LINE and REFUSED BY below. -/
-- CHECK: the form check (`Rosetta/FormCheck.lean::formCheck`), clause OWN REFERENCE
-- LINE: a term's form with the term itself on its right side
-- REFUSED BY: form check OWN REFERENCE: the right side of the form of the term Ctl.T.a refers to the term itself
namespace Ctl
structure I where
  a : Nat → Nat
  a_cost : ∀ (y : Nat) (c : Nat → Nat), c (2 ^ y) = a (2 ^ y) * c 2
inductive M | a
inductive T | a
inductive S | costOf
open Rosetta.Tex in
def form : T → Rosetta.Tex T S
  | .a => eq (ref .a) (mul (ref .a) (call .costOf (num .flip))) -- WRONG
  -- RIGHT: | .a => eq (ref .a) (mul (num .folds) (call .costOf (num .flip)))
end Ctl
open Rosetta in
run_cmd formCheck ``Ctl.form ``Ctl.I ``Ctl.M [(``Ctl.S.costOf, .anonymous)] ``Ctl.I.a
