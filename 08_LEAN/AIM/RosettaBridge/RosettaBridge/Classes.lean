import Mathlib.Algebra.Ring.Defs
import Mathlib.Data.Nat.Cast.Basic
import Rosetta

/-!
# The conversions between Rosetta's operations and Mathlib's

The tie's proof (`CountAndLog.lean::countAndLogTie`) calls `commRing` and `nsmul_eq`; `commRing` is built on
`commSemiring`, and `nsmul_eq` is stated with `addCommMonoid`. They are: a commutative semiring
and a commutative ring of Mathlib as Rosetta's structure of the same name on the same type
(`commSemiring`, `commRing`), with its sums (`addCommMonoid`); Rosetta's whole multiple there is
Mathlib's (`nsmul_eq`).
-/

namespace RosettaBridge

variable (R : Type*)

/-- a commutative semiring of Mathlib is one of Rosetta's -/
@[reducible] def commSemiring [CommSemiring R] : Rosetta.CommSemiring R where
  toAdd := inferInstance
  toMul := inferInstance
  toNatPow := ⟨fun a n => a ^ n⟩
  ofNat := fun n => ⟨(n : R)⟩
  add_assoc := add_assoc
  add_comm := add_comm
  zero_add := fun a => by show ((0 : ℕ) : R) + a = a; simp
  mul_assoc := mul_assoc
  mul_comm := mul_comm
  one_mul := fun a => by show ((1 : ℕ) : R) * a = a; simp
  zero_mul := fun a => by show ((0 : ℕ) : R) * a = ((0 : ℕ) : R); simp
  left_distrib := mul_add
  ofNat_succ := fun n => by show ((n + 1 : ℕ) : R) = (n : R) + ((1 : ℕ) : R); push_cast; rfl
  pow_zero := fun a => by show a ^ 0 = ((1 : ℕ) : R); simp
  pow_succ := fun a n => pow_succ a n

/-- a commutative ring of Mathlib is one of Rosetta's -/
@[reducible] def commRing [CommRing R] : Rosetta.CommRing R :=
  { commSemiring R with
    toNeg := inferInstance
    toSub := inferInstance
    neg_add_cancel := fun a => by show -a + a = ((0 : ℕ) : R); simp
    sub_eq_add_neg := sub_eq_add_neg }

/-- the sums of a semiring of Mathlib, as Rosetta's sums with a zero -/
@[reducible] def addCommMonoid [CommSemiring R] : Rosetta.AddCommMonoid R :=
  letI := commSemiring R
  inferInstance

/-- Rosetta's whole multiple, in a semiring of Mathlib, is Mathlib's. It names no budget, and it
is proved on the multiple, as the operation is defined
(`Lean/AIM/Rosetta/Rosetta/Foundation/Ring.lean::nsmul`) -/
theorem nsmul_eq [CommSemiring R] (y : R) :
    ∀ n : ℕ, @Rosetta.nsmul R (addCommMonoid R) n y = n • y
  | 0 => by show ((0 : ℕ) : R) = 0 • y; simp
  | n + 1 => by
    show @Rosetta.nsmul R (addCommMonoid R) n y + y = (n + 1) • y
    rw [nsmul_eq y n, succ_nsmul]

end RosettaBridge
