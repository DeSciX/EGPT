import Lean.Elab.Command
import Rosetta
/-! A control of the gate. `tools/controls.sh` runs this file and its twin (the lines marked WRONG
removed, the lines marked RIGHT restored); `tools/doc_lists.py` writes its row of `PLAYBOOK.md`
(the block `controls`) from the lines CHECK, LINE and REFUSED BY below. -/
-- CHECK: the form check (`Rosetta/FormCheck.lean::formCheck`), clause BARE
-- LINE: a term's form that is the bare term, where the term's name has a contract that is an equation
-- REFUSED BY: form check BARE: the form of the term Ctl.T.a is the term itself, and the name a has an equation to read in Ctl.I
namespace Ctl
structure I where
  a : Nat → Nat
  a_cost : ∀ (y : Nat) (c : Nat → Nat), c (2 ^ y) = a (2 ^ y) * c 2
inductive M | a
inductive T | a
inductive S | costOf
open Rosetta.Tex in
def form : T → Rosetta.Tex T S
  | .a => ref .a -- WRONG
  -- RIGHT: | .a => eq (ref .a) (mul (num .folds) (call .costOf (num .flip)))
end Ctl
open Rosetta in
run_cmd formCheck ``Ctl.form ``Ctl.I ``Ctl.M [(``Ctl.S.costOf, .anonymous)] ``Ctl.I.a
