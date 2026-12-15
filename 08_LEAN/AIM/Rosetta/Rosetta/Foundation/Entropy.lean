import Rosetta.Foundation.RingNormal
import Rosetta.Foundation.Boxes

/-!
# The total's folds, and a cost that adds on products

The folds of a total of `2 ^ y` are read back by `Nat.log2`. A cost that adds when counts
multiply reads a power as the exponent's whole multiple of its reading of the base.
`multichooseRow_units` reads `Boxes.lean::rowTotal` at the folds of the total using
`multichooseRow_log2`.
Declares: `log2_squeeze`, `log2_two_pow'`, `multichooseRow_log2`, `cost_one_mon`, `cost_pow_mon`,
`cost_two_pow_log2`, `multichooseRow_units`.
-/

namespace Rosetta.Entropy

/-! ## The squeeze of `Nat.log2`: the count's own whole number of doublings -/

/-- `2 ^ (Nat.log2 m) ≤ m < 2 ^ (Nat.log2 m + 1)` for `m ≠ 0`. -/
theorem log2_squeeze {m : ℕ} (hm : m ≠ 0) :
    2 ^ Nat.log2 m ≤ m ∧ m < 2 ^ (Nat.log2 m + 1) :=
  ⟨Nat.log2_self_le hm, Nat.lt_log2_self⟩

/-- **THE ENTROPY BUDGET OF A TOTAL OF `2 ^ y` IS `y`**: read back by the squeeze, without the
choice axiom (core's own `Nat.log2_two_pow` uses it) -/
theorem log2_two_pow' (y : ℕ) : Nat.log2 (2 ^ y) = y := by
  have h := log2_squeeze (m := 2 ^ y) (Nat.ne_of_gt (Nat.pow_pos Nat.zero_lt_two))
  have up : ∀ a b : ℕ, a + 1 ≤ b → 2 ^ a < 2 ^ b := fun a b hab =>
    Nat.lt_of_lt_of_le (Nat.pow_lt_pow_succ (Nat.lt_succ_self 1))
      (Nat.pow_le_pow_right Nat.zero_lt_two hab)
  cases Nat.lt_trichotomy (Nat.log2 (2 ^ y)) y with
  | inl hlt => exact absurd h.2 (Nat.not_lt.2 (Nat.le_of_lt (up _ _ (Nat.succ_le_succ hlt)) |> fun _ =>
      Nat.pow_le_pow_right Nat.zero_lt_two hlt))
  | inr hr => cases hr with
    | inl heq => exact heq
    | inr hgt => exact absurd h.1 (Nat.not_le.2 (up _ _ hgt))

/-- the row of the multichoose, read at a total of `2 ^ y` by the total's `Nat.log2`, is the row
at `y` (`log2_two_pow'`) -/
theorem multichooseRow_log2 (y : ℕ) : multichooseRow (Nat.log2 (2 ^ y)) = multichooseRow y :=
  congrArg multichooseRow (log2_two_pow' y)

/-! ## A cost that adds on products, with values in sums that cancel -/

section CostMonoid
variable {M : Type} [AddCancelCommMonoid M]
  (c : ℕ+ → M) (add : ∀ a b, c (a * b) = c a + c b)
include add

/-- a cost that adds on products reads 1 as nothing -/
theorem cost_one_mon : c 1 = 0 := by
  have h := add 1 1
  rw [PNat.mul_one] at h
  have h2 : c 1 + c 1 = c 1 + 0 := by rw [add_zero]; exact h.symm
  exact add_left_cancel h2

/-- a cost that adds on products reads `n ^ k` as `k • c n` -/
theorem cost_pow_mon (n : ℕ+) : ∀ k : ℕ, c (n ^ k) = k • c n
  | 0 => by rw [PNat.pow_zero, cost_one_mon c add, zero_nsmul]
  | k + 1 => by rw [PNat.pow_succ, add, cost_pow_mon n k, succ_nsmul]

/-- a cost that adds on products reads a total of `2 ^ y` as its `Nat.log2` times its reading of
`2` (`cost_pow_mon`) -/
theorem cost_two_pow_log2 (y : ℕ) : c ((2 : ℕ+) ^ y) = Nat.log2 (2 ^ y) • c 2 := by
  rw [log2_two_pow' y]; exact cost_pow_mon c add 2 y

end CostMonoid

/-- Transport the natural total along the inherited row equality. -/
theorem multichooseRow_units (y : ℕ) :
    (multichooseRow (Nat.log2 (2 ^ y))).sum = 2 ^ y :=
  (congrArg List.sum (multichooseRow_log2 y)).trans (Boxes.rowTotal y)

end Rosetta.Entropy
