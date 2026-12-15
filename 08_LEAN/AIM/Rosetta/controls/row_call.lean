import Lean.Elab.Command
import Rosetta
-- CHECK: Rosetta/RowCheck.lean::checkRowCall
-- LINE: composing repeated calls instead of returning one proof
-- REFUSED BY: row check CALL
open Rosetta Lean
theorem Ctl.reprove (y : Nat) : type_of% (Entropy.multichooseRow_units y) :=
  And.left (And.intro (Entropy.multichooseRow_units y) (Entropy.multichooseRow_units y)) -- WRONG
  -- RIGHT: Entropy.multichooseRow_units y
run_cmd do
  let some (.thmInfo th) := (← getEnv).find? ``Ctl.reprove | throwError "expected theorem"
  checkRowCall th.value
