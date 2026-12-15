-- EGPT — Electronic Graph Paper Theory
-- Copyright (C) 2026 Essam Abadir
-- Licensed under the DeSciX Community Source Code License (DCSL) v1.0.
-- See LICENSE and DeSciX_Community_License_v1.pdf in the repository root.
-- Provided WITHOUT ANY WARRANTY. See the DCSL for details.

module

public import InformationTheory.Traditional.RiemannZeta.BoardSum
public import Mathlib.NumberTheory.LSeries.Nonvanishing
public import Mathlib.NumberTheory.EulerProduct.DirichletLSeries

/-!
# Traditional: ZetaBoard: all the modes' boards together, against Mathlib's `riemannZeta`

A mode is a prime p; its quanta 0 … 2^t − 1, each at the weight p^(−s·k).
ZB1: that mode is the board of t levels (scale gates), at the energy log p.
ZB2: its sum in closed form.
ZB3: all the modes together, right of 1: the product of the boards is ζ(s) / ζ(2^t · s). An identity.
ZB4: right of 1/2, a zero of ζ is exactly a zero of ζ(s) / ζ(2^t · s).
ZB5: for any finite set of modes, every zero of the product of their boards is on the one line.
-/

/-! In the standard dress (`Traditional/`), outside the core; statements print `Classical.choice`. -/

@[expose] public section

namespace InformationTheory
namespace Traditional
namespace ZetaBoard

open Finset BoardSum

theorem weight_norm (p : ℕ) (hp : 0 < p) (s : ℂ) : ‖(p : ℂ) ^ (-s)‖ = (p : ℝ) ^ (-s.re) := by
  rw [Complex.norm_natCast_cpow_of_pos hp]
  simp

theorem weight_ne_one (p : ℕ) (hp : 1 < p) {u : ℂ} (hu : 0 < u.re) : (p : ℂ) ^ (-u) ≠ 1 := by
  intro h
  have h1 := weight_norm p (by omega) u
  rw [h, norm_one] at h1
  have h2 : (p : ℝ) ^ (-u.re) < 1 :=
    Real.rpow_lt_one_of_one_lt_of_neg (by exact_mod_cast hp) (by linarith)
  linarith

