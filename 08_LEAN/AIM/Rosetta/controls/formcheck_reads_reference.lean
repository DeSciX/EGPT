import Lean.Elab.Command
import Rosetta
/-! A control of the gate. `tools/controls.sh` runs this file and its twin (the lines marked WRONG
removed, the lines marked RIGHT restored); `tools/doc_lists.py` writes its row of `PLAYBOOK.md`
(the block `controls`) from the lines CHECK, LINE and REFUSED BY below. -/
-- CHECK: the form check (`Rosetta/FormCheck.lean::formCheck`), clause READS
-- LINE: a term's form that refers to another word, where the contract writes that word at another total
-- REFUSED BY: form check READS: the right side of the form of Ctl.T.d reads the right side of no contract of the name d in Ctl.I
namespace Ctl
structure I where
  a : Nat → Nat
  d : Nat → Nat
  a_spec : ∀ y : Nat, a (2 ^ y) = 2 ^ y
  d_spec : ∀ y : Nat, d (2 ^ y) = a (2 ^ (y + y)) -- WRONG
  -- RIGHT: d_spec : ∀ y : Nat, d (2 ^ y) = a (2 ^ y)
inductive M | a | d
inductive T | a | d
open Rosetta.Tex in
def form : T → Rosetta.Tex T Empty
  | .a => eq (ref .a) (pow (num .flip) (num .folds))
  | .d => eq (ref .d) (ref .a)
end Ctl
open Rosetta in
run_cmd formCheck ``Ctl.form ``Ctl.I ``Ctl.M [] ``Ctl.I.a
