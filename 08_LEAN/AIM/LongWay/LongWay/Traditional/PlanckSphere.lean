-- EGPT — Electronic Graph Paper Theory
-- Copyright (C) 2026 Essam Abadir
-- Licensed under the DeSciX Community Source Code License (DCSL) v1.0.
-- See LICENSE and DeSciX_Community_License_v1.pdf in the repository root.
-- Provided WITHOUT ANY WARRANTY. See the DCSL for details.

module

public import LongWay.Fluid.ThermalJoin
public import InformationTheory.Traditional.RiemannZeta.PlanckIntegral
public import InformationTheory.Traditional.RiemannZeta.Waypoint
public import LongWay.Traditional.WallTerms
public import Mathlib.Data.Nat.Choose.Bounds
public import Mathlib.Analysis.SpecialFunctions.ImproperIntegrals
public import Mathlib.Analysis.SpecialFunctions.Integrals.Basic

/-!
# Traditional: Planck's law from the paper's derivation, lifted to the sphere; the unit is the classical law

The paper (`Blackbody Bus Station`, addendum: N boxes, M indistinguishable units,
`W = C(N + M − 1, M)`) reads the level off one more unit, `e^(μ/kT) = 1 + N/M`, gets the mean
energy of a mode `μ/(e^(μ/kT) − 1)`, and multiplies by the shell of a sphere in mode space. Here
the occupancy is `bose x = 1/(e^x − 1)` at the level `x > 0`, the shell of the sphere of
dimension `s` is `x^(s−1)`, and the classical law's one unit per mode is the term `1/x`.

## Main statements
* (Q1) THE STEP, EXACT. `exp_eq_one_add` (`e^x = 1 + 1/bose x`), `level_ratio`, `step_ratio`
  and `step_level`
  (the level of `ThermalJoin.planck_step`'s ratio: `bose x · N = M + 1`), `bose_hasSum` (the
  rides `bose x = Σ_{k ≥ 1} e^(−k x)`).
* (Q2) THE LEVEL IS THE MODE'S INFORMATION. `level_is_mode_info`: at `x = modesInfo t k`,
  `e^x = 2^t / C(t,k)`, `bose x · (2^t − C(t,k)) = C(t,k)`, `x = t log 2 − quantaInfo t k`.
* (Q3) THE FERMI LIFT INSIDE IT. `bose_exchange` (`bose x − 2 bose (2x) = occ x`),
  `unit_exchange` (`1/x − 2 · 1/(2x) = 0`), `sphere_exchange`; summed over the sphere:
  `mellin_exchange`, `fermi_lift_sphere` (right of 1), `fermi_lift_strip` (in the strip, the unit
  carried).
* (Q4) THE SPHERE SUM, right of 1. `mellin_bose`, `sphere_sum`: `∫_{x>0} x^(s−1) bose x = Γ(s) ζ(s)`.
* (Q5) THE SPHERE SUM IN THE STRIP, THE UNIT CARRIED. `sphere_split` (right of 1: below the level 1
  (occupancy − unit), plus `1/(s − 1)`, plus above), `unit_below`, `unit_above`,
  `unit_above_integral`, `sphere_split_right_of_zero` (the split for every `s` right of 0,
  `s ≠ 1`, by the identity theorem on `PlanckIntegral.Cp`, `Cm`), `sphere_strip_split`,
  `sphere_strip`: `∫_{x>0} x^(s−1) (bose x − 1/x) = Γ(s) ζ(s)` for `0 < re s < 1`.
* (Q6) THE BALANCE (restatements). `zeta_zero_iff_sphere`, `sphere_zero_pair`.
* (Q7) THE TWO DRESSES ARE ONE. `sphere_completed`, `sphere_standing`: `Γℝ(s)` times the sphere sum
  is `Γ(s)` times `WallTerms.balance_cosh`'s standing-wave sum.

Mathlib's reals and analysis are used as transports (`hasSum_mellin`,
`zeta_eq_tsum_one_div_nat_add_one_cpow`, `mellin_comp_mul_left`, `integral_cpow`,
`integral_Ioi_cpow_of_lt`, `mellinConvergent_of_isBigO_rpow(_exp)`,
`mellin_differentiableAt_of_isBigO_rpow_exp`, `AnalyticOnNhd.eqOn_of_preconnected_of_eventuallyEq`,
`riemannZeta_def_of_ne_zero`); the growth conditions they need are separate side lemmas.
Statements print `Classical.choice`. Nothing here states or proves
`RiemannHypothesisWN → RiemannHypothesis`, and nothing takes a hypothesis about the zeros.
-/

@[expose] public section

namespace InformationTheory
namespace Traditional
namespace PlanckSphere

open Set MeasureTheory Filter Asymptotics

/-! ## (Q1) The step, exact -/

/-- the paper's occupancy of a mode at the level `x`: `1 / (e^x − 1)` -/
noncomputable def bose (x : ℝ) : ℝ := 1 / (Real.exp x - 1)

/-- its cast to `ℂ` -/
noncomputable def boseC (x : ℝ) : ℂ := ((bose x : ℝ) : ℂ)

theorem exp_gt_one {x : ℝ} (hx : 0 < x) : 1 < Real.exp x := by
  have := Real.exp_lt_exp.mpr hx
  rwa [Real.exp_zero] at this

theorem exp_sub_one_pos {x : ℝ} (hx : 0 < x) : 0 < Real.exp x - 1 :=
  sub_pos.mpr (exp_gt_one hx)

