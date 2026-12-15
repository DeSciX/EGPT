import Rosetta.Foundation.RingNormal

/-!
# The board

A board is a list of boxes, each a weight and a reading of the weight's units. Against a total
reading `B`, what a box's reading leaves of `B` is its other reading; the covariance of the two
readings over the board is minus the variance of the one, exactly, cleared of denominators (`covariance_is_minus_variance`). For a list of counts `ofRow` uses each count
as the weight and its index as the reading. `units_ofRow` transports the list sum into the ring.
Declares: `units`, `factors`, `factorsSq`, `classes`, `factorsClasses`, `classes_eq`,
`factorsClasses_eq`, `covariance_is_minus_variance`, `ofRow`, `units_ofRow`.
-/

namespace Rosetta
namespace Board

variable {R : Type} [CommRing R]

/-- total weight (the number of units) -/
def units : List (R × R) → R
  | [] => 0
  | (w, _) :: L => w + units L
/-- the boxes' readings, added over the units -/
def factors : List (R × R) → R
  | [] => 0
  | (w, q) :: L => w * q + factors L
/-- the boxes' readings squared, added over the units -/
def factorsSq : List (R × R) → R
  | [] => 0
  | (w, q) :: L => w * q * q + factorsSq L
/-- what each box's reading leaves of the total reading `B`, added over the units -/
def classes (B : R) : List (R × R) → R
  | [] => 0
  | (w, q) :: L => w * (B - q) + classes B L
/-- a box's reading times what it leaves of `B`, added over the units -/
def factorsClasses (B : R) : List (R × R) → R
  | [] => 0
  | (w, q) :: L => w * q * (B - q) + factorsClasses B L

/-- what the readings leave is the total reading over the units, less the readings -/
theorem classes_eq (B : R) : ∀ L : List (R × R), classes B L = B * units L - factors L
  | [] => by
      show (0 : R) = B * 0 - 0
      exact Rosetta.Ring.RExpr.eq_of_normR ([(B)] : List (R)) (Rosetta.Ring.RExpr.num 0) (Rosetta.Ring.RExpr.sub (Rosetta.Ring.RExpr.mul (Rosetta.Ring.RExpr.leaf 0) (Rosetta.Ring.RExpr.num 0)) (Rosetta.Ring.RExpr.num 0)) (by decide +kernel)
  | (w, q) :: L => by
      show w * (B - q) + classes B L = B * (w + units L) - (w * q + factors L)
      rw [classes_eq B L]
      exact Rosetta.Ring.RExpr.eq_of_normR ([(w), (B), (q), (units L), (factors L)] : List (R)) (Rosetta.Ring.RExpr.add (Rosetta.Ring.RExpr.mul (Rosetta.Ring.RExpr.leaf 0) (Rosetta.Ring.RExpr.sub (Rosetta.Ring.RExpr.leaf 1) (Rosetta.Ring.RExpr.leaf 2))) (Rosetta.Ring.RExpr.sub (Rosetta.Ring.RExpr.mul (Rosetta.Ring.RExpr.leaf 1) (Rosetta.Ring.RExpr.leaf 3)) (Rosetta.Ring.RExpr.leaf 4))) (Rosetta.Ring.RExpr.sub (Rosetta.Ring.RExpr.mul (Rosetta.Ring.RExpr.leaf 1) (Rosetta.Ring.RExpr.add (Rosetta.Ring.RExpr.leaf 0) (Rosetta.Ring.RExpr.leaf 3))) (Rosetta.Ring.RExpr.add (Rosetta.Ring.RExpr.mul (Rosetta.Ring.RExpr.leaf 0) (Rosetta.Ring.RExpr.leaf 2)) (Rosetta.Ring.RExpr.leaf 4))) (by decide +kernel)

