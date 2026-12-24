-- EGPT — Electronic Graph Paper Theory
-- Copyright (C) 2026 Essam Abadir
-- Licensed under the DeSciX Community Source Code License (DCSL) v1.0.
-- See LICENSE and DeSciX_Community_License_v1.pdf in the repository root.
-- Provided WITHOUT ANY WARRANTY. See the DCSL for details.

module

public import InformationTheory.Transport.EntropyNumber.ChangeOfBase
public import LongWay.Source.Order
public import Mathlib.Data.Setoid.Basic

/-!
# Transport: the reader of a bit stream into ℝ is onto, and one-to-one up to equal value

The reader of a stream (`evaluate_binary_sequence`: the whole digits read as a signed whole number,
plus the fractional digits read as a number in `[0, 1]`) reaches every real number, and this file
says so with an explicit map back: `digitsOf x` is the stream whose sign and whole digits spell
`⌊x⌋` and whose fractional digits are `⌊2^(k+1) · fract x⌋ mod 2`. The reader reads it as `x`
(`read_digitsOf`).

This is a statement about the reader, a formatter from streams into ℝ: on the streams taken up to
equal value it is a bijection with ℝ (`entropyRealReadEquiv`, forward the reader, back
`digitsOf`). Two streams with one value are one class; the dual streams `0.0111…` and `0.1000…`
are such a pair. It is not a bijection of `EntropyReal` and not a second `EntropyReal ≃ ℝ`: the
hierarchy's bijection is `entropyRealEquivReal`.

Mathlib's reals are used; statements print `Classical.choice`. Not core.
-/

@[expose] public section

namespace InformationTheory

open Finset EntropyOrder

/-- THE DIGITS OF A REAL NUMBER, in the stream's layout: bit `0` the sign of the whole part, bit
`2(n+1)` whole digit `n`, bit `2n+1` fractional digit `n` -/
noncomputable def digitsOf (x : ℝ) : ℕ → Bool := fun i =>
  if i = 0 then decide (0 ≤ ⌊x⌋)
  else if i % 2 = 0 then decide (⌊x⌋.natAbs / 2 ^ (i / 2 - 1) % 2 = 1)
  else decide (⌊(2 : ℝ) ^ (i / 2 + 1) * Int.fract x⌋ % 2 = 1)

theorem digitsOf_sign (x : ℝ) : digitsOf x (2 * 0) = decide (0 ≤ ⌊x⌋) := rfl

theorem digitsOf_whole (x : ℝ) (n : ℕ) :
    digitsOf x (2 * (n + 1)) = decide (⌊x⌋.natAbs / 2 ^ n % 2 = 1) := by
  have h0 : 2 * (n + 1) ≠ 0 := by omega
  have h1 : 2 * (n + 1) % 2 = 0 := Nat.mul_mod_right 2 _
  have h2 : 2 * (n + 1) / 2 - 1 = n := by
    rw [Nat.mul_div_cancel_left _ (by norm_num)]; rfl
  unfold digitsOf
  rw [if_neg h0, if_pos h1, h2]

theorem digitsOf_frac (x : ℝ) (n : ℕ) :
    digitsOf x (2 * n + 1) = decide (⌊(2 : ℝ) ^ (n + 1) * Int.fract x⌋ % 2 = 1) := by
  have h0 : 2 * n + 1 ≠ 0 := by omega
  have h1 : ¬ (2 * n + 1) % 2 = 0 := by omega
  have h2 : (2 * n + 1) / 2 = n := by omega
  unfold digitsOf
  rw [if_neg h0, if_neg h1, h2]

