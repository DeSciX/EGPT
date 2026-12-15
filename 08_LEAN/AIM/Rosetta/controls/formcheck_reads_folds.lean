import Lean.Elab.Command
import Rosetta
/-! A control of the gate. `tools/controls.sh` runs this file and its twin (the lines marked WRONG
removed, the lines marked RIGHT restored); `tools/doc_lists.py` writes its row of `PLAYBOOK.md`
(the block `controls`) from the lines CHECK, LINE and REFUSED BY below. -/
-- CHECK: the form check (`Rosetta/FormCheck.lean::formCheck`), clause READS
-- LINE: a term's form that says the term is the folds, where no contract of the term's name writes that
-- REFUSED BY: form check READS: the right side of the form of Ctl.T.a reads the right side of no contract of the name a in Ctl.I
namespace Ctl
structure I where
  a : Nat → Nat
  a_spec : ∀ y : Nat, a (2 ^ y) = 2 ^ y -- WRONG
  -- RIGHT: a_spec : ∀ y : Nat, a (2 ^ y) = y
inductive M | a
inductive T | a
open Rosetta.Tex in
def form : T → Rosetta.Tex T Empty
  | .a => eq (ref .a) (num .folds)
end Ctl
open Rosetta in
run_cmd formCheck ``Ctl.form ``Ctl.I ``Ctl.M [] ``Ctl.I.a
