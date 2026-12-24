-- EGPT — Electronic Graph Paper Theory
-- Copyright (C) 2026 Essam Abadir
-- Licensed under the DeSciX Community Source Code License (DCSL) v1.0.
-- See LICENSE and DeSciX_Community_License_v1.pdf in the repository root.
-- Provided WITHOUT ANY WARRANTY. See the DCSL for details.

module

public import InformationTheory.EntropyNumber.ChangeOfBase
public import InformationTheory.Transport.EntropyNumber.Real

/-!
# Transport of `InformationTheory.EntropyNumber.ChangeOfBase`

This file holds the readings of `InformationTheory.EntropyNumber.ChangeOfBase` in Mathlib's reals: the declarations of that
file that depend on `Classical.choice`, moved here unchanged, beside `logb_C_seq_even`, which is free of choice. The core file is free of choice.

Seams between the tree's exact bit-streams and Mathlib's real analysis.

1. **The reading of the constructive log.** `logb_C n` is the base-2 logarithm of a count
   as exact bits by integer arithmetic (`logb_C_seq`, interleaving `logb_int_bit` and
   `logb_frac_bit`), and `evaluate_binary_sequence` is the reader that projects a
   bit-stream onto `ℝ`. `logb_C_read` joins them: the constructive log of a count, read,
   IS Mathlib's `Real.logb 2 n`. The even positions read the integer part `Nat.log2 n`
   (`logb_int_part`); the odd positions read the fractional part `logb 2 n − Nat.log2 n`
   (`logb_frac_part`), through `⌊M · logb 2 n⌋ = Nat.log2 (n^M)` (`floor_mul_logb`).
