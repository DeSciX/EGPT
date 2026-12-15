import Rosetta
-- CHECK: the Lean type checker on Rosetta/Interface.lean::Source.Interface.primeFactorsPerClass_units
-- LINE: read the sum from another budget
-- REFUSED BY: Application type mismatch
open Rosetta Rosetta.Board
example (I : Source.Interface) (y : ℕ) (R : Type) [CommRing R] :
    units (ofRow R (I.primeFactorsPerClass (2 ^ y))) = ((2 ^ y : ℕ) : R) := by
  rw [units_ofRow]
  exact congrArg (fun n : ℕ => (n : R)) (I.primeFactorsPerClass_units (y+1)) -- WRONG
  -- RIGHT: exact congrArg (fun n : ℕ => (n : R)) (I.primeFactorsPerClass_units y)
