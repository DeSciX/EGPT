import Lean.Elab.Command
import Rosetta
-- CHECK: Rosetta/RowCheck.lean::checkRowCall
-- LINE: the algebra is rebuilt from two calls to its owner
-- REFUSED BY: row check CALL
open Rosetta Lean
theorem Ctl.cov (R : Type) [CommRing R] (B : R) (L : List (R × R)) :
    type_of% (Board.covariance_is_minus_variance B L) :=
  And.left (And.intro (Board.covariance_is_minus_variance B L) (Board.covariance_is_minus_variance B L)) -- WRONG
  -- RIGHT: Board.covariance_is_minus_variance B L
run_cmd do
  let some (.thmInfo th) := (← getEnv).find? ``Ctl.cov | throwError "expected theorem"
  checkRowCall th.value