2. **The exchange rate's series.** `ln 2`, the rate between bits and nats, is the sum of
   `Σ_{k≥1} 1/(k·2^k)` (`ln2_hasSum`, Mathlib's log series at `x = ½`).
3. **The natural log of a count.** `lnEquiv` sends a constructive log to the natural log of
   its source, an `Equiv` onto the natural logs of the positive integers; on it `log_add` is
   real addition (`lnEquiv_log_add`), and the change of base `ln n = logb 2 n · ln 2`
   (`ln_eq_logb_mul_ln2`) links it to the reading `logb_C_read`.

## Declarations

* `lnEquiv` — the constructive logs ≃ the natural logs of the positive integers.
* `logb_C_seq_even` — the even positions of the bit-stream are the integer bits.
* `logb_int_part`, `logb_frac_part`, `logb_C_read` — the constructive log read is `Real.logb 2`.
* `ln2_hasSum` — the series of `ln 2`.
* `lnEquiv_log_add`, `ln_eq_logb_mul_ln2` — the natural log's hom and the change of base.
-/

@[expose] public section

set_option linter.unusedSimpArgs false
set_option linter.unnecessarySimpa false
set_option linter.unnecessarySeqFocus false
set_option linter.style.emptyLine false
set_option linter.style.header false
set_option linter.style.longLine false
set_option linter.style.longFile 0
set_option linter.style.show false
set_option linter.style.whitespace false
set_option linter.style.lambdaSyntax false
set_option linter.unusedTactic false
set_option linter.unreachableTactic false
set_option linter.unusedVariables false
set_option linter.unusedFintypeInType false
set_option linter.unusedDecidableInType false

namespace InformationTheory

open Finset

/-! ### The reading of the constructive log -/

/-- The finite binary expansion: for `a < 2^B`, `Σ_{k<B} (a / 2^k % 2)·2^k = a`. -/
theorem sum_bits_eq (B : ℕ) : ∀ a : ℕ, a < 2 ^ B →
    (∑ k ∈ range B, (a / 2 ^ k % 2) * 2 ^ k) = a := by
  induction B with
  | zero =>
    intro a ha
    have : a = 0 := by simpa using ha
    subst this
    simp
  | succ B ih =>
    intro a ha
    rw [Finset.sum_range_succ']
    have h1 : ∀ k, a / 2 ^ (k + 1) % 2 * 2 ^ (k + 1) = 2 * ((a / 2) / 2 ^ k % 2 * 2 ^ k) := by
      intro k
      rw [pow_succ', ← Nat.div_div_eq_div_mul]
      ring
    simp only [h1, ← Finset.mul_sum]
    have h2 : a / 2 < 2 ^ B := by
      rw [Nat.div_lt_iff_lt_mul (by norm_num), ← pow_succ]
      exact ha
    rw [ih (a / 2) h2]
    simp only [pow_zero, Nat.div_one, mul_one]
    omega

/-- The even bits read the integer part: `Nat.log2 n`. -/
theorem logb_int_part (n : ℕ) (hn : 0 < n) :
    (∑' k : ℕ, (if logb_int_bit n (k + 1) then (1 : ℤ) else 0) * (2 ^ k : ℤ)) = Nat.log2 n := by
  have hbit : ∀ k, (if logb_int_bit n (k + 1) then (1 : ℤ) else 0)
      = ((Nat.log2 n / 2 ^ k % 2 : ℕ) : ℤ) := by
    intro k
    rcases Nat.mod_two_eq_zero_or_one (Nat.log2 n / 2 ^ k) with h | h <;> simp [logb_int_bit, h]
  have hzero : ∀ k ∉ range (Nat.log2 n),
      (if logb_int_bit n (k + 1) then (1 : ℤ) else 0) * (2 ^ k : ℤ) = 0 := by
    intro k hk
    rw [Finset.mem_range, not_lt] at hk
    rw [hbit]
    have : Nat.log2 n < 2 ^ k :=
      lt_of_lt_of_le Nat.lt_two_pow_self (Nat.pow_le_pow_right (by norm_num) hk)
    rw [Nat.div_eq_of_lt this]
    simp
  rw [tsum_eq_sum hzero]
  simp only [hbit]
  have := sum_bits_eq (Nat.log2 n) (Nat.log2 n) Nat.lt_two_pow_self
  exact_mod_cast this

/-- `⌊logb 2 n⌋ = Nat.log2 n`: Mathlib's floor of the real log is the tree's integer log. -/
theorem floor_logb_two_natCast (n : ℕ) : ⌊Real.logb 2 (n : ℝ)⌋ = (Nat.log2 n : ℤ) := by
  have h := Real.floor_logb_natCast (b := 2) (r := (n : ℝ)) (Nat.cast_nonneg n)
  simp only [Nat.cast_ofNat] at h
  rw [h, Int.log_natCast, Nat.log2_eq_log_two]

/-- `⌊M · logb 2 n⌋ = Nat.log2 (n^M)`: the floor of the log of a power. -/
theorem floor_mul_logb (n M : ℕ) : ⌊(M : ℝ) * Real.logb 2 (n : ℝ)⌋ = (Nat.log2 (n ^ M) : ℤ) := by
  rw [← Real.logb_pow, ← Nat.cast_pow]
  exact floor_logb_two_natCast (n ^ M)

/-- THE FRACTIONAL DIGITS SUM TO THE NUMBER: for `x` with whole part zero, the digits
`⌊2^(k+1) x⌋ mod 2`, each at the weight `1 / 2^(k+1)`, sum to `x` -/
theorem frac_digits_hasSum (x : ℝ) (hx0 : ⌊x⌋ = 0) :
    HasSum (fun k : ℕ => ((⌊(2 : ℝ) ^ (k + 1) * x⌋ % 2 : ℤ) : ℝ) / (2 ^ (k + 1) : ℝ)) x := by
  -- (4) the partial sums: Σ_{k<m} bit_k / 2^(k+1) = ⌊2^m x⌋ / 2^m
  have hpartial : ∀ m : ℕ,
      (∑ k ∈ range m, ((⌊(2 : ℝ) ^ (k + 1) * x⌋ % 2 : ℤ) : ℝ) / (2 ^ (k + 1) : ℝ))
        = ((⌊(2 : ℝ) ^ m * x⌋ : ℤ) : ℝ) / 2 ^ m := by
    intro m
    induction m with
    | zero => simp [hx0]
    | succ m ih =>
      rw [Finset.sum_range_succ, ih]
      have hdiv : ⌊(2 : ℝ) ^ m * x⌋ = ⌊(2 : ℝ) ^ (m + 1) * x⌋ / 2 := by
        have h2 : (2 : ℝ) ^ m * x = (2 : ℝ) ^ (m + 1) * x / ((2 : ℕ) : ℝ) := by
          push_cast; rw [pow_succ]; ring
        rw [h2, Int.floor_div_natCast, Nat.cast_ofNat]
      have hsplit : ((⌊(2 : ℝ) ^ (m + 1) * x⌋ : ℤ) : ℝ)
          = 2 * ((⌊(2 : ℝ) ^ (m + 1) * x⌋ / 2 : ℤ) : ℝ)
            + ((⌊(2 : ℝ) ^ (m + 1) * x⌋ % 2 : ℤ) : ℝ) := by
        have h : ⌊(2 : ℝ) ^ (m + 1) * x⌋
            = 2 * (⌊(2 : ℝ) ^ (m + 1) * x⌋ / 2) + ⌊(2 : ℝ) ^ (m + 1) * x⌋ % 2 := by omega
        exact_mod_cast h
      rw [hdiv, hsplit, pow_succ]
      field_simp
  -- (5) the terms are nonnegative and the partial sums converge to x
  have hterm_nonneg : ∀ k : ℕ,
      0 ≤ ((⌊(2 : ℝ) ^ (k + 1) * x⌋ % 2 : ℤ) : ℝ) / (2 ^ (k + 1) : ℝ) := by
    intro k
    apply div_nonneg _ (by positivity)
    exact_mod_cast Int.emod_nonneg _ (by norm_num : (2 : ℤ) ≠ 0)
  have hlim : Filter.Tendsto (fun m : ℕ => ((⌊(2 : ℝ) ^ m * x⌋ : ℤ) : ℝ) / 2 ^ m)
      Filter.atTop (nhds x) := by
    have hlow : Filter.Tendsto (fun m : ℕ => x - (1 / 2 : ℝ) ^ m) Filter.atTop (nhds x) := by
      have h := tendsto_pow_atTop_nhds_zero_of_lt_one
        (by norm_num : (0 : ℝ) ≤ 1 / 2) (by norm_num : (1 / 2 : ℝ) < 1)
      simpa using tendsto_const_nhds.sub h
    refine tendsto_of_tendsto_of_tendsto_of_le_of_le hlow tendsto_const_nhds ?_ ?_
    · intro m
      dsimp only
      have h2 : (0 : ℝ) < 2 ^ m := by positivity
      have h := Int.lt_floor_add_one ((2 : ℝ) ^ m * x)
      rw [one_div_pow, sub_le_iff_le_add, ← add_div, le_div_iff₀ h2]
      have h' : x * 2 ^ m < (⌊(2 : ℝ) ^ m * x⌋ : ℝ) + 1 := by rw [mul_comm]; exact h
      exact h'.le
    · intro m
      dsimp only
      have h2 : (0 : ℝ) < 2 ^ m := by positivity
      rw [div_le_iff₀ h2, mul_comm]
      exact Int.floor_le _
  have hsum : HasSum (fun k : ℕ => ((⌊(2 : ℝ) ^ (k + 1) * x⌋ % 2 : ℤ) : ℝ) / (2 ^ (k + 1) : ℝ)) x := by
    rw [hasSum_iff_tendsto_nat_of_nonneg hterm_nonneg]
    simpa only [hpartial] using hlim
  exact hsum

/-- The odd bits read the fractional part: `logb 2 n − Nat.log2 n`. -/
theorem logb_frac_part (n : ℕ) (hn : 0 < n) :
    (∑' k : ℕ, (if logb_frac_bit n k then (1 : ℝ) else 0) / (2 ^ (k + 1) : ℝ))
      = Real.logb 2 n - Nat.log2 n := by
  obtain ⟨x, hx⟩ : ∃ x : ℝ, x = Real.logb 2 n - Nat.log2 n := ⟨_, rfl⟩
  rw [← hx]
  -- (1) the floor of 2^m·x from the integer data
  have hG : ∀ m : ℕ, ⌊(2 : ℝ) ^ m * x⌋
      = (Nat.log2 (n ^ 2 ^ m) : ℤ) - ((2 ^ m * Nat.log2 n : ℕ) : ℤ) := by
    intro m
    have h1 : (2 : ℝ) ^ m * x
        = ((2 ^ m : ℕ) : ℝ) * Real.logb 2 (n : ℝ) - (((2 ^ m * Nat.log2 n : ℕ) : ℤ) : ℝ) := by
      rw [hx]; push_cast; ring
    rw [h1, Int.floor_sub_intCast, floor_mul_logb]
  -- (2) ⌊x⌋ = 0, 0 ≤ x
  have hx0 : ⌊x⌋ = 0 := by simpa using hG 0
  have hx_nonneg : 0 ≤ x := (Int.floor_eq_zero_iff.mp hx0).1
  -- (3) the bit is the parity of ⌊2^(k+1) x⌋
  have hbit : ∀ k : ℕ, (if logb_frac_bit n k then (1 : ℝ) else 0)
      = ((⌊(2 : ℝ) ^ (k + 1) * x⌋ % 2 : ℤ) : ℝ) := by
    intro k
    have hle : 2 ^ (k + 1) * Nat.log2 n ≤ Nat.log2 (n ^ 2 ^ (k + 1)) := by
      have h := hG (k + 1)
      have h0 : (0 : ℤ) ≤ ⌊(2 : ℝ) ^ (k + 1) * x⌋ := by
        rw [Int.floor_nonneg]
        exact mul_nonneg (by positivity) hx_nonneg
      generalize Nat.log2 (n ^ 2 ^ (k + 1)) = A at h ⊢
      generalize 2 ^ (k + 1) * Nat.log2 n = B at h ⊢
      omega
    have hV : ((Nat.log2 (n ^ 2 ^ (k + 1)) - 2 ^ (k + 1) * Nat.log2 n : ℕ) : ℤ)
        = ⌊(2 : ℝ) ^ (k + 1) * x⌋ := by
      rw [Nat.cast_sub hle, hG (k + 1)]
    have hmod : (if logb_frac_bit n k then (1 : ℝ) else 0)
        = (((Nat.log2 (n ^ 2 ^ (k + 1)) - 2 ^ (k + 1) * Nat.log2 n) % 2 : ℕ) : ℝ) := by
      rcases Nat.mod_two_eq_zero_or_one (Nat.log2 (n ^ 2 ^ (k + 1)) - 2 ^ (k + 1) * Nat.log2 n)
        with h | h <;> simp [logb_frac_bit, h]
    rw [hmod, ← Int.cast_natCast ((Nat.log2 (n ^ 2 ^ (k + 1)) - 2 ^ (k + 1) * Nat.log2 n) % 2),
      Int.natCast_emod, Nat.cast_ofNat, hV]
  have hsum := frac_digits_hasSum x hx0
  simp only [hbit]
  exact hsum.tsum_eq

/-- The even positions of `logb_C_seq` are the integer bits. -/
theorem logb_C_seq_even (n k : ℕ) : logb_C_seq n (2 * k) = logb_int_bit n k := by
  have h1 : 2 * k % 2 = 0 := Nat.mul_mod_right 2 k
  have h2 : 2 * k / 2 = k := Nat.mul_div_cancel_left k Nat.zero_lt_two
  unfold logb_C_seq
  rw [h1, h2]
  rfl

/-- **THE READING SEAM:** the constructive log of a count, read, is Mathlib's log base 2. -/
theorem logb_C_read (n : ℕ) (hn : 0 < n) :
    evaluate_binary_sequence (logb_C_seq n) = Real.logb 2 n := by
  simp only [evaluate_binary_sequence, wholeRead, fracRead, logb_C_seq_even, logb_C_seq_odd]
  have h0 : logb_int_bit n 0 = true := by simp [logb_int_bit]
  rw [logb_int_part n hn, logb_frac_part n hn]
  simp [h0]

/-! ### The exchange rate's series -/

/-- The series sums to ln 2 (Mathlib's log series at x = ½). -/
theorem ln2_hasSum : HasSum (fun k : ℕ => (1 : ℝ) / (((k : ℝ) + 1) * 2 ^ (k + 1))) (Real.log 2) := by
  have h := Real.hasSum_pow_div_log_of_abs_lt_one (x := (1 / 2 : ℝ))
    (by rw [abs_of_pos (by norm_num)]; norm_num)
  have h2 : -Real.log (1 - (1 / 2 : ℝ)) = Real.log 2 := by
    rw [show (1 - (1 / 2 : ℝ)) = 2⁻¹ by norm_num, Real.log_inv, neg_neg]
  rw [h2] at h
  refine h.congr_fun fun n => ?_
  rw [div_pow, one_pow, div_div, mul_comm]

/-! ### The natural log of a count -/

/-- **The natural log of a count, as an `Equiv`.** A constructive log goes to the natural log of
its source; the inverse reads the source back through `Real.exp` (`exp (log n) = n`, then the
floor of a natural cast). -/
noncomputable def lnEquiv : ConstructibleLog ≃ {x : ℝ // ∃ n : ℕ+, Real.log ((n : ℕ) : ℝ) = x} where
  toFun c := ⟨Real.log ((c.src : ℕ) : ℝ), c.src, rfl⟩
  invFun x := logEquivPNat.symm (Nat.toPNat' ⌊Real.exp x.1⌋₊)
  left_inv c := by
    apply logEquivPNat.injective
    rw [Equiv.apply_symm_apply]
    have hpos : (0 : ℝ) < ((c.src : ℕ) : ℝ) := by exact_mod_cast c.src.pos
    show Nat.toPNat' ⌊Real.exp (Real.log ((c.src : ℕ) : ℝ))⌋₊ = c.src
    rw [Real.exp_log hpos, Nat.floor_natCast, PNat.coe_toPNat']
  right_inv x := by
    obtain ⟨x, n, rfl⟩ := x
    have hpos : (0 : ℝ) < ((n : ℕ) : ℝ) := by exact_mod_cast n.pos
    apply Subtype.ext
    show Real.log (((logEquivPNat (logEquivPNat.symm
      (Nat.toPNat' ⌊Real.exp (Real.log ((n : ℕ) : ℝ))⌋₊)) : ℕ+) : ℕ) : ℝ) = Real.log ((n : ℕ) : ℝ)
    rw [Equiv.apply_symm_apply, Real.exp_log hpos, Nat.floor_natCast, PNat.coe_toPNat']

/-- **`log_add` is real addition on the natural logs** (`Real.log_mul`, both sources positive). -/
theorem lnEquiv_log_add (a b : ConstructibleLog) :
    (lnEquiv (log_add a b)).1 = (lnEquiv a).1 + (lnEquiv b).1 := by
  show Real.log (((a.src * b.src : ℕ+) : ℕ) : ℝ)
    = Real.log ((a.src : ℕ) : ℝ) + Real.log ((b.src : ℕ) : ℝ)
  rw [PNat.mul_coe, Nat.cast_mul]
  exact Real.log_mul (by exact_mod_cast a.src.ne_zero) (by exact_mod_cast b.src.ne_zero)

/-- **The change of base:** `ln n = logb 2 n · ln 2`, linking `lnEquiv` to `logb_C_read`. -/
theorem ln_eq_logb_mul_ln2 (n : ℕ+) :
    Real.log ((n : ℕ) : ℝ) = Real.logb 2 ((n : ℕ) : ℝ) * Real.log 2 := by
  have h2 : Real.log 2 ≠ 0 := Real.log_ne_zero_of_pos_of_ne_one two_pos (by norm_num)
  rw [Real.logb, div_mul_cancel₀ _ h2]

end InformationTheory
