import Lean.Elab.Command
import Rosetta
/-! A control of the gate. `tools/controls.sh` runs this file and its twin (the lines marked WRONG
removed, the lines marked RIGHT restored); `tools/doc_lists.py` writes its row of `PLAYBOOK.md`
(the block `controls`) from the lines CHECK, LINE and REFUSED BY below. -/
-- CHECK: the term check (`Rosetta/TermCheck.lean::termCheck`), clause NO NAME
-- LINE: a term of the stone with the name of no signature, member or derived definition of the interface
-- REFUSED BY: term check NO NAME: the term Ctl.T.z is the name of no signature, member or derived definition of Ctl.I
namespace Ctl
structure I where
  a : Nat → Nat
  b : ∀ y : Nat, y = y
def I.d (i : I) (n : Nat) : Nat := i.a n + i.a n
inductive M | b
inductive T | a | b | d | z -- WRONG
-- RIGHT: inductive T | a | b | d
end Ctl
open Rosetta in
run_cmd termCheck ``Ctl.T ``Ctl.I ``Ctl.M