/-- (Q1) the level read off the occupancy: `e^x = 1 + 1 / bose x`. The paper reaches the same
line through Stirling's approximation and `1/T = dS/dU`; here it is the exact ratio, with no
Stirling and no derivative (the count's step, `step_ratio`, is the same ratio in whole numbers) -/
theorem exp_eq_one_add (x : ℝ) : Real.exp x = 1 + 1 / bose x := by
  rw [bose, one_div_one_div]
  ring

/-- (Q1) the level of a ratio: at `x = log (b / q)`, `e^x = 1 + (b − q)/q` and
`bose x · (b − q) = q` -/
theorem level_ratio {b q : ℝ} (hq : 0 < q) (hqb : q < b) :
    Real.exp (Real.log (b / q)) = 1 + (b - q) / q
      ∧ bose (Real.log (b / q)) * (b - q) = q := by
  have hb : 0 < b / q := div_pos (hq.trans hqb) hq
  have hbq : b - q ≠ 0 := (sub_pos.mpr hqb).ne'
  have e : b / q - 1 = (b - q) / q := by field_simp
  refine ⟨?_, ?_⟩
  · rw [Real.exp_log hb]
    field_simp
    ring
  · rw [bose, Real.exp_log hb, e, one_div_div, div_mul_cancel₀ _ hbq]

/-- (Q1) the count's step is the ratio budget over quanta (`ThermalJoin.planck_step`, divided) -/
theorem step_ratio (N M : ℕ) :
    (((N + M + 1).choose (M + 1) : ℕ) : ℝ) / (((N + M).choose M : ℕ) : ℝ)
      = ((N : ℝ) + M + 1) / ((M : ℝ) + 1) := by
  have h : (((N + M + 1).choose (M + 1) : ℕ) : ℝ) * ((M : ℝ) + 1)
      = (((N + M).choose M : ℕ) : ℝ) * ((N : ℝ) + M + 1) := by
    exact_mod_cast Physics.ThermalJoin.planck_step N M
  have hc : (((N + M).choose M : ℕ) : ℝ) ≠ 0 := by
    exact_mod_cast (Nat.choose_pos (by omega : M ≤ N + M)).ne'
  have hm : ((M : ℝ) + 1) ≠ 0 := by positivity
  rw [div_eq_div_iff hc hm]
  linear_combination h

/-- (Q1) THE STEP AT ITS LEVEL. At the level `x = log` of the count's step,
`e^x = 1 + N/(M + 1)` and `bose x · N = M + 1`: budget `N + M + 1`, quanta `M + 1` -/
theorem step_level (N M : ℕ) (hN : 0 < N) :
    Real.exp (Real.log ((((N + M + 1).choose (M + 1) : ℕ) : ℝ) / (((N + M).choose M : ℕ) : ℝ)))
        = 1 + (N : ℝ) / ((M : ℝ) + 1)
      ∧ bose (Real.log ((((N + M + 1).choose (M + 1) : ℕ) : ℝ) / (((N + M).choose M : ℕ) : ℝ)))
          * N = (M : ℝ) + 1 := by
  rw [step_ratio]
  have hN' : (0 : ℝ) < N := by exact_mod_cast hN
  have hm : (0 : ℝ) < (M : ℝ) + 1 := by positivity
  have h := level_ratio hm (show (M : ℝ) + 1 < (N : ℝ) + M + 1 by linarith)
  rw [show (N : ℝ) + M + 1 - ((M : ℝ) + 1) = N by ring] at h
  exact h

/-- (Q1) THE RIDES: `bose x = Σ_{k ≥ 1} e^(−k x)` -/
theorem bose_hasSum {x : ℝ} (hx : 0 < x) :
    HasSum (fun n : ℕ => Real.exp (-((n : ℝ) + 1) * x)) (bose x) := by
  have hr0 : 0 ≤ Real.exp (-x) := (Real.exp_pos _).le
  have hr1 : Real.exp (-x) < 1 := by
    have := Real.exp_lt_exp.mpr (show -x < 0 by linarith)
    rwa [Real.exp_zero] at this
  have h := (hasSum_geometric_of_lt_one hr0 hr1).mul_left (Real.exp (-x))
  convert h using 1
  · funext n
    rw [← Real.exp_natCast_mul, ← Real.exp_add]
    congr 1
    ring
  · have hE := exp_sub_one_pos hx
    have hE0 : Real.exp x ≠ 0 := (Real.exp_pos x).ne'
    have e : 1 - Real.exp (-x) = (Real.exp x - 1) / Real.exp x := by
      rw [Real.exp_neg]
      field_simp
    rw [bose, e, inv_div, Real.exp_neg]
    field_simp

theorem boseC_hasSum {t : ℝ} (ht : 0 < t) :
    HasSum (fun n : ℕ => (1 : ℂ) * ((Real.exp (-((n : ℝ) + 1) * t) : ℝ) : ℂ)) (boseC t) := by
  have h := Complex.ofRealCLM.hasSum (bose_hasSum ht)
  simp only [Complex.ofRealCLM_apply] at h
  convert h using 1
  · funext n
    rw [one_mul]
  · rfl

/-! ## (Q2) The level is the mode's information -/

/-- (Q2) THE LEVEL IS THE MODE'S INFORMATION. At the level `x = modesInfo t k`
(budget `2^t`, quanta `C(t,k)`): `e^x = 2^t / C(t,k) = 1 + (2^t − C(t,k)) / C(t,k)`,
`bose x · (2^t − C(t,k)) = C(t,k)`, and `x = t · log 2 − quantaInfo t k` -/
theorem level_is_mode_info (t k : ℕ) (hk : k ≤ t) (ht : 0 < t) :
    Real.exp (Waypoint.modesInfo t k) = (2 : ℝ) ^ t / (t.choose k : ℝ)
      ∧ Real.exp (Waypoint.modesInfo t k) = 1 + ((2 : ℝ) ^ t - t.choose k) / (t.choose k : ℝ)
      ∧ bose (Waypoint.modesInfo t k) * ((2 : ℝ) ^ t - t.choose k) = t.choose k
      ∧ Waypoint.modesInfo t k = t * Real.log 2 - Waypoint.quantaInfo t k := by
  have hc : (0 : ℝ) < t.choose k := by exact_mod_cast Nat.choose_pos hk
  have hlt : (t.choose k : ℝ) < (2 : ℝ) ^ t := by exact_mod_cast Nat.choose_lt_two_pow t k ht
  obtain ⟨e1, e2⟩ := level_ratio hc hlt
  refine ⟨?_, e1, e2, Waypoint.modes_eq t k hk⟩
  rw [Waypoint.modesInfo, Real.exp_log (div_pos (by positivity) hc)]

/-! ## (Q3) The fermi lift inside it -/

/-- (Q3) the occupancies: `bose x − 2 · bose (2x) = 1 / (e^x + 1)` -/
theorem bose_exchange {x : ℝ} (hx : 0 < x) :
    bose x - 2 * bose (2 * x) = PlanckIntegral.occ x := by
  have h1 := (exp_sub_one_pos hx).ne'
  have h2 : Real.exp x + 1 ≠ 0 := by positivity
  have h3 : Real.exp x * Real.exp x - 1 ≠ 0 := by
    rw [show Real.exp x * Real.exp x - 1 = (Real.exp x - 1) * (Real.exp x + 1) by ring]
    exact mul_ne_zero h1 h2
  unfold bose PlanckIntegral.occ
  rw [show Real.exp (2 * x) = Real.exp x * Real.exp x by rw [two_mul, Real.exp_add],
    mul_one_div, div_sub_div _ _ h1 h3, div_eq_div_iff (mul_ne_zero h1 h3) h2]
  ring

/-- (Q3) the classical unit drops out of the exchange: `1/x − 2 · (1/(2x)) = 0` -/
theorem unit_exchange (x : ℝ) : 1 / x - 2 * (1 / (2 * x)) = 0 := by
  rw [mul_one_div, div_mul_eq_div_div, div_self two_ne_zero, sub_self]

/-- (Q3) THE FERMI LIFT IS THE PAPER'S OCCUPANCY WITH THE UNIT CANCELLED BY THE EXCHANGE -/
theorem sphere_exchange {x : ℝ} (hx : 0 < x) :
    (bose x - 1 / x) - 2 * (bose (2 * x) - 1 / (2 * x)) = PlanckIntegral.occ x := by
  linear_combination bose_exchange hx - unit_exchange x

/-- the integrand of the strip: Planck's occupancy less the classical unit, cast to `ℂ` -/
noncomputable def sphereC (x : ℝ) : ℂ := ((bose x - 1 / x : ℝ) : ℂ)

/-- the exchange summed over the sphere: if `fermi = f − 2 f(2·)` on the levels, then the
sphere sum of fermi is `(1 − 2^(1−s))` times the sphere sum of `f` -/
theorem mellin_exchange {f : ℝ → ℂ} {s : ℂ} (hf : MellinConvergent f s)
    (h : ∀ t : ℝ, 0 < t → PlanckIntegral.fermi t = f t - 2 * f (2 * t)) :
    mellin PlanckIntegral.fermi s = (1 - 2 ^ (1 - s)) * mellin f s := by
  have h2 : MellinConvergent (fun t => f (2 * t)) s :=
    (MellinConvergent.comp_mul_left two_pos).mpr hf
  have e1 : mellin PlanckIntegral.fermi s = mellin (fun t => f t - 2 * f (2 * t)) s := by
    unfold mellin
    exact setIntegral_congr_fun measurableSet_Ioi (fun t ht => by simp only; rw [h t ht])
  have e2 : mellin (fun t => f t - 2 * f (2 * t)) s
      = mellin f s - 2 * mellin (fun t => f (2 * t)) s := by
    unfold mellin
    rw [← integral_const_mul, ← integral_sub hf (Integrable.const_mul h2 2)]
    refine setIntegral_congr_fun measurableSet_Ioi (fun t _ => ?_)
    simp only [smul_eq_mul]
    ring
  have e3 : (2 : ℂ) ^ (1 - s) = 2 * 2 ^ (-s) := by
    rw [sub_eq_add_neg, Complex.cpow_add _ _ two_ne_zero, Complex.cpow_one]
  rw [e1, e2, mellin_comp_mul_left f s two_pos, e3, smul_eq_mul]
  push_cast
  ring

/-! ## Side lemmas: continuity and the growth conditions of the Mellin transports -/

theorem bose_pos {x : ℝ} (hx : 0 < x) : 0 < bose x :=
  one_div_pos.mpr (exp_sub_one_pos hx)

theorem bose_le_inv {x : ℝ} (hx : 0 < x) : bose x ≤ 1 / x := by
  have := Real.add_one_le_exp x
  exact one_div_le_one_div_of_le hx (by linarith)

theorem bose_le_exp {x : ℝ} (hx : 1 ≤ x) : bose x ≤ 2 * Real.exp (-x) := by
  have h := Real.add_one_le_exp x
  have hE := Real.exp_pos x
  rw [bose, Real.exp_neg, ← div_eq_mul_inv, div_le_div_iff₀ (by linarith) hE]
  linarith

theorem sphere_mem {x : ℝ} (hx : 0 < x) : -1 ≤ bose x - 1 / x ∧ bose x - 1 / x ≤ 0 := by
  have h1 := Real.add_one_le_exp x
  have h2 := Real.add_one_le_exp (-x)
  have hE := Real.exp_pos x
  have hm : Real.exp (-x) * Real.exp x = 1 := by rw [← Real.exp_add]; simp
  have hD := exp_sub_one_pos hx
  have hk : Real.exp x - 1 ≤ x * Real.exp x := by
    nlinarith [mul_le_mul_of_nonneg_right h2 hE.le]
  constructor
  · rw [bose, div_sub_div _ _ hD.ne' hx.ne', le_div_iff₀ (mul_pos hD hx)]
    nlinarith
  · rw [sub_nonpos]
    exact one_div_le_one_div_of_le hx (by linarith)

theorem bose_continuousOn : ContinuousOn bose (Ioi 0) := by
  intro x hx
  exact (continuousAt_const.div (Real.continuous_exp.continuousAt.sub continuousAt_const)
    (exp_sub_one_pos hx).ne').continuousWithinAt

theorem inv_continuousOn : ContinuousOn (fun x : ℝ => 1 / x) (Ioi 0) := by
  intro x hx
  exact (continuousAt_const.div continuousAt_id (ne_of_gt hx)).continuousWithinAt

theorem boseC_continuousOn : ContinuousOn boseC (Ioi 0) :=
  Complex.continuous_ofReal.comp_continuousOn bose_continuousOn

theorem sphereC_continuousOn : ContinuousOn sphereC (Ioi 0) :=
  Complex.continuous_ofReal.comp_continuousOn (bose_continuousOn.sub inv_continuousOn)

theorem indicator_locInt {f : ℝ → ℂ} {S : Set ℝ} (hS : MeasurableSet S)
    (hf : ContinuousOn f (Ioi 0)) : LocallyIntegrableOn (S.indicator f) (Ioi 0) := by
  rw [locallyIntegrableOn_iff isOpen_Ioi.isLocallyClosed]
  intro k hk hkc
  exact ((hf.mono hk).integrableOn_compact hkc).indicator hS

theorem mellin_indicator (f : ℝ → ℂ) {S : Set ℝ} (hS : MeasurableSet S) (s : ℂ) :
    mellin (S.indicator f) s = ∫ t in Ioi 0 ∩ S, (t : ℂ) ^ (s - 1) * f t := by
  have e : (fun t : ℝ => (t : ℂ) ^ (s - 1) • S.indicator f t)
      = S.indicator (fun t => (t : ℂ) ^ (s - 1) * f t) := by
    funext t
    by_cases h : t ∈ S <;> simp [Set.indicator, h]
  rw [mellin, e, setIntegral_indicator hS]

theorem cpow_mul_inv {t : ℝ} (ht : 0 < t) (s : ℂ) :
    (t : ℂ) ^ (s - 1) * ((1 / t : ℝ) : ℂ) = (t : ℂ) ^ (s - 2) := by
  have h0 : (t : ℂ) ≠ 0 := by exact_mod_cast ht.ne'
  rw [show s - 2 = (s - 1) + (-1) by ring, Complex.cpow_add _ _ h0, Complex.cpow_neg_one]
  push_cast
  ring

/-! ## (Q4) The sphere sum, right of 1 -/

theorem boseC_top : boseC =O[atTop] fun t : ℝ => Real.exp (-1 * t) :=
  Asymptotics.IsBigO.of_bound 2 (by
    filter_upwards [eventually_ge_atTop (1 : ℝ)] with t ht
    rw [boseC, Complex.norm_real, Real.norm_of_nonneg (bose_pos (by linarith)).le,
      Real.norm_of_nonneg (Real.exp_pos _).le, neg_one_mul]
    exact bose_le_exp ht)

theorem boseC_bot : boseC =O[nhdsWithin 0 (Ioi 0)] fun t : ℝ => t ^ (-(1 : ℝ)) :=
  Asymptotics.IsBigO.of_bound 1 (by
    filter_upwards [self_mem_nhdsWithin] with t ht
    have ht' : 0 < t := ht
    rw [boseC, Complex.norm_real, Real.norm_of_nonneg (bose_pos ht').le, Real.rpow_neg_one,
      Real.norm_of_nonneg (inv_nonneg.mpr ht'.le), one_mul, ← one_div]
    exact bose_le_inv ht')

theorem boseC_convergent {s : ℂ} (hs : 1 < s.re) : MellinConvergent boseC s :=
  mellinConvergent_of_isBigO_rpow_exp one_pos
    (boseC_continuousOn.locallyIntegrableOn measurableSet_Ioi) boseC_top boseC_bot hs

/-- (Q4) the rides summed term by term (`hasSum_mellin`, a transport) -/
theorem mellin_bose_series {s : ℂ} (hs : 1 < s.re) :
    HasSum (fun n : ℕ => Complex.Gamma s * 1 / (((n : ℝ) + 1 : ℝ) : ℂ) ^ s) (mellin boseC s) := by
  refine hasSum_mellin (a := fun _ : ℕ => (1 : ℂ)) (p := fun n : ℕ => (n : ℝ) + 1)
    (fun n => Or.inr (by positivity)) (by linarith) (fun t ht => boseC_hasSum ht) ?_
  have h := (summable_nat_add_iff 1).mpr (Real.summable_one_div_nat_rpow.mpr hs)
  refine h.congr fun n => ?_
  simp

/-- (Q4) THE SPHERE SUM, right of 1: `mellin bose s = Γ(s) ζ(s)` -/
theorem mellin_bose {s : ℂ} (hs : 1 < s.re) :
    mellin boseC s = Complex.Gamma s * riemannZeta s := by
  rw [← (mellin_bose_series hs).tsum_eq, zeta_eq_tsum_one_div_nat_add_one_cpow hs,
    ← tsum_mul_left]
  refine tsum_congr fun n => ?_
  push_cast
  ring

/-- (Q4) THE SPHERE SUM, right of 1, as the integral over the levels -/
theorem sphere_sum {s : ℂ} (hs : 1 < s.re) :
    ∫ x in Ioi (0 : ℝ), (x : ℂ) ^ (s - 1) * ((bose x : ℝ) : ℂ)
      = Complex.Gamma s * riemannZeta s :=
  mellin_bose hs

/-- (Q3) the fermi lift summed over the sphere, right of 1: the exchange factor -/
theorem fermi_lift_sphere {s : ℂ} (hs : 1 < s.re) :
    mellin PlanckIntegral.fermi s = (1 - 2 ^ (1 - s)) * mellin boseC s :=
  mellin_exchange (boseC_convergent hs) (fun t ht => by
    rw [PlanckIntegral.fermi_eq_occ, ← bose_exchange ht, boseC, boseC]
    push_cast
    ring)

/-! ## (Q5) The sphere sum in the strip, the unit carried -/

/-- the sphere below the level 1: Planck's occupancy less the unit -/
noncomputable def sphereBelow : ℝ → ℂ := (Iic (1 : ℝ)).indicator sphereC

/-- the sphere above the level 1: Planck's occupancy -/
noncomputable def sphereAbove : ℝ → ℂ := (Ioi (1 : ℝ)).indicator boseC

/-- the classical unit below the level 1 -/
noncomputable def unitBelow : ℝ → ℂ := (Iic (1 : ℝ)).indicator (fun x => ((1 / x : ℝ) : ℂ))

/-- the classical unit above the level 1, taken away -/
noncomputable def unitAbove : ℝ → ℂ := (Ioi (1 : ℝ)).indicator (fun x => -((1 / x : ℝ) : ℂ))

theorem split_right (t : ℝ) : boseC t = sphereBelow t + unitBelow t + sphereAbove t := by
  by_cases h : t ≤ 1
  · have h' : ¬ (1 < t) := not_lt.mpr h
    simp only [sphereBelow, unitBelow, sphereAbove, Set.indicator, Set.mem_Iic, Set.mem_Ioi, h, h',
      ite_true, ite_false, sphereC, boseC]
    push_cast
    ring
  · have h' : 1 < t := lt_of_not_ge h
    simp only [sphereBelow, unitBelow, sphereAbove, Set.indicator, Set.mem_Iic, Set.mem_Ioi, h, h',
      ite_true, ite_false]
    ring

theorem split_strip (t : ℝ) : sphereC t = sphereBelow t + sphereAbove t + unitAbove t := by
  by_cases h : t ≤ 1
  · have h' : ¬ (1 < t) := not_lt.mpr h
    simp only [sphereBelow, unitAbove, sphereAbove, Set.indicator, Set.mem_Iic, Set.mem_Ioi, h, h',
      ite_true, ite_false]
    ring
  · have h' : 1 < t := lt_of_not_ge h
    simp only [sphereBelow, unitAbove, sphereAbove, Set.indicator, Set.mem_Iic, Set.mem_Ioi, h, h',
      ite_true, ite_false, sphereC, boseC]
    push_cast
    ring

theorem sphereBelow_top : sphereBelow =O[atTop] fun t : ℝ => Real.exp (-1 * t) :=
  Asymptotics.IsBigO.of_bound 0 (by
    filter_upwards [eventually_gt_atTop (1 : ℝ)] with t ht
    simp [sphereBelow, Set.indicator, not_le.mpr ht])

theorem sphereBelow_bot : sphereBelow =O[nhdsWithin 0 (Ioi 0)] fun t : ℝ => t ^ (-(0 : ℝ)) :=
  Asymptotics.IsBigO.of_bound 1 (by
    filter_upwards [self_mem_nhdsWithin] with t ht
    have ht' : 0 < t := ht
    rw [neg_zero, Real.rpow_zero, norm_one, mul_one]
    by_cases h : t ≤ 1
    · simp only [sphereBelow, Set.indicator, Set.mem_Iic, h, ite_true, sphereC, Complex.norm_real,
        Real.norm_eq_abs]
      have := sphere_mem ht'
      exact abs_le.mpr ⟨this.1, by linarith [this.2]⟩
    · simp [sphereBelow, Set.indicator, h])

theorem sphereAbove_top : sphereAbove =O[atTop] fun t : ℝ => Real.exp (-1 * t) :=
  Asymptotics.IsBigO.of_bound 2 (by
    filter_upwards [eventually_gt_atTop (1 : ℝ)] with t ht
    simp only [sphereAbove, Set.indicator, Set.mem_Ioi, ht, ite_true]
    rw [boseC, Complex.norm_real, Real.norm_of_nonneg (bose_pos (by linarith)).le,
      Real.norm_of_nonneg (Real.exp_pos _).le, neg_one_mul]
    exact bose_le_exp ht.le)

theorem sphereAbove_bot : sphereAbove =O[nhdsWithin 0 (Ioi 0)] fun t : ℝ => t ^ (-(0 : ℝ)) :=
  Asymptotics.IsBigO.of_bound 0 (by
    filter_upwards [Ioo_mem_nhdsGT (zero_lt_one' ℝ)] with t ht
    simp [sphereAbove, Set.indicator, not_lt.mpr ht.2.le])

theorem unitBelow_top : unitBelow =O[atTop] fun t : ℝ => Real.exp (-1 * t) :=
  Asymptotics.IsBigO.of_bound 0 (by
    filter_upwards [eventually_gt_atTop (1 : ℝ)] with t ht
    simp [unitBelow, Set.indicator, not_le.mpr ht])

theorem unitBelow_bot : unitBelow =O[nhdsWithin 0 (Ioi 0)] fun t : ℝ => t ^ (-(1 : ℝ)) :=
  Asymptotics.IsBigO.of_bound 1 (by
    filter_upwards [self_mem_nhdsWithin] with t ht
    have ht' : 0 < t := ht
    rw [Real.rpow_neg_one, Real.norm_of_nonneg (inv_nonneg.mpr ht'.le), one_mul]
    by_cases h : t ≤ 1
    · simp only [unitBelow, Set.indicator, Set.mem_Iic, h, ite_true, Complex.norm_real,
        Real.norm_eq_abs]
      rw [abs_of_pos (by positivity), one_div]
    · simp [unitBelow, Set.indicator, h, ht'.le])

theorem unitAbove_top : unitAbove =O[atTop] fun t : ℝ => t ^ (-(1 : ℝ)) :=
  Asymptotics.IsBigO.of_bound 1 (by
    filter_upwards [eventually_gt_atTop (1 : ℝ)] with t ht
    have ht' : 0 < t := by linarith
    simp only [unitAbove, Set.indicator, Set.mem_Ioi, ht, ite_true, norm_neg, Complex.norm_real,
      Real.norm_eq_abs]
    rw [Real.rpow_neg_one, abs_of_pos (by positivity), abs_of_pos (inv_pos.mpr ht'), one_mul,
      one_div])

theorem unitAbove_bot (b : ℝ) : unitAbove =O[nhdsWithin 0 (Ioi 0)] fun t : ℝ => t ^ (-b) :=
  Asymptotics.IsBigO.of_bound 0 (by
    filter_upwards [Ioo_mem_nhdsGT (zero_lt_one' ℝ)] with t ht
    simp [unitAbove, Set.indicator, not_lt.mpr ht.2.le])

theorem sphereBelow_locInt : LocallyIntegrableOn sphereBelow (Ioi 0) :=
  indicator_locInt measurableSet_Iic sphereC_continuousOn

theorem sphereAbove_locInt : LocallyIntegrableOn sphereAbove (Ioi 0) :=
  indicator_locInt measurableSet_Ioi boseC_continuousOn

theorem unitBelow_locInt : LocallyIntegrableOn unitBelow (Ioi 0) :=
  indicator_locInt measurableSet_Iic (Complex.continuous_ofReal.comp_continuousOn inv_continuousOn)

theorem unitAbove_locInt : LocallyIntegrableOn unitAbove (Ioi 0) :=
  indicator_locInt measurableSet_Ioi
    (Complex.continuous_ofReal.comp_continuousOn inv_continuousOn).neg

theorem sphereBelow_convergent {s : ℂ} (hs : 0 < s.re) : MellinConvergent sphereBelow s :=
  mellinConvergent_of_isBigO_rpow_exp one_pos sphereBelow_locInt sphereBelow_top
    sphereBelow_bot hs

theorem sphereAbove_convergent {s : ℂ} (hs : 0 < s.re) : MellinConvergent sphereAbove s :=
  mellinConvergent_of_isBigO_rpow_exp one_pos sphereAbove_locInt sphereAbove_top
    sphereAbove_bot hs

theorem unitBelow_convergent {s : ℂ} (hs : 1 < s.re) : MellinConvergent unitBelow s :=
  mellinConvergent_of_isBigO_rpow_exp one_pos unitBelow_locInt unitBelow_top unitBelow_bot hs

theorem unitAbove_convergent {s : ℂ} (h0 : 0 < s.re) (h1 : s.re < 1) :
    MellinConvergent unitAbove s :=
  mellinConvergent_of_isBigO_rpow unitAbove_locInt unitAbove_top h1 (unitAbove_bot 0) h0

theorem mellin_add3 {f g h : ℝ → ℂ} {s : ℂ} (hf : MellinConvergent f s)
    (hg : MellinConvergent g s) (hh : MellinConvergent h s) :
    mellin (fun t => f t + g t + h t) s = mellin f s + mellin g s + mellin h s := by
  unfold mellin
  simp only [smul_add]
  have e : ∫ t in Ioi (0 : ℝ), (t : ℂ) ^ (s - 1) • f t + (t : ℂ) ^ (s - 1) • g t
        + (t : ℂ) ^ (s - 1) • h t
      = (∫ t in Ioi (0 : ℝ), ((t : ℂ) ^ (s - 1) • f t + (t : ℂ) ^ (s - 1) • g t))
        + ∫ t in Ioi (0 : ℝ), (t : ℂ) ^ (s - 1) • h t :=
    integral_add (Integrable.add hf hg) hh
  rw [e, integral_add hf hg]

/-- (Q5) the unit's own sum below the level 1, right of 1: `1/(s − 1)` -/
theorem unit_below {s : ℂ} (hs : 1 < s.re) : mellin unitBelow s = 1 / (s - 1) := by
  have hs1 : s - 1 ≠ 0 := fun h => by
    have := congrArg Complex.re h; simp at this; linarith
  rw [unitBelow, mellin_indicator _ measurableSet_Iic, Ioi_inter_Iic,
    setIntegral_congr_fun measurableSet_Ioc (fun t ht => cpow_mul_inv ht.1 s),
    ← intervalIntegral.integral_of_le zero_le_one,
    integral_cpow (Or.inl (by simp; linarith)), show s - 2 + 1 = s - 1 by ring]
  push_cast
  rw [Complex.one_cpow, Complex.zero_cpow hs1, sub_zero]

/-- (Q5) the unit's own sum above the level 1, in the strip: `∫_{x>1} x^(s−2) = −1/(s − 1)` -/
theorem unit_above_integral {s : ℂ} (hs : s.re < 1) :
    ∫ x in Ioi (1 : ℝ), (x : ℂ) ^ (s - 2) = -(1 / (s - 1)) := by
  rw [integral_Ioi_cpow_of_lt (by simp; linarith) one_pos, show s - 2 + 1 = s - 1 by ring]
  push_cast
  rw [Complex.one_cpow]
  ring

/-- (Q5) the unit taken away above the level 1, in the strip: its sphere sum is `1/(s − 1)` -/
theorem unit_above {s : ℂ} (hs : s.re < 1) : mellin unitAbove s = 1 / (s - 1) := by
  rw [unitAbove, mellin_indicator _ measurableSet_Ioi,
    Set.inter_eq_right.mpr (Ioi_subset_Ioi zero_le_one)]
  have e : ∫ t in Ioi (1 : ℝ), (t : ℂ) ^ (s - 1) * -((1 / t : ℝ) : ℂ)
      = -∫ t in Ioi (1 : ℝ), (t : ℂ) ^ (s - 2) := by
    rw [← integral_neg]
    refine setIntegral_congr_fun measurableSet_Ioi (fun t ht => ?_)
    rw [mul_neg, cpow_mul_inv (zero_lt_one.trans ht) s]
  rw [e, unit_above_integral hs, neg_neg]

/-- (Q5) THE SPLIT AT THE LEVEL 1, right of 1: the sphere sum is the sum below (occupancy less
the unit), plus the unit's own sum below, `1/(s − 1)`, plus the sum above -/
theorem sphere_split {s : ℂ} (hs : 1 < s.re) :
    mellin boseC s = mellin sphereBelow s + 1 / (s - 1) + mellin sphereAbove s := by
  have hs0 : 0 < s.re := by linarith
  rw [show boseC = fun t => sphereBelow t + unitBelow t + sphereAbove t from funext split_right,
    mellin_add3 (sphereBelow_convergent hs0) (unitBelow_convergent hs)
      (sphereAbove_convergent hs0), unit_below hs]

theorem split_differentiableAt {s : ℂ} (hs : 0 < s.re) (h1 : s ≠ 1) :
    DifferentiableAt ℂ (fun s : ℂ => mellin sphereBelow s + 1 / (s - 1) + mellin sphereAbove s) s :=
  ((mellin_differentiableAt_of_isBigO_rpow_exp one_pos sphereBelow_locInt sphereBelow_top
      sphereBelow_bot hs).add
    ((differentiableAt_const (1 : ℂ)).div (differentiableAt_id.sub (differentiableAt_const 1))
      (sub_ne_zero.mpr h1))).add
    (mellin_differentiableAt_of_isBigO_rpow_exp one_pos sphereAbove_locInt sphereAbove_top
      sphereAbove_bot hs)

theorem gammaZeta_differentiableAt {s : ℂ} (hs : 0 < s.re) (h1 : s ≠ 1) :
    DifferentiableAt ℂ (fun s : ℂ => Complex.Gamma s * riemannZeta s) s :=
  (Complex.differentiableAt_Gamma s (PlanckIntegral.not_neg_nat hs)).mul
    (differentiableAt_riemannZeta h1)

theorem split_eq_on_region {C : Set ℂ} (hCo : IsOpen C) (hCc : IsPreconnected C)
    (hC0 : ∀ s ∈ C, 0 < s.re) (hC1 : (1 : ℂ) ∉ C) {s0 : ℂ} (hs0 : s0 ∈ C) (hs0re : 1 < s0.re) :
    Set.EqOn (fun s : ℂ => mellin sphereBelow s + 1 / (s - 1) + mellin sphereAbove s)
      (fun s : ℂ => Complex.Gamma s * riemannZeta s) C := by
  have ha : AnalyticOnNhd ℂ
      (fun s : ℂ => mellin sphereBelow s + 1 / (s - 1) + mellin sphereAbove s) C :=
    DifferentiableOn.analyticOnNhd
      (fun s hs => (split_differentiableAt (hC0 s hs)
        (fun h => hC1 (h ▸ hs))).differentiableWithinAt) hCo
  have hb : AnalyticOnNhd ℂ (fun s : ℂ => Complex.Gamma s * riemannZeta s) C :=
    DifferentiableOn.analyticOnNhd
      (fun s hs => (gammaZeta_differentiableAt (hC0 s hs)
        (fun h => hC1 (h ▸ hs))).differentiableWithinAt) hCo
  refine ha.eqOn_of_preconnected_of_eventuallyEq hb hCc hs0 ?_
  filter_upwards [(isOpen_lt continuous_const Complex.continuous_re).mem_nhds
    (show s0 ∈ {s : ℂ | 1 < s.re} from hs0re)] with s hs
  exact (sphere_split hs).symm.trans (mellin_bose hs)

/-- (Q5) THE SPLIT, for every s right of 0 (s ≠ 1), the term `1/(s − 1)` carried -/
theorem sphere_split_right_of_zero {s : ℂ} (hs : 0 < s.re) (h1 : s ≠ 1) :
    mellin sphereBelow s + 1 / (s - 1) + mellin sphereAbove s
      = Complex.Gamma s * riemannZeta s := by
  by_cases hre : 1 < s.re
  · exact (sphere_split hre).symm.trans (mellin_bose hre)
  · push Not at hre
    by_cases him : s.re - 1 < s.im
    · have h0 : (2 + 2 * Complex.I : ℂ) ∈ PlanckIntegral.Cp := by
        show (0 : ℝ) < (2 + 2 * Complex.I : ℂ).re ∧
          (2 + 2 * Complex.I : ℂ).re - 1 < (2 + 2 * Complex.I : ℂ).im
        norm_num
      exact split_eq_on_region PlanckIntegral.Cp_open PlanckIntegral.Cp_convex.isPreconnected
        (fun s hs => hs.1) PlanckIntegral.one_notMem_Cp h0 (by norm_num)
        (show s ∈ PlanckIntegral.Cp from ⟨hs, him⟩)
    · push Not at him
      have him' : s.re - 1 < -s.im := by
        rcases hre.lt_or_eq with h | h
        · linarith
        · have hne : s.im ≠ 0 := fun h0 => h1 (Complex.ext (by simpa using h) (by simpa using h0))
          have hlt : s.im < 0 := lt_of_le_of_ne (by linarith) hne
          linarith
      have h0 : (2 - 2 * Complex.I : ℂ) ∈ PlanckIntegral.Cm := by
        show (0 : ℝ) < (2 - 2 * Complex.I : ℂ).re ∧
          (2 - 2 * Complex.I : ℂ).re - 1 < -(2 - 2 * Complex.I : ℂ).im
        norm_num
      exact split_eq_on_region PlanckIntegral.Cm_open PlanckIntegral.Cm_convex.isPreconnected
        (fun s hs => hs.1) PlanckIntegral.one_notMem_Cm h0 (by norm_num)
        (show s ∈ PlanckIntegral.Cm from ⟨hs, him'⟩)

/-- (Q5) in the strip the sphere sum of (occupancy − unit) is the split, the unit above the
level 1 standing in for `1/(s − 1)` -/
theorem sphere_strip_split {s : ℂ} (h0 : 0 < s.re) (h1 : s.re < 1) :
    mellin sphereC s = mellin sphereBelow s + 1 / (s - 1) + mellin sphereAbove s := by
  rw [show sphereC = fun t => sphereBelow t + sphereAbove t + unitAbove t from funext split_strip,
    mellin_add3 (sphereBelow_convergent h0) (sphereAbove_convergent h0)
      (unitAbove_convergent h0 h1), unit_above h1]
  ring

/-- (Q5) THE SPHERE SUM IN THE STRIP, THE UNIT CARRIED -/
theorem sphere_strip {s : ℂ} (h0 : 0 < s.re) (h1 : s.re < 1) :
    ∫ x in Ioi (0 : ℝ), (x : ℂ) ^ (s - 1) * ((bose x - 1 / x : ℝ) : ℂ)
      = Complex.Gamma s * riemannZeta s := by
  have hs1 : s ≠ 1 := fun h => by rw [h] at h1; simp at h1
  show mellin sphereC s = _
  rw [sphere_strip_split h0 h1, sphere_split_right_of_zero h0 hs1]

theorem sphereC_convergent {s : ℂ} (h0 : 0 < s.re) (h1 : s.re < 1) :
    MellinConvergent sphereC s := by
  unfold MellinConvergent
  refine IntegrableOn.congr_fun (Integrable.add (Integrable.add (sphereBelow_convergent h0)
    (sphereAbove_convergent h0)) (unitAbove_convergent h0 h1)) (fun t _ => ?_) measurableSet_Ioi
  simp only [Pi.add_apply]
  rw [split_strip t, smul_add, smul_add]

/-- (Q3) the fermi lift in the strip: the exchange of the sphere sum with the unit carried -/
theorem fermi_lift_strip {s : ℂ} (h0 : 0 < s.re) (h1 : s.re < 1) :
    mellin PlanckIntegral.fermi s
      = (1 - 2 ^ (1 - s)) * ∫ x in Ioi (0 : ℝ), (x : ℂ) ^ (s - 1) * ((bose x - 1 / x : ℝ) : ℂ) :=
  mellin_exchange (sphereC_convergent h0 h1) (fun t ht => by
    rw [PlanckIntegral.fermi_eq_occ, ← sphere_exchange ht]
    push_cast
    ring)

/-! ## (Q6) The balance (restatement) -/

/-- (Q6) RESTATEMENT: in the strip a zero is a dimension at which Planck's law and the classical
law sum to the same thing over the sphere -/
theorem zeta_zero_iff_sphere {s : ℂ} (h0 : 0 < s.re) (h1 : s.re < 1) :
    riemannZeta s = 0 ↔
      ∫ x in Ioi (0 : ℝ), (x : ℂ) ^ (s - 1) * ((bose x - 1 / x : ℝ) : ℂ) = 0 := by
  rw [sphere_strip h0 h1]
  have hG := Complex.Gamma_ne_zero_of_re_pos h0
  constructor
  · intro h
    rw [h, mul_zero]
  · intro h
    exact (mul_eq_zero.mp h).resolve_left hG

/-- (Q6) RESTATEMENT: the balance at `s` is the balance at `1 − s` (`Reflection.strip_zero_pair`) -/
theorem sphere_zero_pair {s : ℂ} (h0 : 0 < s.re) (h1 : s.re < 1) :
    (∫ x in Ioi (0 : ℝ), (x : ℂ) ^ (s - 1) * ((bose x - 1 / x : ℝ) : ℂ)) = 0 ↔
      (∫ x in Ioi (0 : ℝ), (x : ℂ) ^ ((1 - s) - 1) * ((bose x - 1 / x : ℝ) : ℂ)) = 0 := by
  have h0' : 0 < (1 - s).re := by rw [Complex.sub_re, Complex.one_re]; linarith
  have h1' : (1 - s).re < 1 := by rw [Complex.sub_re, Complex.one_re]; linarith
  rw [← zeta_zero_iff_sphere h0 h1, ← zeta_zero_iff_sphere h0' h1']
  exact Reflection.strip_zero_pair h0 h1

/-! ## (Q7) The two dresses are one -/

/-- (Q7) the sphere sum against the completed generator: the factor is `Γ(s) / Γℝ(s)` -/
theorem sphere_completed {s : ℂ} (h0 : 0 < s.re) (h1 : s.re < 1) :
    Complex.Gammaℝ s * ∫ x in Ioi (0 : ℝ), (x : ℂ) ^ (s - 1) * ((bose x - 1 / x : ℝ) : ℂ)
      = Complex.Gamma s * completedRiemannZeta s := by
  have hs0 : s ≠ 0 := fun h => by rw [h, Complex.zero_re] at h0; exact lt_irrefl 0 h0
  have hR := Complex.Gammaℝ_ne_zero_of_re_pos h0
  rw [sphere_strip h0 h1, riemannZeta_def_of_ne_zero hs0]
  field_simp

/-- (Q7) THE TWO DRESSES ARE ONE: the paper's sphere sum against the standing-wave sum
(`WallTerms.balance_cosh`), separated by `Γℝ(s)` on the one side and `Γ(s)` on the other -/
theorem sphere_standing {s : ℂ} (h0 : 0 < s.re) (h1 : s.re < 1) :
    Complex.Gammaℝ s * ∫ x in Ioi (0 : ℝ), (x : ℂ) ^ (s - 1) * ((bose x - 1 / x : ℝ) : ℂ)
      = Complex.Gamma s * ∫ v in Ioi (0 : ℝ),
          Complex.cosh ((s - 1 / 2) * ((v / 2 : ℝ) : ℂ)) * (WallTerms.balanceObject v : ℂ) := by
  rw [sphere_completed h0 h1, WallTerms.balance_cosh h0 h1]

end PlanckSphere
end Traditional
end InformationTheory
