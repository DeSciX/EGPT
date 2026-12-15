import Lean.Elab.Command
import Rosetta
-- CHECK: Rosetta/RowCheck.lean::checkRowCall
-- LINE: an indirect proof inside an implementation auxiliary theorem
-- REFUSED BY: row check CALL
open Rosetta Lean
theorem Rosetta.Source.implementation.auxControl (y : Nat) : type_of% (Entropy.multichooseRow_units y) :=
  And.left (And.intro (Entropy.multichooseRow_units y) (Entropy.multichooseRow_units y)) -- WRONG
  -- RIGHT: Entropy.multichooseRow_units y
run_cmd checkRowCall (mkConst ``Rosetta.Source.implementation.auxControl)
