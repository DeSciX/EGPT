-- EGPT — Electronic Graph Paper Theory
-- Copyright (C) 2026 Essam Abadir
-- Licensed under the DeSciX Community Source Code License (DCSL) v1.0.
-- See LICENSE and DeSciX_Community_License_v1.pdf in the repository root.
-- Provided WITHOUT ANY WARRANTY. See the DCSL for details.

module

public import InformationTheory.Traditional.EntropyNumber.Complex
public import InformationTheory.Traditional.RiemannZeta.ZetaBoard
public import InformationTheory.Traditional.RiemannZeta.PlanckZeta
public import InformationTheory.Traditional.RiemannZeta.ModesInStrip
public import InformationTheory.Traditional.RiemannZeta.PlanckIntegral
public import InformationTheory.Traditional.RiemannZeta.EqualParts

/-!
# Traditional: the whole-number statement and Mathlib's, read one level up (what compiles)

This file holds what compiled of an experiment: is Mathlib's `RiemannHypothesis` the whole-number
statement read one level up, as the fluid law was carried up by a window and an exact restriction
identity? Nothing here states or proves `RiemannHypothesisWN → RiemannHypothesis`. Every statement
below compiles with nothing assumed; none takes a hypothesis about the zeros (the transport of
`ModesInStrip.riemannHypothesis_iff_once` takes a continuation `E` as a parameter, as that theorem does).

(C1) THE WINDOWS. A mode at depth `t` is `mode t s p = ∑_{k < 2^t} (p^(−s))^k`; a window is a finite
set `S` of modes, `window S t s = ∏_{p ∈ S} mode t s p`.
* `windows_tend`: right of 1 the windows tend to `ζ(s) / ζ(2^t·s)` (`ZetaBoard.modes_product`, as a limit over the
  finite sets of modes).
* `window_zero_on_line`: every zero of every window has real part 0.
* `window_real_ge`, `windows_unbounded`, `windows_no_limit`: at a real point `σ ≤ 1` (so at every
  real point of the strip) the windows are unbounded on every cofinal family of finite sets, and
  `mode t σ` has no product: the windows have no limit there.