/-- ZB1. The mode of the prime p is the board of t levels under scale gates, at the energy log p -/
theorem prime_mode_is_board (p : ℕ) (hp : 0 < p) (s : ℂ) (t : ℕ) :
    ∑ k ∈ range (2 ^ t), ((p : ℂ) ^ (-s)) ^ k
      = ∏ j ∈ range t, (2 * boardSum 1 (s * Complex.log p * 2 ^ j)) := by
  rw [← mode_is_board]
  apply Finset.sum_congr rfl
  intro k _
  rw [exp_count, Complex.cpow_def_of_ne_zero (by exact_mod_cast hp.ne')]
  congr 2
  ring

/-- ZB2. The mode's sum in closed form -/
theorem mode_sum (p : ℕ) (hp : 1 < p) (t : ℕ) {s : ℂ} (hs : 0 < s.re) :
    ∑ k ∈ range (2 ^ t), ((p : ℂ) ^ (-s)) ^ k
      = (1 - (p : ℂ) ^ (-s))⁻¹ / (1 - (p : ℂ) ^ (-(((2 ^ t : ℕ) : ℂ) * s)))⁻¹ := by
  have hx := weight_ne_one p hp hs
  have e : (p : ℂ) ^ (-(((2 ^ t : ℕ) : ℂ) * s)) = ((p : ℂ) ^ (-s)) ^ (2 ^ t) := by
    rw [← Complex.cpow_nat_mul]
    congr 1
    ring
  rw [geom_sum_eq hx, e, div_inv_eq_mul]
  have h1 : (p : ℂ) ^ (-s) - 1 ≠ 0 := sub_ne_zero.mpr hx
  have h2 : 1 - (p : ℂ) ^ (-s) ≠ 0 := sub_ne_zero.mpr (Ne.symm hx)
  have h3 : (1 - (p : ℂ) ^ (-s))⁻¹ * ((p : ℂ) ^ (-s) - 1) = -1 := by
    rw [inv_mul_eq_div, div_eq_iff h2]
    ring
  rw [div_eq_iff h1]
  linear_combination (-(1 - ((p : ℂ) ^ (-s)) ^ (2 ^ t))) * h3

theorem re_scaled (t : ℕ) (s : ℂ) : (((2 ^ t : ℕ) : ℂ) * s).re = ((2 ^ t : ℕ) : ℝ) * s.re := by
  rw [← Complex.ofReal_natCast, Complex.re_ofReal_mul]

/-- ZB3. ALL THE MODES TOGETHER, right of 1: the product of the boards is ζ(s) / ζ(2^t · s) -/
theorem modes_product (t : ℕ) {s : ℂ} (hs : 1 < s.re) :
    HasProd (fun p : Nat.Primes => ∑ k ∈ range (2 ^ t), (((p : ℕ) : ℂ) ^ (-s)) ^ k)
      (riemannZeta s / riemannZeta (((2 ^ t : ℕ) : ℂ) * s)) := by
  have h1 : (1 : ℝ) ≤ ((2 ^ t : ℕ) : ℝ) := by exact_mod_cast Nat.one_le_two_pow
  have hre : 1 < (((2 ^ t : ℕ) : ℂ) * s).re := by
    rw [re_scaled]
    nlinarith
  have h := (riemannZeta_eulerProduct_hasProd hs).div₀ (riemannZeta_eulerProduct_hasProd hre)
    (riemannZeta_ne_zero_of_one_lt_re hre)
  have e : (fun p : Nat.Primes => ∑ k ∈ range (2 ^ t), (((p : ℕ) : ℂ) ^ (-s)) ^ k)
      = fun p : Nat.Primes => (1 - ((p : ℕ) : ℂ) ^ (-s))⁻¹
          / (1 - ((p : ℕ) : ℂ) ^ (-(((2 ^ t : ℕ) : ℂ) * s)))⁻¹ :=
    funext fun p => mode_sum p p.prop.one_lt t (by linarith)
  rw [e]
  exact h

/-- ZB4. Right of 1/2, a zero of ζ is exactly a zero of ζ(s) / ζ(2^t · s) -/
theorem zero_in_strip (t : ℕ) (ht : 1 ≤ t) {s : ℂ} (hs : 1 / 2 < s.re) :
    riemannZeta s = 0 ↔ riemannZeta s / riemannZeta (((2 ^ t : ℕ) : ℂ) * s) = 0 := by
  have h2 : (2 : ℝ) ≤ ((2 ^ t : ℕ) : ℝ) := by
    have : 2 ^ 1 ≤ 2 ^ t := Nat.pow_le_pow_right (by norm_num) ht
    exact_mod_cast this
  have hre : 1 < (((2 ^ t : ℕ) : ℂ) * s).re := by
    rw [re_scaled]
    nlinarith
  rw [div_eq_zero_iff]
  constructor
  · exact Or.inl
  · rintro (h | h)
    · exact h
    · exact absurd h (riemannZeta_ne_zero_of_one_lt_re hre)

/-- ZB5. For any finite set of modes, every zero of the product of their boards is on the one line -/
theorem finite_modes_zero_on_line (S : Finset ℕ) (hS : ∀ p ∈ S, 1 < p) (t : ℕ) (s : ℂ)
    (h : ∏ p ∈ S, ∑ k ∈ range (2 ^ t), ((p : ℂ) ^ (-s)) ^ k = 0) : s.re = 0 := by
  obtain ⟨p, hp, h0⟩ := Finset.prod_eq_zero_iff.mp h
  rw [unary_is_binary] at h0
  obtain ⟨j, -, hj⟩ := Finset.prod_eq_zero_iff.mp h0
  have hx : ((p : ℂ) ^ (-s)) ^ (2 ^ j) = -1 := by linear_combination hj
  have hn : ‖(p : ℂ) ^ (-s)‖ ^ (2 ^ j) = 1 := by
    rw [← norm_pow, hx]
    simp
  have hn1 : ‖(p : ℂ) ^ (-s)‖ = 1 :=
    (pow_eq_one_iff_of_nonneg (norm_nonneg _) (by positivity)).mp hn
  rw [weight_norm p (by have := hS p hp; omega)] at hn1
  have hp1 : (1 : ℝ) < p := by exact_mod_cast hS p hp
  by_contra hne
  rcases lt_or_gt_of_ne hne with hlt | hgt
  · have := Real.one_lt_rpow hp1 (show 0 < -s.re by linarith)
    linarith
  · have := Real.rpow_lt_one_of_one_lt_of_neg hp1 (show -s.re < 0 by linarith)
    linarith

end ZetaBoard
end Traditional
end InformationTheory
