-- EGPT — Electronic Graph Paper Theory
-- Copyright (C) 2026 Essam Abadir
-- Licensed under the DeSciX Community Source Code License (DCSL) v1.0.
-- See LICENSE and DeSciX_Community_License_v1.pdf in the repository root.
-- Provided WITHOUT ANY WARRANTY. See the DCSL for details.

module

public import InformationTheory.Traditional.RiemannZeta.Tie
public import LongWay.Further.BoardDuality
public import LongWay.RH.WholeNumberRH
public import Mathlib.NumberTheory.Harmonic.ZetaAsymp

/-!
# Traditional: the line of zeros as the fixed line of a reflection, and the half that moves it

A line of zeros is the fixed line of a reflection. For a window (a finite set of modes at depth
`t`, `Tie.window`) the reflection is `s ↦ −conj s`, fixed line real part `0`; for all the modes it
is `s ↦ 1 − conj s`, fixed line real part `1/2`. Nothing here states or proves
`RiemannHypothesisWN → RiemannHypothesis`, and nothing takes a hypothesis about the zeros.

## Main statements
* (S1) THE WINDOW'S REFLECTION. `board_mirror`: `Σ_{k<n} x^k = x^(n−1) · Σ_{k<n} (x⁻¹)^k`;
  `window_mirror`: `window S t (−s) = (∏_{p∈S} (p^s)^(2^t−1)) · window S t s`, the factor never
  zero (`mirror_factor_ne_zero`); `window_zero_pair`, `window_conj`, `window_zero_mirror`;
  `zero_line_fixed`: `−conj s = s ↔ re s = 0`.
* (S2) ALL THE MODES' REFLECTION. `completed_reflection` (Mathlib's `completedRiemannZeta_one_sub`);
  `zeta_zero_iff_completed`, `strip_zero_pair`, `strip_zero_mirror`; `half_line_fixed`:
  `1 − conj s = s ↔ re s = 1/2`.
* (S3) THE CENTRE IS HALF AN EXPONENT. `mellin_reflection`: if `φ(x⁻¹) = x^a · φ(x)` on `x > 0`
  then `mellin φ (a − s) = mellin φ s`. The instance in Mathlib: `theta_law`
  (`evenKernel 0 (1/x) = x^(1/2) · evenKernel 0 x`), `theta_pair_exponent`
  (`(hurwitzEvenFEPair 0).k = 1/2`), `completed_is_theta_mellin`.
* (E0) THE WHOLE-NUMBER STATEMENT AT A POINT OF THE PLANE. `costAt s n = s · log n` adds on
  products; `wn_at_point` is `riemannHypothesisWN_proved` at `R = ℂ`, cost `costAt s`;
  `board_at_point`, `variance_at_point`, `covariance_at_point`, `variance_at_point_re`,
  `variance_at_point_im`: every sum is `s` or `s²` times the real board's sum.
  The shadow: `shadow_cost` (`c_s + c_{1−s} = c_1`), `pair_quanta`, `pair_budget`,
  `doubled_quanta`, `doubled_covariance`; the other mirrors: `window_pair_quanta`
  (`c_s + c_{−conj s}`), `conj_pair_quanta`. The share: `station_share_quanta`
  (`Q_s = s · Q`), `station_share_re` (its real part against `Tie.stationShare`),
  `equal_real_shares_iff` (station and shadow `1 − s` carry equal real shares iff `re s = 1/2`),
  `window_equal_real_shares_iff` (station and window mirror `−conj s`: iff `re s = 0`).
* (E1) `normalized_involution`: the board's pairing divided by `√2` per flip is its own inverse.
* (E3) `exp_split`, `exp_half_is_sqrt`, `planck_half_moved`, `reflection_in_u`, `theta_even`.
* (E4) `riemannHypothesis_iff_half_moved` (a restatement).

Mathlib's reals and analysis are used; statements print `Classical.choice`.
-/