(C4) WHERE THEY STOP. `once_not_summable`, `strip_split`, `log_modes_not_summable`,
`planck_formula_off`: at a real point `1/2 < σ ≤ 1` the families taken twice and more sum
(`ModesInStrip.twice_and_up_summable`) and the families taken once do not; the Euler log-sum does not sum, so the log-form formula
`PlanckZeta.planck σ` reads `exp 0 = 1` there (Mathlib's `tsum` of a non-summable family is `0`).
(C2) THE SHARE. `stationShare_eq_re`: the station's share of the information in the whole weight
`e^u = e^(s·u)·e^((1−s)·u)` is `re s`, exactly, for every `u ≠ 0`. `varQ_two_ne_zero`.
`riemannHypothesis_iff_share`: `RiemannHypothesis` holds exactly when at every zero in the strip the
station's share equals the quanta's share on a board with spread (both directions).
(C3) THE LEVELS OF THE PLANE. `riemannHypothesis_iff_level_one`, `riemannHypothesis_iff_once_level_one`:
`PlanckIntegral.riemannHypothesis_iff_planck_integral` and `ModesInStrip.riemannHypothesis_iff_once` transported across `complexEquivLevelOne : ℂ ≃ Nat_L 1`.

Mathlib's reals and analysis are used; statements print `Classical.choice`.
-/

@[expose] public section

namespace InformationTheory
namespace Traditional
namespace Tie

open Finset Filter Topology ComplexConstructible

/-! ## (C1) The windows of the all-modes object -/

/-- the mode of the prime `p` at depth `t`: its quanta `0 … 2^t − 1` at the weight `p^(−s·k)` -/
noncomputable def mode (t : ℕ) (s : ℂ) (p : Nat.Primes) : ℂ :=
  ∑ k ∈ range (2 ^ t), (((p : ℕ) : ℂ) ^ (-s)) ^ k

/-- a window: a finite set of modes at depth `t`, their product -/
noncomputable def window (S : Finset Nat.Primes) (t : ℕ) (s : ℂ) : ℂ :=
  ∏ p ∈ S, mode t s p

/-- (C1) right of 1 the windows tend to the all-modes object `ζ(s) / ζ(2^t·s)` -/
theorem windows_tend (t : ℕ) {s : ℂ} (hs : 1 < s.re) :
    Tendsto (fun S : Finset Nat.Primes => window S t s) atTop
      (𝓝 (riemannZeta s / riemannZeta (((2 ^ t : ℕ) : ℂ) * s))) := by
  have h := ZetaBoard.modes_product t hs
  unfold HasProd at h
  rw [SummationFilter.unconditional_filter] at h
  exact h

/-- (C1) every zero of every window has real part 0 -/
theorem window_zero_on_line (S : Finset Nat.Primes) (t : ℕ) (s : ℂ) (h : window S t s = 0) :
    s.re = 0 := by
  obtain ⟨p, -, h0⟩ := Finset.prod_eq_zero_iff.mp h
  refine ZetaBoard.finite_modes_zero_on_line {(p : ℕ)} ?_ t s ?_
  · intro q hq
    rw [Finset.mem_singleton] at hq
    rw [hq]
    exact p.prop.one_lt
  · rw [Finset.prod_singleton]
    exact h0

/-- a mode's weight at a real point is a real number -/
theorem weight_real (p : Nat.Primes) (σ : ℝ) :
    ((p : ℕ) : ℂ) ^ (-(σ : ℂ)) = ((((p : ℕ) : ℝ) ^ (-σ) : ℝ) : ℂ) := by
  rw [Complex.ofReal_cpow (Nat.cast_nonneg _), Complex.ofReal_neg, Complex.ofReal_natCast]

theorem window_real (S : Finset Nat.Primes) (t : ℕ) (σ : ℝ) :
    window S t σ = ((∏ p ∈ S, ∑ k ∈ range (2 ^ t), (((p : ℕ) : ℝ) ^ (-σ)) ^ k : ℝ) : ℂ) := by
  unfold window mode
  rw [Complex.ofReal_prod]
  refine Finset.prod_congr rfl fun p _ => ?_
  rw [Complex.ofReal_sum]
  refine Finset.sum_congr rfl fun k _ => ?_
  rw [weight_real, Complex.ofReal_pow]

theorem mode_real_ge (t : ℕ) (ht : 1 ≤ t) (σ : ℝ) (p : Nat.Primes) :
    1 + ((p : ℕ) : ℝ) ^ (-σ) ≤ ∑ k ∈ range (2 ^ t), (((p : ℕ) : ℝ) ^ (-σ)) ^ k := by
  have h2 : 2 ≤ 2 ^ t := by
    calc 2 = 2 ^ 1 := rfl
      _ ≤ 2 ^ t := Nat.pow_le_pow_right (by norm_num) ht
  have hsub : range 2 ⊆ range (2 ^ t) := Finset.range_subset_range.mpr h2
  have h := Finset.sum_le_sum_of_subset_of_nonneg (f := fun k => (((p : ℕ) : ℝ) ^ (-σ)) ^ k) hsub
    (fun k _ _ => pow_nonneg (Real.rpow_nonneg (Nat.cast_nonneg _) _) k)
  simpa [Finset.sum_range_succ] using h

/-- (C1) a window at a real point is at least one plus the sum of its weights -/
theorem window_real_ge (t : ℕ) (ht : 1 ≤ t) (σ : ℝ) (S : Finset Nat.Primes) :
    1 + ∑ p ∈ S, ((p : ℕ) : ℝ) ^ (-σ)
      ≤ ∏ p ∈ S, ∑ k ∈ range (2 ^ t), (((p : ℕ) : ℝ) ^ (-σ)) ^ k := by
  classical
  induction S using Finset.induction_on with
  | empty => simp
  | insert p S hp ih =>
    rw [Finset.sum_insert hp, Finset.prod_insert hp]
    have h1 := mode_real_ge t ht σ p
    have ha : 0 ≤ ((p : ℕ) : ℝ) ^ (-σ) := Real.rpow_nonneg (Nat.cast_nonneg _) _
    have hs : 0 ≤ ∑ q ∈ S, ((q : ℕ) : ℝ) ^ (-σ) :=
      Finset.sum_nonneg (fun q _ => Real.rpow_nonneg (Nat.cast_nonneg _) _)
    nlinarith [mul_le_mul h1 ih (by linarith) (by linarith), mul_nonneg ha hs]

/-- (C1) at a real point `σ ≤ 1` the windows are unbounded above every finite set of modes -/
theorem windows_unbounded {σ : ℝ} (hσ : σ ≤ 1) {t : ℕ} (ht : 1 ≤ t) (M : ℝ)
    (S0 : Finset Nat.Primes) : ∃ S : Finset Nat.Primes, S0 ⊆ S ∧ M < ‖window S t σ‖ := by
  have hns : ¬ Summable (fun p : Nat.Primes => ((p : ℕ) : ℝ) ^ (-σ)) := by
    rw [Nat.Primes.summable_rpow]
    exact not_lt.mpr (by linarith)
  have hex : ∃ S' : Finset Nat.Primes, M < ∑ p ∈ S', ((p : ℕ) : ℝ) ^ (-σ) := by
    by_contra hc
    push Not at hc
    exact hns (summable_of_sum_le (fun p => Real.rpow_nonneg (Nat.cast_nonneg _) _) hc)
  obtain ⟨S', hS'⟩ := hex
  refine ⟨S0 ∪ S', Finset.subset_union_left, ?_⟩
  have hmono : ∑ p ∈ S', ((p : ℕ) : ℝ) ^ (-σ) ≤ ∑ p ∈ S0 ∪ S', ((p : ℕ) : ℝ) ^ (-σ) :=
    Finset.sum_le_sum_of_subset_of_nonneg Finset.subset_union_right
      (fun p _ _ => Real.rpow_nonneg (Nat.cast_nonneg _) _)
  have hge := window_real_ge t ht σ (S0 ∪ S')
  have hs0 : 0 ≤ ∑ p ∈ S0 ∪ S', ((p : ℕ) : ℝ) ^ (-σ) :=
    Finset.sum_nonneg (fun q _ => Real.rpow_nonneg (Nat.cast_nonneg _) _)
  rw [window_real, Complex.norm_real, Real.norm_of_nonneg (by linarith)]
  linarith

/-- (C1) at a real point `σ ≤ 1` the windows have no limit: `mode t σ` has no product -/
theorem windows_no_limit {σ : ℝ} (hσ : σ ≤ 1) {t : ℕ} (ht : 1 ≤ t) :
    ¬ ∃ L : ℂ, HasProd (mode t σ) L := by
  rintro ⟨L, hL⟩
  unfold HasProd at hL
  rw [SummationFilter.unconditional_filter] at hL
  have hn := hL.norm
  have hev := (tendsto_order.1 hn).2 (‖L‖ + 1) (by linarith)
  obtain ⟨S0, hS0⟩ := Filter.eventually_atTop.1 hev
  obtain ⟨S, hsub, hS⟩ := windows_unbounded hσ ht (‖L‖ + 1) S0
  have h1 : ‖window S t σ‖ < ‖L‖ + 1 := hS0 S hsub
  linarith

/-! ## (C4) Where the windows stop: the families taken once -/

/-- (C4) at a real point `σ ≤ 1` the families taken once do not sum -/
theorem once_not_summable {σ : ℝ} (hσ : σ ≤ 1) :
    ¬ Summable (fun p : Nat.Primes => ((p : ℕ) : ℂ) ^ (-(σ : ℂ))) := by
  simp only [weight_real]
  rw [Complex.summable_ofReal, Nat.Primes.summable_rpow]
  exact not_lt.mpr (by linarith)

/-- (C4) at a real point `1/2 < σ ≤ 1`: the families taken twice and more sum, the families taken
once do not -/
theorem strip_split {σ : ℝ} (h12 : 1 / 2 < σ) (h1 : σ ≤ 1) :
    Summable (fun p : Nat.Primes =>
        -Complex.log (1 - ((p : ℕ) : ℂ) ^ (-(σ : ℂ))) - ((p : ℕ) : ℂ) ^ (-(σ : ℂ))) ∧
      ¬ Summable (fun p : Nat.Primes => ((p : ℕ) : ℂ) ^ (-(σ : ℂ))) :=
  ⟨ModesInStrip.twice_and_up_summable (by rw [Complex.ofReal_re]; exact h12), once_not_summable h1⟩

/-- (C4) at a real point `1/2 < σ ≤ 1` the Euler log-sum over all the families does not sum -/
theorem log_modes_not_summable {σ : ℝ} (h12 : 1 / 2 < σ) (h1 : σ ≤ 1) :
    ¬ Summable (fun p : Nat.Primes => -Complex.log (1 - ((p : ℕ) : ℂ) ^ (-(σ : ℂ)))) := by
  intro h
  obtain ⟨hr, ho⟩ := strip_split h12 h1
  exact ho ((h.sub hr).congr fun p => by ring)

/-- (C4) the log-form formula of Planck's law reads `1` at a real point `1/2 < σ ≤ 1` -/
theorem planck_formula_off {σ : ℝ} (h12 : 1 / 2 < σ) (h1 : σ ≤ 1) : PlanckZeta.planck σ = 1 := by
  unfold PlanckZeta.planck
  rw [tsum_eq_zero_of_not_summable (log_modes_not_summable h12 h1), Complex.exp_zero]

/-! ## (C2) The share -/

/-- the station's share of the information in the whole weight `e^u`, at `s` -/
noncomputable def stationShare (s : ℂ) (u : ℝ) : ℝ :=
  Real.log ‖Complex.exp (s * u)‖
    / (Real.log ‖Complex.exp (s * u)‖ + Real.log ‖Complex.exp ((1 - s) * u)‖)

/-- (C2) the station's share of the weight's information is the real part, exactly -/
theorem stationShare_eq_re (s : ℂ) {u : ℝ} (hu : u ≠ 0) : stationShare s u = s.re := by
  unfold stationShare
  rw [Complex.norm_exp, Complex.norm_exp, Real.log_exp, Real.log_exp]
  have e1 : (s * u).re = s.re * u := by simp
  have e2 : ((1 - s) * u).re = (1 - s.re) * u := by simp
  rw [e1, e2, show s.re * u + (1 - s.re) * u = u by ring, mul_div_assoc, div_self hu, mul_one]

/-- (C2) the board of two levels has spread -/
theorem varQ_two_ne_zero : Waypoint.varQ 2 ≠ 0 := by
  have hl : 0 < Real.log 2 := Real.log_pos one_lt_two
  have e : Waypoint.varQ 2 = Real.log 2 ^ 2 / 4 := by
    simp [Waypoint.varQ, Waypoint.meanQ, Waypoint.quantaInfo, Finset.sum_range_succ]
    ring
  rw [e]
  positivity

/-- (C2) `RiemannHypothesis` holds exactly when, at every zero of ζ in the strip, the station's share
of the weight's information equals the quanta's share of the spread on a board with spread -/
theorem riemannHypothesis_iff_share :
    RiemannHypothesis ↔
      ∀ s : ℂ, 0 < s.re → s.re < 1 → riemannZeta s = 0 →
        ∃ t : ℕ, Waypoint.varQ t ≠ 0 ∧ ∀ u : ℝ, u ≠ 0 →
          stationShare s u = Waypoint.varQ t / (Waypoint.varQ t + EqualParts.varM t) := by
  constructor
  · intro hRH s h0 h1 hz
    have hl := hRH s hz (PlanckIntegral.not_trivial_of_re_pos h0)
      (fun e => by rw [e] at h1; simp at h1)
    refine ⟨2, varQ_two_ne_zero, fun u hu => ?_⟩
    rw [stationShare_eq_re s hu, EqualParts.share_half 2 varQ_two_ne_zero, hl]
  · intro hP
    rw [ModesInStrip.rh_iff_no_zero_right]
    intro s h12 h1 hz
    obtain ⟨t, ht, hsh⟩ := hP s (by linarith) h1 hz
    have h := hsh 1 one_ne_zero
    rw [stationShare_eq_re s one_ne_zero, EqualParts.share_half t ht] at h
    linarith

/-! ## (C3) The levels of the plane -/

/-- (C3) `PlanckIntegral.riemannHypothesis_iff_planck_integral` on level-one numbers: `RiemannHypothesis` holds exactly when Planck's integral
over the real line is not zero at any level-one number whose point is strictly between 1/2 and 1 -/
theorem riemannHypothesis_iff_level_one :
    RiemannHypothesis ↔
      ∀ x : Nat_L 1, 1 / 2 < (complexEquivLevelOne.symm x).re →
        (complexEquivLevelOne.symm x).re < 1 →
          ∫ u : ℝ, Complex.exp (complexEquivLevelOne.symm x * u) * PlanckIntegral.fermi (Real.exp u)
            ≠ 0 := by
  rw [PlanckIntegral.riemannHypothesis_iff_planck_integral]
  constructor
  · intro h x
    exact h _
  · intro h s
    have h' := h (complexEquivLevelOne s)
    rwa [Equiv.symm_apply_apply] at h'

/-- (C3) `ModesInStrip.riemannHypothesis_iff_once` on level-one numbers -/
theorem riemannHypothesis_iff_once_level_one {E : ℂ → ℂ} (hE : DifferentiableOn ℂ E ModesInStrip.U)
    (hEs : ∀ s : ℂ, 1 < s.re → E s = Complex.exp (∑' p : Nat.Primes, ((p : ℕ) : ℂ) ^ (-s))) :
    RiemannHypothesis ↔
      ∀ x : Nat_L 1, 1 / 2 < (complexEquivLevelOne.symm x).re →
        (complexEquivLevelOne.symm x).re < 1 → E (complexEquivLevelOne.symm x) ≠ 0 := by
  rw [ModesInStrip.riemannHypothesis_iff_once hE hEs]
  constructor
  · intro h x
    exact h _
  · intro h s
    have h' := h (complexEquivLevelOne s)
    rwa [Equiv.symm_apply_apply] at h'

end Tie
end Traditional
end InformationTheory