/-- the whole digits of `digitsOf x` read as `⌊x⌋` -/
theorem wholeRead_digitsOf (x : ℝ) : wholeRead (digitsOf x) = ⌊x⌋ := by
  unfold wholeRead
  have hbit : ∀ k, (if digitsOf x (2 * (k + 1)) then (1 : ℤ) else 0)
      = ((⌊x⌋.natAbs / 2 ^ k % 2 : ℕ) : ℤ) := by
    intro k
    rw [digitsOf_whole]
    rcases Nat.mod_two_eq_zero_or_one (⌊x⌋.natAbs / 2 ^ k) with h | h <;> simp [h]
  have hzero : ∀ k ∉ range ⌊x⌋.natAbs,
      (if digitsOf x (2 * (k + 1)) then (1 : ℤ) else 0) * (2 ^ k : ℤ) = 0 := by
    intro k hk
    rw [Finset.mem_range, not_lt] at hk
    rw [hbit]
    have : ⌊x⌋.natAbs < 2 ^ k :=
      lt_of_lt_of_le Nat.lt_two_pow_self (Nat.pow_le_pow_right (by norm_num) hk)
    rw [Nat.div_eq_of_lt this]
    simp
  rw [tsum_eq_sum hzero]
  simp only [hbit]
  have hs : ((∑ k ∈ range ⌊x⌋.natAbs, (⌊x⌋.natAbs / 2 ^ k % 2) * 2 ^ k : ℕ) : ℤ)
      = (⌊x⌋.natAbs : ℤ) := by
    exact_mod_cast sum_bits_eq ⌊x⌋.natAbs ⌊x⌋.natAbs Nat.lt_two_pow_self
  have hs' : (∑ k ∈ range ⌊x⌋.natAbs, ((⌊x⌋.natAbs / 2 ^ k % 2 : ℕ) : ℤ) * (2 ^ k : ℤ))
      = (⌊x⌋.natAbs : ℤ) := by
    rw [← hs]; push_cast; rfl
  rw [hs', digitsOf_sign]
  by_cases h : 0 ≤ ⌊x⌋
  · rw [decide_eq_true h, if_pos rfl, one_mul]
    exact Int.natAbs_of_nonneg h
  · rw [decide_eq_false h, if_neg (by decide), neg_one_mul]
    have := Int.ofNat_natAbs_of_nonpos (le_of_not_ge h)
    omega

/-- the fractional digits of `digitsOf x` read as the fractional part of `x` -/
theorem fracRead_digitsOf (x : ℝ) : fracRead (digitsOf x) = Int.fract x := by
  unfold fracRead
  have hbit : ∀ k, (if digitsOf x (2 * k + 1) then (1 : ℝ) else 0)
      = ((⌊(2 : ℝ) ^ (k + 1) * Int.fract x⌋ % 2 : ℤ) : ℝ) := by
    intro k
    rw [digitsOf_frac]
    rcases Int.emod_two_eq_zero_or_one ⌊(2 : ℝ) ^ (k + 1) * Int.fract x⌋ with h | h <;> simp [h]
  simp only [hbit]
  exact (frac_digits_hasSum (Int.fract x) (Int.floor_fract x)).tsum_eq

/-- **THE READER READS THE DIGITS OF `x` AS `x`** -/
theorem read_digitsOf (x : ℝ) : evaluate_binary_sequence (digitsOf x) = x := by
  unfold evaluate_binary_sequence
  rw [wholeRead_digitsOf, fracRead_digitsOf]
  exact Int.floor_add_fract x

/-- the reader of a level-one bit stream -/
noncomputable def EntropyReal.readReal (x : EntropyReal) : ℝ := evaluate_binary_sequence (bits x)

/-- the stream of a real number: its digits, as a level-one object -/
noncomputable def EntropyReal.ofReal (r : ℝ) : EntropyReal := entropyRealEquivFunNat.symm (digitsOf r)

/-- the reader reads the stream of `r` as `r` -/
theorem EntropyReal.readReal_ofReal (r : ℝ) : (EntropyReal.ofReal r).readReal = r := by
  show evaluate_binary_sequence (entropyRealEquivFunNat (entropyRealEquivFunNat.symm (digitsOf r))) = r
  rw [Equiv.apply_symm_apply]
  exact read_digitsOf r

/-- **THE READER IS ONTO, AND ONE-TO-ONE UP TO EQUAL VALUE**: the streams taken up to equal value
are in bijection with ℝ by the reader, back the digits. A statement about the formatter, not the
hierarchy's `EntropyReal ≃ ℝ` (`entropyRealEquivReal`). -/
noncomputable def entropyRealReadEquiv : Quotient (Setoid.ker EntropyReal.readReal) ≃ ℝ :=
  Setoid.quotientKerEquivOfRightInverse EntropyReal.readReal EntropyReal.ofReal
    EntropyReal.readReal_ofReal

/-- the Equiv's forward direction is the reader -/
theorem entropyRealReadEquiv_mk (x : EntropyReal) :
    entropyRealReadEquiv (Quotient.mk'' x) = x.readReal := rfl

end InformationTheory
