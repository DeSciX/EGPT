import Rosetta
-- CHECK: the Lean type checker on Rosetta/Interface.lean::Source.Interface.primeClassAndFactorCovariance
-- LINE: read the budget at another total
-- REFUSED BY: Type mismatch
open Rosetta Rosetta.Board
example (I : Source.Interface) (N : Nat) (R : Type) [CommRing R] :
    let board := ofRow R (I.primeFactorsPerClass N)
    let B := (I.binaryTreeDepth (N+1) : R) -- WRONG
    -- RIGHT: let B := (I.binaryTreeDepth N : R)
    units board * factorsClasses B board - factors board * classes B board
      = -(units board * factorsSq board - factors board * factors board) :=
  I.primeClassAndFactorCovariance N R