/-- the product of the two readings is the total reading times the one, less the one squared -/
theorem factorsClasses_eq (B : R) : ∀ L : List (R × R),
    factorsClasses B L = B * factors L - factorsSq L
  | [] => by
      show (0 : R) = B * 0 - 0
      exact Rosetta.Ring.RExpr.eq_of_normR ([(B)] : List (R)) (Rosetta.Ring.RExpr.num 0) (Rosetta.Ring.RExpr.sub (Rosetta.Ring.RExpr.mul (Rosetta.Ring.RExpr.leaf 0) (Rosetta.Ring.RExpr.num 0)) (Rosetta.Ring.RExpr.num 0)) (by decide +kernel)
  | (w, q) :: L => by
      show w * q * (B - q) + factorsClasses B L = B * (w * q + factors L) - (w * q * q + factorsSq L)
      rw [factorsClasses_eq B L]
      exact Rosetta.Ring.RExpr.eq_of_normR ([(w), (q), (B), (factors L), (factorsSq L)] : List (R)) (Rosetta.Ring.RExpr.add (Rosetta.Ring.RExpr.mul (Rosetta.Ring.RExpr.mul (Rosetta.Ring.RExpr.leaf 0) (Rosetta.Ring.RExpr.leaf 1)) (Rosetta.Ring.RExpr.sub (Rosetta.Ring.RExpr.leaf 2) (Rosetta.Ring.RExpr.leaf 1))) (Rosetta.Ring.RExpr.sub (Rosetta.Ring.RExpr.mul (Rosetta.Ring.RExpr.leaf 2) (Rosetta.Ring.RExpr.leaf 3)) (Rosetta.Ring.RExpr.leaf 4))) (Rosetta.Ring.RExpr.sub (Rosetta.Ring.RExpr.mul (Rosetta.Ring.RExpr.leaf 2) (Rosetta.Ring.RExpr.add (Rosetta.Ring.RExpr.mul (Rosetta.Ring.RExpr.leaf 0) (Rosetta.Ring.RExpr.leaf 1)) (Rosetta.Ring.RExpr.leaf 3))) (Rosetta.Ring.RExpr.add (Rosetta.Ring.RExpr.mul (Rosetta.Ring.RExpr.mul (Rosetta.Ring.RExpr.leaf 0) (Rosetta.Ring.RExpr.leaf 1)) (Rosetta.Ring.RExpr.leaf 1)) (Rosetta.Ring.RExpr.leaf 4))) (by decide +kernel)

/-- **THE COVARIANCE OF THE TWO READINGS IS MINUS THE VARIANCE OF THE ONE**, cleared of
denominators, on every board and for every total reading `B` -/
theorem covariance_is_minus_variance (B : R) (L : List (R × R)) :
    units L * factorsClasses B L - factors L * classes B L
      = -(units L * factorsSq L - factors L * factors L) := by
  rw [factorsClasses_eq, classes_eq]
  exact Rosetta.Ring.RExpr.eq_of_normR ([(units L), (B), (factors L), (factorsSq L)] : List (R)) (Rosetta.Ring.RExpr.sub (Rosetta.Ring.RExpr.mul (Rosetta.Ring.RExpr.leaf 0) (Rosetta.Ring.RExpr.sub (Rosetta.Ring.RExpr.mul (Rosetta.Ring.RExpr.leaf 1) (Rosetta.Ring.RExpr.leaf 2)) (Rosetta.Ring.RExpr.leaf 3))) (Rosetta.Ring.RExpr.mul (Rosetta.Ring.RExpr.leaf 2) (Rosetta.Ring.RExpr.sub (Rosetta.Ring.RExpr.mul (Rosetta.Ring.RExpr.leaf 1) (Rosetta.Ring.RExpr.leaf 0)) (Rosetta.Ring.RExpr.leaf 2)))) (Rosetta.Ring.RExpr.neg (Rosetta.Ring.RExpr.sub (Rosetta.Ring.RExpr.mul (Rosetta.Ring.RExpr.leaf 0) (Rosetta.Ring.RExpr.leaf 3)) (Rosetta.Ring.RExpr.mul (Rosetta.Ring.RExpr.leaf 2) (Rosetta.Ring.RExpr.leaf 2)))) (by decide +kernel)

/-- A row gives the weight, its zero-based position gives the reading.
Equal weights in different positions retain distinct indices before casting. -/
def ofRow (R : Type) [CommRing R] (row : List ℕ) : List (R × R) :=
  row.zipIdx.map fun p => ((p.1 : R), (p.2 : R))

/-- Indexing the row preserves its sum, read in the same ring as the board. -/
theorem units_ofRow (row : List ℕ) : units (ofRow R row) = (row.sum : R) := by
  suffices ∀ i : ℕ, units (row.zipIdx i |>.map fun p => ((p.1 : R), (p.2 : R))) =
      (row.sum : R) from this 0
  induction row with
  | nil => intro i; rfl
  | cons n ns ih =>
    intro i
    rw [List.zipIdx_cons, List.map_cons, units, ih, List.sum_cons]
    exact (ofNat_add n ns.sum).symm

end Board
end Rosetta