@[expose] public section

namespace InformationTheory
namespace Traditional
namespace Reflection

open Finset ComplexConjugate ComplexConstructible

/-! ## (S1) The window's reflection -/

/-- (S1) a board of `n` terms is its own mirror -/
theorem board_mirror {K : Type} [Field K] (x : K) (hx : x ≠ 0) (n : ℕ) :
    ∑ k ∈ range n, x ^ k = x ^ (n - 1) * ∑ k ∈ range n, x⁻¹ ^ k := by
  have h := Finset.sum_range_reflect (fun k => x ^ k) n
  rw [← h, Finset.mul_sum]
  refine Finset.sum_congr rfl fun k hk => ?_
  have hk' : k ≤ n - 1 := by have := Finset.mem_range.mp hk; omega
  rw [inv_pow, pow_sub₀ x hx hk']

theorem prime_cpow_ne_zero (p : Nat.Primes) (s : ℂ) : ((p : ℕ) : ℂ) ^ s ≠ 0 := by
  intro h
  rw [Complex.cpow_eq_zero_iff] at h
  exact (Nat.cast_ne_zero.mpr p.2.ne_zero) h.1

/-- (S1) one mode at `−s` is a never-zero factor times the mode at `s` -/
theorem mode_mirror (t : ℕ) (s : ℂ) (p : Nat.Primes) :
    Tie.mode t (-s) p = (((p : ℕ) : ℂ) ^ s) ^ (2 ^ t - 1) * Tie.mode t s p := by
  unfold Tie.mode
  rw [neg_neg, board_mirror _ (prime_cpow_ne_zero p s), Complex.cpow_neg]

/-- (S1) THE WINDOW'S REFLECTION: `window S t (−s) = (∏_{p∈S} (p^s)^(2^t−1)) · window S t s` -/
theorem window_mirror (S : Finset Nat.Primes) (t : ℕ) (s : ℂ) :
    Tie.window S t (-s) = (∏ p ∈ S, (((p : ℕ) : ℂ) ^ s) ^ (2 ^ t - 1)) * Tie.window S t s := by
  unfold Tie.window
  rw [← Finset.prod_mul_distrib]
  exact Finset.prod_congr rfl fun p _ => mode_mirror t s p

/-- (S1) the factor is never zero -/
theorem mirror_factor_ne_zero (S : Finset Nat.Primes) (t : ℕ) (s : ℂ) :
    ∏ p ∈ S, (((p : ℕ) : ℂ) ^ s) ^ (2 ^ t - 1) ≠ 0 :=
  Finset.prod_ne_zero_iff.mpr fun p _ => pow_ne_zero _ (prime_cpow_ne_zero p s)

/-- (S1) a window's zeros come in pairs `s`, `−s` -/
theorem window_zero_pair (S : Finset Nat.Primes) (t : ℕ) (s : ℂ) :
    Tie.window S t s = 0 ↔ Tie.window S t (-s) = 0 := by
  rw [window_mirror, mul_eq_zero]
  constructor
  · exact Or.inr
  · rintro (h | h)
    · exact absurd h (mirror_factor_ne_zero S t s)
    · exact h

/-- (S1) conjugation passes through a window -/
theorem window_conj (S : Finset Nat.Primes) (t : ℕ) (s : ℂ) :
    Tie.window S t (conj s) = conj (Tie.window S t s) := by
  unfold Tie.window Tie.mode
  rw [map_prod]
  refine Finset.prod_congr rfl fun p _ => ?_
  rw [map_sum]
  refine Finset.sum_congr rfl fun k _ => ?_
  rw [map_pow, ← map_neg, Complex.cpow_conj _ _ (by rw [Complex.natCast_arg]; exact Real.pi_ne_zero.symm),
    Complex.conj_natCast]

/-- (S1) with conjugation, a window's zeros are mirrored in the line `re s = 0` -/
theorem window_zero_mirror (S : Finset Nat.Primes) (t : ℕ) (s : ℂ) (h : Tie.window S t s = 0) :
    Tie.window S t (-conj s) = 0 := by
  rw [← window_zero_pair, window_conj, h, map_zero]

/-- (S1) the fixed line of `s ↦ −conj s` is `re s = 0` -/
theorem zero_line_fixed (s : ℂ) : -conj s = s ↔ s.re = 0 := by
  constructor
  · intro h
    have := congrArg Complex.re h
    simp only [Complex.neg_re, Complex.conj_re] at this
    linarith
  · intro h
    apply Complex.ext <;> simp [h]

/-! ## (S2) All the modes' reflection -/

/-- (S2) Mathlib's functional equation of the completed zeta (a restatement) -/
theorem completed_reflection (s : ℂ) : completedRiemannZeta (1 - s) = completedRiemannZeta s :=
  completedRiemannZeta_one_sub s

/-- (S2) right of 0, a zero of ζ is a zero of the completed function (Γℝ does not vanish there) -/
theorem zeta_zero_iff_completed {s : ℂ} (hs : 0 < s.re) :
    riemannZeta s = 0 ↔ completedRiemannZeta s = 0 := by
  have h0 : s ≠ 0 := fun h => by rw [h, Complex.zero_re] at hs; exact lt_irrefl 0 hs
  rw [riemannZeta_def_of_ne_zero h0, div_eq_zero_iff]
  constructor
  · rintro (h | h)
    · exact h
    · exact absurd h (Complex.Gammaℝ_ne_zero_of_re_pos hs)
  · exact Or.inl

/-- (S2) in the open strip, `ζ(s) = 0 ↔ ζ(1 − s) = 0` -/
theorem strip_zero_pair {s : ℂ} (h0 : 0 < s.re) (h1 : s.re < 1) :
    riemannZeta s = 0 ↔ riemannZeta (1 - s) = 0 := by
  have h1' : 0 < (1 - s).re := by rw [Complex.sub_re, Complex.one_re]; linarith
  rw [zeta_zero_iff_completed h0, zeta_zero_iff_completed h1', completed_reflection]

/-- (S2) with conjugation, the zeros in the strip are mirrored in the line `re s = 1/2` -/
theorem strip_zero_mirror {s : ℂ} (h0 : 0 < s.re) (h1 : s.re < 1) (h : riemannZeta s = 0) :
    riemannZeta (1 - conj s) = 0 := by
  have e : 1 - conj s = conj (1 - s) := by rw [map_sub, map_one]
  rw [e, riemannZeta_conj, (strip_zero_pair h0 h1).mp h, map_zero]

/-- (S2) the fixed line of `s ↦ 1 − conj s` is `re s = 1/2` -/
theorem half_line_fixed (s : ℂ) : 1 - conj s = s ↔ s.re = 1 / 2 := by
  constructor
  · intro h
    have := congrArg Complex.re h
    simp only [Complex.sub_re, Complex.one_re, Complex.conj_re] at this
    linarith
  · intro h
    apply Complex.ext
    · simp only [Complex.sub_re, Complex.one_re, Complex.conj_re]; linarith
    · simp

/-! ## (S3) The centre is half an exponent -/

/-- (S3) THE MELLIN REFLECTION: if `φ(x⁻¹) = x^a · φ(x)` for `x > 0`, then `M(a − s) = M(s)`
(an identity of Mathlib's `mellin`, which is an integral over `x > 0` with no convergence
assumed): the reflection `s ↦ a − s` has its centre at `a/2` -/
theorem mellin_reflection (φ : ℝ → ℂ) (a : ℂ)
    (h : ∀ x : ℝ, 0 < x → φ x⁻¹ = (x : ℂ) ^ a * φ x) (s : ℂ) :
    mellin φ (a - s) = mellin φ s := by
  have e1 : mellin φ (a - s) = mellin (fun x => φ x⁻¹) (s - a) := by
    rw [mellin_comp_inv, neg_sub]
  have e2 : mellin (fun x => φ x⁻¹) (s - a) = mellin (fun x => (x : ℂ) ^ a • φ x) (s - a) := by
    unfold mellin
    refine MeasureTheory.setIntegral_congr_fun measurableSet_Ioi fun x hx => ?_
    simp only [smul_eq_mul]
    rw [h x hx]
  rw [e1, e2, mellin_cpow_smul, sub_add_cancel]

/-- (S3) the instance in Mathlib: the theta kernel's law under `x ↦ 1/x` carries `x^(1/2)` -/
theorem theta_law (x : ℝ) (hx : 0 < x) :
    HurwitzZeta.evenKernel 0 (1 / x) = x ^ (1 / 2 : ℝ) * HurwitzZeta.evenKernel 0 x := by
  rw [HurwitzZeta.evenKernel_functional_equation, one_div_one_div, ← HurwitzZeta.evenKernel_eq_cosKernel_of_zero,
    one_div x, Real.inv_rpow hx.le, one_div, inv_inv]

/-- (S3) Mathlib's own pair for ζ carries the exponent `k = 1/2` -/
theorem theta_pair_exponent : (HurwitzZeta.hurwitzEvenFEPair 0).k = 1 / 2 := rfl

/-- (S3) the completed zeta is half the pair's Mellin object read at `s/2` (Mathlib's definition):
the pair's centre `k/2 = 1/4` in `s/2` is the centre `1/2` in `s` -/
theorem completed_is_theta_mellin (s : ℂ) :
    completedRiemannZeta s = (HurwitzZeta.hurwitzEvenFEPair 0).Λ (s / 2) / 2 := rfl

/-! ## (E0) The whole-number statement read at a point of the plane -/

/-- the real price of `n`: its logarithm -/
noncomputable def realCost (n : ℕ+) : ℝ := Real.log ((n : ℕ) : ℝ)

/-- the price of `n` at the point `s` of the plane: `s · log n`, so `n^(−s) = exp(−c_s n)` -/
noncomputable def costAt (s : ℂ) (n : ℕ+) : ℂ := s * ((realCost n : ℝ) : ℂ)

theorem realCost_adds (a b : ℕ+) : realCost (a * b) = realCost a + realCost b := by
  unfold realCost
  rw [PNat.mul_coe, Nat.cast_mul, Real.log_mul (Nat.cast_ne_zero.mpr a.ne_zero)
    (Nat.cast_ne_zero.mpr b.ne_zero)]

theorem costAt_adds (s : ℂ) (a b : ℕ+) : costAt s (a * b) = costAt s a + costAt s b := by
  unfold costAt
  rw [realCost_adds, Complex.ofReal_add, mul_add]

/-- (E0a) THE INSTANCE: `riemannHypothesisWN_proved` at `R = ℂ` and the cost of the point `s` -/
theorem wn_at_point (s : ℂ) (t : ℕ) :
    LogRatio.read (costAt s) (LogRatio.budget (LogRatio.boardUnits t)) = (t : ℂ) * costAt s 2 ∧
    Conservation.units (Conservation.board (costAt s) t)
        * Conservation.quantaModes (LogRatio.read (costAt s) (LogRatio.budget (LogRatio.boardUnits t)))
            (Conservation.board (costAt s) t)
      - Conservation.quanta (Conservation.board (costAt s) t)
        * Conservation.modes (LogRatio.read (costAt s) (LogRatio.budget (LogRatio.boardUnits t)))
            (Conservation.board (costAt s) t)
      = -(Conservation.units (Conservation.board (costAt s) t)
            * Conservation.quantaSq (Conservation.board (costAt s) t)
          - Conservation.quanta (Conservation.board (costAt s) t)
            * Conservation.quanta (Conservation.board (costAt s) t)) :=
  riemannHypothesisWN_proved.2 ℂ (costAt s) (costAt_adds s) t

theorem read_at_point (s : ℂ) (r : LogRatio) :
    LogRatio.read (costAt s) r = s * ((LogRatio.read realCost r : ℝ) : ℂ) := by
  unfold LogRatio.read costAt
  rw [Complex.ofReal_sub]; ring

/-- (E0a) the board at the point `s` is the real board, each quantum multiplied by `s` -/
theorem board_at_point (s : ℂ) (t : ℕ) :
    Conservation.board (costAt s) t
      = (Conservation.board realCost t).map fun p => ((p.1 : ℂ), s * (p.2 : ℂ)) := by
  unfold Conservation.board
  rw [List.map_map]
  refine List.map_congr_left fun k _ => ?_
  simp only [Function.comp_apply, Complex.ofReal_natCast, read_at_point]

variable (s : ℂ)

theorem units_map : ∀ L : List (ℝ × ℝ),
    Conservation.units (L.map fun p => ((p.1 : ℂ), s * (p.2 : ℂ))) = ((Conservation.units L : ℝ) : ℂ)
  | [] => by simp [Conservation.units]
  | (w, q) :: L => by
      simp only [List.map_cons, Conservation.units, units_map L, Complex.ofReal_add]

theorem quanta_map : ∀ L : List (ℝ × ℝ),
    Conservation.quanta (L.map fun p => ((p.1 : ℂ), s * (p.2 : ℂ))) = s * ((Conservation.quanta L : ℝ) : ℂ)
  | [] => by simp [Conservation.quanta]
  | (w, q) :: L => by
      simp only [List.map_cons, Conservation.quanta, quanta_map L, Complex.ofReal_add, Complex.ofReal_mul]
      ring

theorem quantaSq_map : ∀ L : List (ℝ × ℝ),
    Conservation.quantaSq (L.map fun p => ((p.1 : ℂ), s * (p.2 : ℂ)))
      = s ^ 2 * ((Conservation.quantaSq L : ℝ) : ℂ)
  | [] => by simp [Conservation.quantaSq]
  | (w, q) :: L => by
      simp only [List.map_cons, Conservation.quantaSq, quantaSq_map L, Complex.ofReal_add,
        Complex.ofReal_mul]
      ring

/-- the real board's `N² ×` variance of the quanta -/
noncomputable def realVar (t : ℕ) : ℝ :=
  Conservation.units (Conservation.board realCost t) * Conservation.quantaSq (Conservation.board realCost t)
    - Conservation.quanta (Conservation.board realCost t) * Conservation.quanta (Conservation.board realCost t)

/-- (E0a) the variance side at `s` is `s²` times the real board's -/
theorem variance_at_point (t : ℕ) :
    Conservation.units (Conservation.board (costAt s) t) * Conservation.quantaSq (Conservation.board (costAt s) t)
      - Conservation.quanta (Conservation.board (costAt s) t) * Conservation.quanta (Conservation.board (costAt s) t)
      = s ^ 2 * ((realVar t : ℝ) : ℂ) := by
  rw [board_at_point, units_map, quantaSq_map, quanta_map]
  unfold realVar
  push_cast; ring

/-- (E0a) the covariance side at `s` is `s²` times the real board's covariance, which is `−realVar` -/
theorem covariance_at_point (t : ℕ) :
    Conservation.units (Conservation.board (costAt s) t)
        * Conservation.quantaModes (LogRatio.read (costAt s) (LogRatio.budget (LogRatio.boardUnits t)))
            (Conservation.board (costAt s) t)
      - Conservation.quanta (Conservation.board (costAt s) t)
        * Conservation.modes (LogRatio.read (costAt s) (LogRatio.budget (LogRatio.boardUnits t)))
            (Conservation.board (costAt s) t)
      = s ^ 2 * ((-realVar t : ℝ) : ℂ) := by
  rw [(wn_at_point s t).2, variance_at_point, Complex.ofReal_neg]; ring

/-- (E0a) real part of the variance side: `(σ² − τ²) · realVar` -/
theorem variance_at_point_re (t : ℕ) :
    (s ^ 2 * ((realVar t : ℝ) : ℂ)).re = (s.re ^ 2 - s.im ^ 2) * realVar t := by
  simp only [pow_two, Complex.mul_re, Complex.mul_im, Complex.ofReal_re, Complex.ofReal_im]; ring

/-- (E0a) imaginary part of the variance side: `2στ · realVar` -/
theorem variance_at_point_im (t : ℕ) :
    (s ^ 2 * ((realVar t : ℝ) : ℂ)).im = 2 * s.re * s.im * realVar t := by
  simp only [pow_two, Complex.mul_re, Complex.mul_im, Complex.ofReal_re, Complex.ofReal_im]; ring

/-! ### (E0b) The shadow station -/

/-- (E0b) station and shadow `1 − s`: the two prices add to the price at `1`, for every `s` -/
theorem shadow_cost (n : ℕ+) : costAt s n + costAt (1 - s) n = costAt 1 n := by
  unfold costAt; ring

/-- the real board's quanta -/
noncomputable def realQ (t : ℕ) : ℝ := Conservation.quanta (Conservation.board realCost t)

/-- (E0c) the station's quanta at `s`: `Q_s = s · Q` -/
theorem station_share_quanta (t : ℕ) :
    Conservation.quanta (Conservation.board (costAt s) t) = s * ((realQ t : ℝ) : ℂ) := by
  rw [board_at_point, quanta_map]; rfl

/-- (E0b) station plus shadow `1 − s` on the board: the whole of the real board's quanta -/
theorem pair_quanta (t : ℕ) :
    Conservation.quanta (Conservation.board (costAt s) t)
      + Conservation.quanta (Conservation.board (costAt (1 - s)) t) = ((realQ t : ℝ) : ℂ) := by
  rw [station_share_quanta, station_share_quanta]; ring

/-- (E0b) station plus shadow `1 − s` on the budget: `t · log 2`, for every `s` -/
theorem pair_budget (t : ℕ) :
    LogRatio.read (costAt s) (LogRatio.budget (LogRatio.boardUnits t))
      + LogRatio.read (costAt (1 - s)) (LogRatio.budget (LogRatio.boardUnits t))
      = (t : ℂ) * ((realCost 2 : ℝ) : ℂ) := by
  rw [(wn_at_point s t).1, (wn_at_point (1 - s) t).1]
  unfold costAt; ring

/-- (E0b) the other mirror of the window: station plus `−conj s` is `(s − conj s) · Q`, which
depends on `s` and has real part `0` -/
theorem window_pair_quanta (t : ℕ) :
    Conservation.quanta (Conservation.board (costAt s) t)
      + Conservation.quanta (Conservation.board (costAt (-conj s)) t)
      = (s - conj s) * ((realQ t : ℝ) : ℂ) := by
  rw [station_share_quanta, station_share_quanta]; ring

/-- (E0b) the conjugate mirror: station plus `conj s` is `2 re s · Q`, which depends on `s` -/
theorem conj_pair_quanta (t : ℕ) :
    Conservation.quanta (Conservation.board (costAt s) t)
      + Conservation.quanta (Conservation.board (costAt (conj s)) t)
      = ((2 * s.re * realQ t : ℝ) : ℂ) := by
  rw [station_share_quanta, station_share_quanta, ← add_mul, Complex.add_conj]; push_cast; ring

theorem quanta_append : ∀ L M : List (ℂ × ℂ),
    Conservation.quanta (L ++ M) = Conservation.quanta L + Conservation.quanta M
  | [], M => by simp [Conservation.quanta]
  | (w, q) :: L, M => by
      simp only [List.cons_append, Conservation.quanta, quanta_append L M]; ring

/-- (E0b) THE DOUBLED POPULATION: station boxes then shadow boxes; its quanta are the real board's -/
theorem doubled_quanta (t : ℕ) :
    Conservation.quanta (Conservation.board (costAt s) t ++ Conservation.board (costAt (1 - s)) t)
      = ((realQ t : ℝ) : ℂ) := by
  rw [quanta_append, pair_quanta]

/-- (E0b) `covariance_is_minus_variance` on the doubled population, at the pair's budget -/
theorem doubled_covariance (t : ℕ) :
    let L := Conservation.board (costAt s) t ++ Conservation.board (costAt (1 - s)) t
    let B := (t : ℂ) * ((realCost 2 : ℝ) : ℂ)
    Conservation.units L * Conservation.quantaModes B L - Conservation.quanta L * Conservation.modes B L
      = -(Conservation.units L * Conservation.quantaSq L - Conservation.quanta L * Conservation.quanta L) :=
  Conservation.covariance_is_minus_variance _ _

/-! ### (E0c) The half, read off the port -/

/-- (E0c) the real part of the station's quanta is `Tie.stationShare s u` times the real board's -/
theorem station_share_re (t : ℕ) {u : ℝ} (hu : u ≠ 0) :
    (Conservation.quanta (Conservation.board (costAt s) t)).re = Tie.stationShare s u * realQ t := by
  rw [station_share_quanta, Tie.stationShare_eq_re s hu, Complex.re_mul_ofReal]

/-- (E0c) station and shadow `1 − s` carry equal real shares of the board exactly on `re s = 1/2`
(the hypothesis `realQ t ≠ 0` is on the board, not on any zero) -/
theorem equal_real_shares_iff (t : ℕ) (hQ : realQ t ≠ 0) :
    (Conservation.quanta (Conservation.board (costAt s) t)).re
      = (Conservation.quanta (Conservation.board (costAt (1 - s)) t)).re ↔ s.re = 1 / 2 := by
  rw [station_share_quanta, station_share_quanta, Complex.re_mul_ofReal, Complex.re_mul_ofReal,
    Complex.sub_re, Complex.one_re]
  constructor
  · intro h
    have := mul_right_cancel₀ hQ h
    linarith
  · intro h; rw [h]; ring

/-- (E0c) station and window mirror `−conj s` carry equal real shares exactly on `re s = 0` -/
theorem window_equal_real_shares_iff (t : ℕ) (hQ : realQ t ≠ 0) :
    (Conservation.quanta (Conservation.board (costAt s) t)).re
      = (Conservation.quanta (Conservation.board (costAt (-conj s)) t)).re ↔ s.re = 0 := by
  rw [station_share_quanta, station_share_quanta, Complex.re_mul_ofReal, Complex.re_mul_ofReal,
    Complex.neg_re, Complex.conj_re]
  constructor
  · intro h
    have := mul_right_cancel₀ hQ h
    linarith
  · intro h; rw [h]; ring

/-! ## (E1) The board's reflection, normalized per flip -/

/-- (E1) the board's pairing, divided by `√2` once per flip, is its own inverse -/
theorem normalized_involution (t : ℕ) (f : List Bool → ℝ) (a : List Bool) (ha : a.length = t) :
    (Real.sqrt 2 ^ t)⁻¹ * BoardDuality.T t (fun b => (Real.sqrt 2 ^ t)⁻¹ * BoardDuality.T t f b) a
      = f a := by
  have hT : BoardDuality.T t (fun b => (Real.sqrt 2 ^ t)⁻¹ * BoardDuality.T t f b) a
      = (Real.sqrt 2 ^ t)⁻¹ * BoardDuality.T t (BoardDuality.T t f) a := by
    have := BoardDuality.T_lin t (Real.sqrt 2 ^ t)⁻¹ 0 (BoardDuality.T t f) (BoardDuality.T t f) a
    simp only [zero_mul, add_zero] at this
    exact this
  have h2 : (Real.sqrt 2 ^ t) * (Real.sqrt 2 ^ t) = 2 ^ t := by
    rw [← mul_pow, Real.mul_self_sqrt (by norm_num)]
  have hne : Real.sqrt 2 ^ t ≠ 0 := pow_ne_zero _ (Real.sqrt_ne_zero'.mpr (by norm_num))
  rw [hT, BoardDuality.T_T t f a ha, ← mul_assoc, ← mul_assoc, ← mul_inv, h2,
    inv_mul_cancel₀ (pow_ne_zero _ two_ne_zero), one_mul]

/-! ## (E3) The exchange: the half moved to the object's side -/

/-- (E3) `e^(s·u) = e^(u/2) · e^((s − 1/2)·u)` -/
theorem exp_split (u : ℝ) :
    Complex.exp (s * u) = Complex.exp ((u : ℂ) / 2) * Complex.exp ((s - 1 / 2) * u) := by
  rw [← Complex.exp_add]; ring_nf

/-- (E3) `e^(u/2)` is the square root of the level's count `e^u` -/
theorem exp_half_is_sqrt (u : ℝ) : Real.exp (u / 2) = Real.sqrt (Real.exp u) := Real.exp_half u

/-- (E3) Planck's integral with the half on the object's side -/
theorem planck_half_moved :
    ∫ u : ℝ, Complex.exp (s * u) * PlanckIntegral.fermi (Real.exp u)
      = ∫ u : ℝ, Complex.exp ((s - 1 / 2) * u)
          * (((Real.sqrt (Real.exp u) : ℝ) : ℂ) * PlanckIntegral.fermi (Real.exp u)) := by
  congr 1
  funext u
  rw [exp_split, ← exp_half_is_sqrt, Complex.ofReal_exp]
  push_cast; ring

/-- (E3) the reflection `s ↦ 1 − s` is `u ↦ −u` on the remaining integrand -/
theorem reflection_in_u (h : ℝ → ℂ) :
    ∫ u : ℝ, Complex.exp (((1 - s) - 1 / 2) * u) * h u
      = ∫ u : ℝ, Complex.exp ((s - 1 / 2) * u) * h (-u) := by
  rw [← MeasureTheory.integral_neg_eq_self]
  congr 1
  funext u
  congr 2
  push_cast; ring

/-- (E3) the theta kernel weighted by the fourth root of the level's count is even in `u` -/
theorem theta_even (u : ℝ) :
    Real.exp (u / 4) * HurwitzZeta.evenKernel 0 (Real.exp u)
      = Real.exp (-u / 4) * HurwitzZeta.evenKernel 0 (Real.exp (-u)) := by
  have hx := Real.exp_pos u
  have h := theta_law (Real.exp u) hx
  rw [one_div, ← Real.exp_neg] at h
  rw [h, ← Real.exp_mul, ← mul_assoc, ← Real.exp_add]
  congr 2; ring

/-! ## (E4) The open line with the half on the object's side (a restatement) -/

/-- (E4) `RiemannHypothesis` with the half moved onto the object: a restatement of
`Tie.riemannHypothesis_iff_level_one` by `planck_half_moved` -/
theorem riemannHypothesis_iff_half_moved :
    RiemannHypothesis ↔
      ∀ x : Nat_L 1, 1 / 2 < (complexEquivLevelOne.symm x).re →
        (complexEquivLevelOne.symm x).re < 1 →
          ∫ u : ℝ, Complex.exp ((complexEquivLevelOne.symm x - 1 / 2) * u)
              * (((Real.sqrt (Real.exp u) : ℝ) : ℂ) * PlanckIntegral.fermi (Real.exp u)) ≠ 0 := by
  rw [Tie.riemannHypothesis_iff_level_one]
  refine forall_congr' fun x => ?_
  rw [planck_half_moved]

end Reflection
end Traditional
end InformationTheory
