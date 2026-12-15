-- EGPT — Electronic Graph Paper Theory
-- Copyright (C) 2026 Essam Abadir
-- Licensed under the DeSciX Community Source Code License (DCSL) v1.0.
-- See LICENSE and DeSciX_Community_License_v1.pdf in the repository root.
-- Provided WITHOUT ANY WARRANTY. See the DCSL for details.

module

public import InformationTheory.Traditional.RiemannZeta.BoardSum
public import Mathlib.NumberTheory.LSeries.Nonvanishing
public import Mathlib.NumberTheory.EulerProduct.DirichletLSeries
public import Mathlib.NumberTheory.LSeries.MellinEqDirichlet
public import Mathlib.Analysis.MellinTransform
public import Mathlib.MeasureTheory.Integral.IntegralEqImproper
public import Mathlib.Algebra.Order.ToIntervalMod
public import Mathlib.Algebra.Order.Interval.Set.Group
public import Mathlib.Analysis.PSeriesComplex
public import Mathlib.Analysis.SpecialFunctions.Gamma.Deriv
public import Mathlib.Analysis.Analytic.Uniqueness

/-!
# Traditional: PlanckIntegral: Planck's law, continuous, over the real energies, against Mathlib's zeta

`fermi x = 1 / (e^x + 1)`: Planck's occupation `1 / (e^x − 1)` after the one level step
(1 − y²) = (1 − y)(1 + y); it is e^(−x) over twice the one-level board at x.
PI1: fermi as the sum of its quanta.
PI2: its integral over the real energies at the weight x^(s−1) is Γ(s) times the alternating sum.
PI3: the alternating sum is (1 − 2^(1−s)) · ζ(s).
PI4: right of 1, the integral is (1 − 2^(1−s)) · Γ(s) · ζ(s).
-/

/-! In the standard dress (`Traditional/`), outside the core; statements print `Classical.choice`. -/

@[expose] public section

namespace InformationTheory
namespace Traditional
namespace PlanckIntegral

open Set MeasureTheory Filter Asymptotics

/-- Planck's occupation after the one level step, at the real energy x -/
noncomputable def fermi (x : ℝ) : ℂ := ((1 / (Real.exp x + 1) : ℝ) : ℂ)

/-- PI1. fermi as the sum of its quanta -/
theorem fermi_hasSum {t : ℝ} (ht : 0 < t) :
    HasSum (fun n : ℕ => (-1 : ℂ) ^ n * ((Real.exp (-((n : ℝ) + 1) * t) : ℝ) : ℂ)) (fermi t) := by
  have hr0 : 0 < Real.exp (-t) := Real.exp_pos _
  have hr1 : Real.exp (-t) < 1 := by
    have := Real.exp_lt_exp.mpr (show -t < 0 by linarith)
    rwa [Real.exp_zero] at this
  have h := (hasSum_geometric_of_abs_lt_one (r := -Real.exp (-t))
    (by rw [abs_neg, abs_of_pos hr0]; exact hr1)).mul_left (Real.exp (-t))
  have hc := Complex.ofRealCLM.hasSum h
  convert hc using 1
  · funext n
    have e : Real.exp (-((n : ℝ) + 1) * t) = Real.exp (-t) * Real.exp (-t) ^ n := by
      rw [← Real.exp_natCast_mul, ← Real.exp_add]
      congr 1
      ring
    simp only [Complex.ofRealCLM_apply, e]
    push_cast
    rw [neg_pow]
    ring
  · simp only [fermi, Complex.ofRealCLM_apply]
    congr 1
    have hE : 0 < Real.exp t := Real.exp_pos t
    rw [Real.exp_neg, sub_neg_eq_add, one_div, ← mul_inv]
    congr 1
    rw [mul_add, mul_one, mul_inv_cancel₀ hE.ne']

/-- PI2. The integral over the real energies is Γ(s) times the alternating sum, term by term -/
theorem mellin_fermi_series {s : ℂ} (hs : 1 < s.re) :
    HasSum (fun n : ℕ => Complex.Gamma s * (-1 : ℂ) ^ n / (((n : ℝ) + 1 : ℝ) : ℂ) ^ s)
      (mellin fermi s) := by
  refine hasSum_mellin (a := fun n : ℕ => (-1 : ℂ) ^ n) (p := fun n : ℕ => (n : ℝ) + 1)
    (fun n => Or.inr (by positivity)) (by linarith) (fun t ht => fermi_hasSum ht) ?_
  have h := (summable_nat_add_iff 1).mpr (Real.summable_one_div_nat_rpow.mpr hs)
  refine h.congr fun n => ?_
  simp

/-- PI3. The alternating sum is (1 − 2^(1−s)) · ζ(s) -/
theorem alternating_eq {s : ℂ} (hs : 1 < s.re) :
    ∑' n : ℕ, (-1 : ℂ) ^ n / ((n : ℂ) + 1) ^ s = (1 - 2 ^ (1 - s)) * riemannZeta s := by
  set b : ℕ → ℂ := fun n => 1 / ((n : ℂ) + 1) ^ s with hbdef
  set f : ℕ → ℂ := fun n => (-1 : ℂ) ^ n / ((n : ℂ) + 1) ^ s with hfdef
  have hb : Summable b := by
    have h := (summable_nat_add_iff 1).mpr (Complex.summable_one_div_nat_cpow.mpr hs)
    simpa [b] using h
  have hbe : Summable fun k => b (2 * k) := hb.comp_injective (mul_right_injective₀ two_ne_zero)
  have hbo : Summable fun k => b (2 * k + 1) :=
    hb.comp_injective (fun a c (h : 2 * a + 1 = 2 * c + 1) => by omega)
  have key1 := tsum_even_add_odd hbe hbo
  have fe : ∀ k, f (2 * k) = b (2 * k) := by
    intro k
    simp [f, b, pow_mul]
  have fo : ∀ k, f (2 * k + 1) = -b (2 * k + 1) := by
    intro k
    simp [f, b, pow_succ, pow_mul, neg_div]
  have hfe : Summable fun k => f (2 * k) := hbe.congr fun k => (fe k).symm
  have hfo : Summable fun k => f (2 * k + 1) := hbo.neg.congr fun k => (fo k).symm
  have key2 := tsum_even_add_odd hfe hfo
  rw [tsum_congr fe, tsum_congr fo, tsum_neg] at key2
  have hodd : ∀ k, b (2 * k + 1) = (2 : ℂ) ^ (-s) * b k := by
    intro k
    have e : ((2 * k + 1 : ℕ) : ℂ) + 1 = ((2 : ℕ) : ℂ) * ((k + 1 : ℕ) : ℂ) := by
      push_cast
      ring
    simp only [b]
    rw [e, Complex.natCast_mul_natCast_cpow, Complex.cpow_neg]
    push_cast
    rw [one_div, one_div, mul_inv]
  have hO : ∑' k, b (2 * k + 1) = (2 : ℂ) ^ (-s) * ∑' k, b k := by
    rw [tsum_congr hodd, tsum_mul_left]
  have hz : ∑' k, b k = riemannZeta s := (zeta_eq_tsum_one_div_nat_add_one_cpow hs).symm
  have h2 : (2 : ℂ) ^ (1 - s) = 2 * 2 ^ (-s) := by
    rw [sub_eq_add_neg, Complex.cpow_add _ _ two_ne_zero, Complex.cpow_one]
  rw [h2]
  rw [hz] at hO key1
  linear_combination (-1 : ℂ) * key2 + key1 - 2 * hO

/-- PI4. PLANCK'S LAW OVER THE REAL ENERGIES, right of 1: (1 − 2^(1−s)) · Γ(s) · ζ(s) -/
theorem mellin_fermi {s : ℂ} (hs : 1 < s.re) :
    mellin fermi s = (1 - 2 ^ (1 - s)) * Complex.Gamma s * riemannZeta s := by
  rw [← (mellin_fermi_series hs).tsum_eq, mul_assoc, mul_comm (1 - 2 ^ (1 - s)), mul_assoc,
    mul_comm (riemannZeta s), ← alternating_eq hs, ← tsum_mul_left]
  refine tsum_congr fun n => ?_
  push_cast
  rw [mul_div_assoc]

/-! ## The strip: the same identity for every s right of 0 (s ≠ 1)

PI5: the integral is analytic right of 0. PI6: the identity right of 0. PI7: in the strip a zero of ζ is
exactly a zero of Planck's integral over the real energies. PI8: fermi is e^(−x) over twice the one-level board. -/

theorem fermi_continuous : Continuous fermi :=
  Complex.continuous_ofReal.comp (continuous_const.div (Real.continuous_exp.add continuous_const)
    (fun x => (by positivity : (0 : ℝ) < Real.exp x + 1).ne'))

theorem fermi_norm_le (t : ℝ) : ‖fermi t‖ ≤ Real.exp (-t) := by
  have hE : 0 < Real.exp t := Real.exp_pos t
  rw [fermi, Complex.norm_real, Real.norm_of_nonneg (by positivity), Real.exp_neg, ← one_div]
  exact one_div_le_one_div_of_le hE (by linarith)

theorem fermi_norm_le_one (t : ℝ) : ‖fermi t‖ ≤ 1 := by
  rw [fermi, Complex.norm_real, Real.norm_of_nonneg (by positivity), div_le_one (by positivity)]
  linarith [Real.exp_pos t]

theorem fermi_top : fermi =O[atTop] fun t : ℝ => Real.exp (-1 * t) :=
  Asymptotics.IsBigO.of_bound 1 (Filter.Eventually.of_forall fun t => by
    rw [one_mul, Real.norm_of_nonneg (Real.exp_pos _).le, neg_one_mul]
    exact fermi_norm_le t)

theorem fermi_bot : fermi =O[nhdsWithin 0 (Ioi 0)] fun t : ℝ => t ^ (-(0 : ℝ)) :=
  Asymptotics.IsBigO.of_bound 1 (Filter.Eventually.of_forall fun t => by
    rw [neg_zero, Real.rpow_zero, norm_one, mul_one]
    exact fermi_norm_le_one t)

/-- PI5. Planck's integral over the real energies is analytic right of 0 -/
theorem mellin_fermi_differentiableAt {s : ℂ} (hs : 0 < s.re) :
    DifferentiableAt ℂ (mellin fermi) s :=
  mellin_differentiableAt_of_isBigO_rpow_exp one_pos
    (fermi_continuous.locallyIntegrable.locallyIntegrableOn _) fermi_top fermi_bot hs

theorem not_neg_nat {s : ℂ} (hs : 0 < s.re) : ∀ m : ℕ, s ≠ -m := by
  intro m h
  have e : (-(m : ℂ)).re = -(m : ℝ) := by simp
  have hm : (0 : ℝ) ≤ m := Nat.cast_nonneg m
  rw [h, e] at hs
  linarith

theorem rhs_differentiableAt {s : ℂ} (hs : 0 < s.re) (h1 : s ≠ 1) :
    DifferentiableAt ℂ
      (fun s : ℂ => (1 - (2 : ℂ) ^ (1 - s)) * Complex.Gamma s * riemannZeta s) s :=
  (((differentiableAt_const (1 : ℂ)).sub
    (((differentiableAt_const (1 : ℂ)).sub differentiableAt_id).const_cpow
      (Or.inl two_ne_zero))).mul (Complex.differentiableAt_Gamma s (not_neg_nat hs))).mul
    (differentiableAt_riemannZeta h1)

def Cp : Set ℂ := {s | 0 < s.re ∧ s.re - 1 < s.im}
def Cm : Set ℂ := {s | 0 < s.re ∧ s.re - 1 < -s.im}

theorem Cp_open : IsOpen Cp := by
  show IsOpen ({s : ℂ | 0 < s.re} ∩ {s : ℂ | s.re - 1 < s.im})
  exact (isOpen_lt continuous_const Complex.continuous_re).inter
    (isOpen_lt (f := fun s : ℂ => s.re - 1) (g := fun s : ℂ => s.im) (by fun_prop) (by fun_prop))

theorem Cm_open : IsOpen Cm := by
  show IsOpen ({s : ℂ | 0 < s.re} ∩ {s : ℂ | s.re - 1 < -s.im})
  exact (isOpen_lt continuous_const Complex.continuous_re).inter
    (isOpen_lt (f := fun s : ℂ => s.re - 1) (g := fun s : ℂ => -s.im) (by fun_prop) (by fun_prop))

theorem Cp_convex : Convex ℝ Cp := by
  intro x hx y hy a b ha hb hab
  simp only [Cp, Set.mem_ofPred_eq, Complex.add_re, Complex.add_im, Complex.smul_re,
    Complex.smul_im, smul_eq_mul] at hx hy ⊢
  obtain ⟨hx1, hx2⟩ := hx
  obtain ⟨hy1, hy2⟩ := hy
  constructor
  · rcases ha.eq_or_lt with rfl | ha'
    · simp at hab; subst hab; linarith
    · nlinarith [mul_le_mul_of_nonneg_left hy1.le hb]
  · rcases ha.eq_or_lt with rfl | ha'
    · simp at hab; subst hab; linarith
    · nlinarith [mul_le_mul_of_nonneg_left hy2.le hb]

theorem Cm_convex : Convex ℝ Cm := by
  intro x hx y hy a b ha hb hab
  simp only [Cm, Set.mem_ofPred_eq, Complex.add_re, Complex.add_im, Complex.smul_re,
    Complex.smul_im, smul_eq_mul] at hx hy ⊢
  obtain ⟨hx1, hx2⟩ := hx
  obtain ⟨hy1, hy2⟩ := hy
  constructor
  · rcases ha.eq_or_lt with rfl | ha'
    · simp at hab; subst hab; linarith
    · nlinarith [mul_le_mul_of_nonneg_left hy1.le hb]
  · rcases ha.eq_or_lt with rfl | ha'
    · simp at hab; subst hab; linarith
    · nlinarith [mul_le_mul_of_nonneg_left hy2.le hb]

theorem one_notMem_Cp : (1 : ℂ) ∉ Cp := by simp [Cp]
theorem one_notMem_Cm : (1 : ℂ) ∉ Cm := by simp [Cm]

theorem eq_on_region {C : Set ℂ} (hCo : IsOpen C) (hCc : IsPreconnected C)
    (hC0 : ∀ s ∈ C, 0 < s.re) (hC1 : (1 : ℂ) ∉ C) {s0 : ℂ} (hs0 : s0 ∈ C) (hs0re : 1 < s0.re) :
    Set.EqOn (mellin fermi)
      (fun s : ℂ => (1 - (2 : ℂ) ^ (1 - s)) * Complex.Gamma s * riemannZeta s) C := by
  have ha : AnalyticOnNhd ℂ (mellin fermi) C :=
    DifferentiableOn.analyticOnNhd
      (fun s hs => (mellin_fermi_differentiableAt (hC0 s hs)).differentiableWithinAt) hCo
  have hb : AnalyticOnNhd ℂ
      (fun s : ℂ => (1 - (2 : ℂ) ^ (1 - s)) * Complex.Gamma s * riemannZeta s) C :=
    DifferentiableOn.analyticOnNhd
      (fun s hs => (rhs_differentiableAt (hC0 s hs)
        (fun h => hC1 (h ▸ hs))).differentiableWithinAt) hCo
  refine ha.eqOn_of_preconnected_of_eventuallyEq hb hCc hs0 ?_
  filter_upwards [(isOpen_lt continuous_const Complex.continuous_re).mem_nhds
    (show s0 ∈ {s : ℂ | 1 < s.re} from hs0re)] with s hs
  exact mellin_fermi hs

/-- PI6. PLANCK'S LAW OVER THE REAL ENERGIES, for every s right of 0 (s ≠ 1) -/
theorem mellin_fermi_strip {s : ℂ} (hs : 0 < s.re) (h1 : s ≠ 1) :
    mellin fermi s = (1 - 2 ^ (1 - s)) * Complex.Gamma s * riemannZeta s := by
  by_cases hre : 1 < s.re
  · exact mellin_fermi hre
  · push Not at hre
    by_cases him : s.re - 1 < s.im
    · have h0 : (2 + 2 * Complex.I : ℂ) ∈ Cp := by
        show (0 : ℝ) < (2 + 2 * Complex.I : ℂ).re ∧
          (2 + 2 * Complex.I : ℂ).re - 1 < (2 + 2 * Complex.I : ℂ).im
        norm_num
      exact eq_on_region Cp_open Cp_convex.isPreconnected (fun s hs => hs.1) one_notMem_Cp h0
        (by norm_num) (show s ∈ Cp from ⟨hs, him⟩)
    · push Not at him
      have him' : s.re - 1 < -s.im := by
        rcases hre.lt_or_eq with h | h
        · linarith
        · have hne : s.im ≠ 0 := fun h0 => h1 (Complex.ext (by simpa using h) (by simpa using h0))
          have hlt : s.im < 0 := lt_of_le_of_ne (by linarith) hne
          linarith
      have h0 : (2 - 2 * Complex.I : ℂ) ∈ Cm := by
        show (0 : ℝ) < (2 - 2 * Complex.I : ℂ).re ∧
          (2 - 2 * Complex.I : ℂ).re - 1 < -(2 - 2 * Complex.I : ℂ).im
        norm_num
      exact eq_on_region Cm_open Cm_convex.isPreconnected (fun s hs => hs.1) one_notMem_Cm h0
        (by norm_num) (show s ∈ Cm from ⟨hs, him'⟩)

/-- PI7. IN THE STRIP, a zero of ζ is exactly a zero of Planck's integral over the real energies -/
theorem zeta_zero_iff_planck {s : ℂ} (hs : 0 < s.re) (hs1 : s.re < 1) :
    riemannZeta s = 0 ↔ mellin fermi s = 0 := by
  have h1 : s ≠ 1 := fun h => by rw [h] at hs1; simp at hs1
  rw [mellin_fermi_strip hs h1]
  have hG : Complex.Gamma s ≠ 0 := Complex.Gamma_ne_zero (not_neg_nat hs)
  have h2 : (1 - (2 : ℂ) ^ (1 - s)) ≠ 0 := by
    intro h
    have h' : (2 : ℂ) ^ (1 - s) = 1 := by linear_combination -h
    have hn : ‖(2 : ℂ) ^ (1 - s)‖ = (2 : ℝ) ^ (1 - s.re) := by
      have := Complex.norm_natCast_cpow_of_pos (n := 2) (by norm_num) (1 - s)
      simpa using this
    rw [h', norm_one] at hn
    have : (1 : ℝ) < 2 ^ (1 - s.re) := Real.one_lt_rpow (by norm_num) (by linarith)
    linarith
  constructor
  · intro h
    rw [h, mul_zero]
  · intro h
    rcases mul_eq_zero.mp h with h | h
    · rcases mul_eq_zero.mp h with h | h
      · exact absurd h h2
      · exact absurd h hG
    · exact h

/-- PI8. fermi is e^(−x) over twice the one-level board at x -/
theorem fermi_eq_board (x : ℝ) :
    fermi x = Complex.exp (-(x : ℂ)) / (2 * BoardSum.boardSum 1 (x : ℂ)) := by
  have hE : Complex.exp (x : ℂ) ≠ 0 := Complex.exp_ne_zero _
  have e : 2 * ((1 + (Complex.exp (x : ℂ))⁻¹) / 2) = (Complex.exp (x : ℂ))⁻¹ * (Complex.exp (x : ℂ) + 1) := by
    rw [mul_add, inv_mul_cancel₀ hE]
    ring
  simp only [fermi]
  rw [BoardSum.boardSum_closed, pow_one, Complex.exp_neg, e, ← div_div,
    div_self (inv_ne_zero hE)]
  push_cast
  rfl

/-! ## The log bijection x = e^u: the integral over the whole real line

PI9: Planck's integral over the real energies is the integral over every real u of e^(s·u) · fermi(e^u).
PI10: in the strip, a zero of ζ is exactly a zero of that integral over the real line. -/

/-- PI9. The log bijection x = e^u -/
theorem mellin_fermi_log (s : ℂ) :
    mellin fermi s = ∫ u : ℝ, Complex.exp (s * u) * fermi (Real.exp u) := by
  unfold mellin
  rw [← integral_comp_exp (fun t : ℝ => (t : ℂ) ^ (s - 1) • fermi t)]
  refine integral_congr_ae (Filter.Eventually.of_forall fun u => ?_)
  have hE : ((Real.exp u : ℝ) : ℂ) ≠ 0 := by exact_mod_cast (Real.exp_pos u).ne'
  have hl : Complex.log ((Real.exp u : ℝ) : ℂ) = (u : ℂ) := by
    rw [← Complex.ofReal_log (Real.exp_pos u).le, Real.log_exp]
  simp only [smul_eq_mul, Complex.real_smul]
  rw [Complex.cpow_def_of_ne_zero hE, hl, ← mul_assoc, Complex.ofReal_exp, ← Complex.exp_add]
  congr 2
  ring

/-- PI10. IN THE STRIP, a zero of ζ is exactly a zero of the integral over the real line -/
theorem zeta_zero_iff_log {s : ℂ} (hs : 0 < s.re) (hs1 : s.re < 1) :
    riemannZeta s = 0 ↔ ∫ u : ℝ, Complex.exp (s * u) * fermi (Real.exp u) = 0 := by
  rw [← mellin_fermi_log]
  exact zeta_zero_iff_planck hs hs1

/-! ## The real line as the board's levels: integer levels j, and one octave of the mode's energy

PI11: the integral over every real u is the sum over the integer levels j of the integral over one octave
(v from 0 to log 2, the mode's energy c = e^v from 1 to 2), the level j read at u = v + j·log 2.
PI12: the term of level j: the energy read there is c·2^j, the scale gate of level j. -/

theorem log_form (s : ℂ) (u : ℝ) :
    Real.exp u • (((Real.exp u : ℝ) : ℂ) ^ (s - 1) • fermi (Real.exp u))
      = Complex.exp (s * u) * fermi (Real.exp u) := by
  have hE : ((Real.exp u : ℝ) : ℂ) ≠ 0 := by exact_mod_cast (Real.exp_pos u).ne'
  have hl : Complex.log ((Real.exp u : ℝ) : ℂ) = (u : ℂ) := by
    rw [← Complex.ofReal_log (Real.exp_pos u).le, Real.log_exp]
  simp only [smul_eq_mul, Complex.real_smul]
  rw [Complex.cpow_def_of_ne_zero hE, hl, ← mul_assoc, Complex.ofReal_exp, ← Complex.exp_add]
  congr 2
  ring

theorem log_integrable {s : ℂ} (hs : 0 < s.re) :
    Integrable (fun u : ℝ => Complex.exp (s * u) * fermi (Real.exp u)) := by
  have hm : MellinConvergent fermi s := mellinConvergent_of_isBigO_rpow_exp one_pos
    (fermi_continuous.locallyIntegrable.locallyIntegrableOn _) fermi_top fermi_bot hs
  have h := (integrable_comp_exp (fun t : ℝ => (t : ℂ) ^ (s - 1) • fermi t)).mpr hm
  exact h.congr (Filter.Eventually.of_forall fun u => log_form s u)

/-- PI11. The real line as the integer levels, each over one octave of the mode's energy -/
theorem levels_sum {s : ℂ} (hs : 0 < s.re) :
    ∫ u : ℝ, Complex.exp (s * u) * fermi (Real.exp u)
      = ∑' j : ℤ, ∫ v in Ioc (0 : ℝ) (Real.log 2),
          Complex.exp (s * ((v + j * Real.log 2 : ℝ) : ℂ))
            * fermi (Real.exp (v + j * Real.log 2)) := by
  have hp : 0 < Real.log 2 := Real.log_pos one_lt_two
  have hU := iUnion_Ioc_add_zsmul hp (0 : ℝ)
  have hd := pairwise_disjoint_Ioc_add_zsmul (0 : ℝ) (Real.log 2)
  have hint : IntegrableOn (fun u : ℝ => Complex.exp (s * u) * fermi (Real.exp u))
      (⋃ n : ℤ, Ioc (0 + n • Real.log 2) (0 + (n + 1) • Real.log 2)) := by
    rw [hU]
    exact (log_integrable hs).integrableOn
  have h := integral_iUnion (fun n : ℤ => measurableSet_Ioc) hd hint
  rw [hU, setIntegral_univ] at h
  rw [h]
  refine tsum_congr fun j => ?_
  have e1 : (0 : ℝ) + j • Real.log 2 = 0 + j * Real.log 2 := by rw [zsmul_eq_mul]
  have e2 : (0 : ℝ) + (j + 1) • Real.log 2 = Real.log 2 + j * Real.log 2 := by
    rw [zsmul_eq_mul]
    push_cast
    ring
  rw [e1, e2, ← intervalIntegral.integral_of_le hp.le,
    ← intervalIntegral.integral_of_le (by linarith)]
  exact (intervalIntegral.integral_comp_add_right
    (fun u : ℝ => Complex.exp (s * u) * fermi (Real.exp u)) (j * Real.log 2)).symm

/-- PI12. The term of level j: the energy read is c·2^j, the scale gate of level j -/
theorem level_term (s : ℂ) (v : ℝ) (j : ℤ) :
    Complex.exp (s * ((v + j * Real.log 2 : ℝ) : ℂ)) * fermi (Real.exp (v + j * Real.log 2))
      = Complex.exp (s * ((j * Real.log 2 : ℝ) : ℂ))
          * (Complex.exp (s * v) * fermi (Real.exp v * (2 : ℝ) ^ (j : ℝ))) := by
  have e : Real.exp (v + j * Real.log 2) = Real.exp v * (2 : ℝ) ^ (j : ℝ) := by
    rw [Real.exp_add, Real.rpow_def_of_pos two_pos, mul_comm (Real.log 2)]
  rw [e, ← mul_assoc, ← Complex.exp_add]
  congr 2
  push_cast
  ring

/-! ## The exchange rate, unary budget against binary levels, on the frequency side

The factor (1 − 2^(1−s)) is the exchange between the unary budget and its binary levels: 2^(−s) is one
level's weight and 2 is the count of units per level. PI13: it is zero exactly at the binary frequencies
on the line real part 1, heights 2π·m / log 2, and there (m ≠ 0) Planck's integral is zero. -/

/-- PI13. The exchange factor's zeros: Planck's integral is zero at s = 1 + i·2π·m / log 2, m ≠ 0 -/
theorem exchange_zeros (m : ℤ) (hm : m ≠ 0) :
    mellin fermi (1 + ((2 * Real.pi * m / Real.log 2 : ℝ) : ℂ) * Complex.I) = 0 := by
  have hL : Real.log 2 ≠ 0 := (Real.log_pos one_lt_two).ne'
  have hlog : Complex.log 2 = ((Real.log 2 : ℝ) : ℂ) := by
    rw [Complex.ofReal_log (by norm_num)]
    norm_num
  set s : ℂ := 1 + ((2 * Real.pi * m / Real.log 2 : ℝ) : ℂ) * Complex.I with hsdef
  have hre : s.re = 1 := by
    rw [hsdef, Complex.add_re, Complex.one_re, Complex.re_ofReal_mul, Complex.I_re, mul_zero,
      add_zero]
  have him : s.im = 2 * Real.pi * m / Real.log 2 := by
    rw [hsdef, Complex.add_im, Complex.one_im, Complex.im_ofReal_mul, Complex.I_im, mul_one,
      zero_add]
  have h1 : s ≠ 1 := by
    intro h
    have h0 : s.im = 0 := by rw [h]; simp
    rw [him] at h0
    have hm' : (m : ℝ) ≠ 0 := by exact_mod_cast hm
    have : 2 * Real.pi * (m : ℝ) ≠ 0 := mul_ne_zero (mul_ne_zero two_ne_zero Real.pi_ne_zero) hm'
    exact (div_ne_zero this hL) h0
  rw [mellin_fermi_strip (by rw [hre]; norm_num) h1]
  have e : (2 : ℂ) ^ (1 - s) = 1 := by
    rw [Complex.cpow_def_of_ne_zero two_ne_zero, hlog]
    have e2 : ((Real.log 2 : ℝ) : ℂ) * (1 - s) = -((m : ℂ) * (2 * Real.pi * Complex.I)) := by
      have hLc : ((Real.log 2 : ℝ) : ℂ) ≠ 0 := by exact_mod_cast hL
      rw [hsdef]
      push_cast
      field_simp
      ring
    rw [e2, Complex.exp_neg, Complex.exp_int_mul_two_pi_mul_I, inv_one]
  rw [e, sub_self, zero_mul, zero_mul]

/-! ## `RiemannHypothesis` as one statement on Planck's integral over the real line

The strip lies between the two exchange lines: the station's at real part 1 and the shadow's at real
part 0; the pair s against 1 − s swaps them and its centre is 1/2.
PI14: `RiemannHypothesis` holds exactly when Planck's integral over the real line has no zero strictly
between the centre and the station's exchange line. -/

theorem not_trivial_of_re_pos {s : ℂ} (hs : 0 < s.re) : ¬∃ n : ℕ, s = -2 * (n + 1) := by
  rintro ⟨n, hn⟩
  have hre := congrArg Complex.re hn
  have e : (-2 * ((n : ℂ) + 1)).re = -2 * ((n : ℝ) + 1) := by
    rw [show (-2 * ((n : ℂ) + 1)) = ((-2 * ((n : ℝ) + 1) : ℝ) : ℂ) by push_cast; ring,
      Complex.ofReal_re]
  rw [e] at hre
  have : (0 : ℝ) ≤ n := Nat.cast_nonneg n
  linarith

/-- PI14. `RiemannHypothesis`, read on Planck's integral over the real line -/
theorem riemannHypothesis_iff_planck_integral :
    RiemannHypothesis ↔
      ∀ s : ℂ, 1 / 2 < s.re → s.re < 1 →
        ∫ u : ℝ, Complex.exp (s * u) * fermi (Real.exp u) ≠ 0 := by
  constructor
  · intro hRH s h12 h1 hI
    have hpos : 0 < s.re := by linarith
    have hz := (zeta_zero_iff_log hpos h1).mpr hI
    have hline := hRH s hz (not_trivial_of_re_pos hpos) (fun e => by rw [e] at h1; simp at h1)
    linarith
  · intro hP s hz htriv hs1
    rcases lt_or_ge 0 s.re with hpos | hnonpos
    · rcases lt_or_ge s.re 1 with hlt | hge
      · by_contra hne
        rcases lt_or_gt_of_ne hne with hl | hr
        · have hn : ∀ n : ℕ, s ≠ -n := not_neg_nat hpos
          have hz' : riemannZeta (1 - s) = 0 := by
            rw [riemannZeta_one_sub hn hs1, hz, mul_zero]
          have hre' : (1 - s).re = 1 - s.re := by simp
          exact hP (1 - s) (by rw [hre']; linarith) (by rw [hre']; linarith)
            ((zeta_zero_iff_log (by rw [hre']; linarith) (by rw [hre']; linarith)).mp hz')
        · exact hP s hr hlt ((zeta_zero_iff_log hpos hlt).mp hz)
      · exact absurd hz (riemannZeta_ne_zero_of_one_le_re hge)
    · exact absurd ((riemannZeta_eq_zero_iff_of_re_nonpos hnonpos).mp hz) htriv

/-! ## The all-true reduction: station and shadow of the occupation

A quantum records only the all-true side; the other side of each coin is the shadow. On the occupation
the shadow is the energy −x.
PI15: station plus shadow is the whole: fermi(x) + fermi(−x) = 1.
PI16: the centre: fermi(0) = 1/2.
PI17: the occupation is 1/2 less an odd part: fermi(x) − 1/2 = −(fermi(−x) − 1/2). -/

/-- PI15. Station plus shadow is the whole -/
theorem fermi_pair (x : ℝ) : fermi x + fermi (-x) = 1 := by
  have hE : 0 < Real.exp x := Real.exp_pos x
  simp only [fermi]
  rw [← Complex.ofReal_add, Real.exp_neg]
  have h : 1 / (Real.exp x + 1) + 1 / ((Real.exp x)⁻¹ + 1) = 1 := by
    field_simp
    ring
  rw [h, Complex.ofReal_one]

/-- PI16. The centre of the all-true reduction is 1/2 -/
theorem fermi_centre : fermi 0 = 1 / 2 := by
  simp only [fermi, Real.exp_zero]
  norm_num

/-- PI17. The occupation is 1/2 less an odd part -/
theorem fermi_odd (x : ℝ) : fermi x - 1 / 2 = -(fermi (-x) - 1 / 2) := by
  linear_combination fermi_pair x

/-! ## The pair on Planck's integral, and the sum over the board's zeros

The one-level board is zero at ±(2m + 1)·π·i (`BoardPairs.zeros_written`); the heights are (2m + 1)·π.
PI18: the sum over the board's zeros, each height at the weight height^(−w), right of 1, is
      π^(−w) · (1 − 2^(−w)) · ζ(w).
PI19: THE PAIR on Planck's integral in the strip: the integral at 1 − s is the integral at s times
      factors that are written out.
PI20: a zero of the integral at s is a zero of the integral at 1 − s. -/

theorem odd_sum {s : ℂ} (hs : 1 < s.re) :
    ∑' k : ℕ, 1 / (((2 * k : ℕ) : ℂ) + 1) ^ s = (1 - 2 ^ (-s)) * riemannZeta s := by
  set b : ℕ → ℂ := fun n => 1 / ((n : ℂ) + 1) ^ s with hbdef
  have hb : Summable b := by
    have h := (summable_nat_add_iff 1).mpr (Complex.summable_one_div_nat_cpow.mpr hs)
    simpa [b] using h
  have hbe : Summable fun k => b (2 * k) := hb.comp_injective (mul_right_injective₀ two_ne_zero)
  have hbo : Summable fun k => b (2 * k + 1) :=
    hb.comp_injective (fun a c (h : 2 * a + 1 = 2 * c + 1) => by omega)
  have key1 := tsum_even_add_odd hbe hbo
  have hodd : ∀ k, b (2 * k + 1) = (2 : ℂ) ^ (-s) * b k := by
    intro k
    have e : ((2 * k + 1 : ℕ) : ℂ) + 1 = ((2 : ℕ) : ℂ) * ((k + 1 : ℕ) : ℂ) := by
      push_cast
      ring
    simp only [b]
    rw [e, Complex.natCast_mul_natCast_cpow, Complex.cpow_neg]
    push_cast
    rw [one_div, one_div, mul_inv]
  have hO : ∑' k, b (2 * k + 1) = (2 : ℂ) ^ (-s) * ∑' k, b k := by
    rw [tsum_congr hodd, tsum_mul_left]
  have hz : ∑' k, b k = riemannZeta s := (zeta_eq_tsum_one_div_nat_add_one_cpow hs).symm
  rw [hz] at hO key1
  show ∑' k, b (2 * k) = _
  linear_combination key1 - hO

/-- PI18. The sum over the board's zeros, right of 1 -/
theorem board_zeros_sum {w : ℂ} (hw : 1 < w.re) :
    ∑' m : ℕ, 1 / ((((2 * m + 1 : ℕ) : ℝ) * Real.pi : ℝ) : ℂ) ^ w
      = (Real.pi : ℂ) ^ (-w) * ((1 - 2 ^ (-w)) * riemannZeta w) := by
  rw [← odd_sum hw, ← tsum_mul_left]
  refine tsum_congr fun m => ?_
  rw [Complex.ofReal_mul, Complex.mul_cpow_ofReal_nonneg (a := ((2 * m + 1 : ℕ) : ℝ))
    (b := Real.pi) (Nat.cast_nonneg _) Real.pi_pos.le w, Complex.cpow_neg]
  simp only [one_div, mul_inv]
  push_cast
  ring

/-- PI19. THE PAIR on Planck's integral, in the strip -/
theorem planck_pair_identity {s : ℂ} (hs : 0 < s.re) (hs1 : s.re < 1) :
    (1 - 2 ^ (1 - s)) * mellin fermi (1 - s)
      = (1 - 2 ^ s) * (2 * (2 * (Real.pi : ℂ)) ^ (-s) * Complex.cos (Real.pi * s / 2))
          * Complex.Gamma (1 - s) * mellin fermi s := by
  have h1 : s ≠ 1 := fun e => by rw [e] at hs1; simp at hs1
  have hre' : (1 - s).re = 1 - s.re := by simp
  have h1' : (1 - s) ≠ 1 := by
    intro h
    have h0 : (1 - s).re = 1 := by rw [h]; simp
    rw [hre'] at h0
    linarith
  rw [mellin_fermi_strip hs h1, mellin_fermi_strip (by rw [hre']; linarith) h1', sub_sub_cancel,
    riemannZeta_one_sub (not_neg_nat hs) h1]
  ring

/-- PI20. A zero of the integral at s is a zero of the integral at 1 − s -/
theorem planck_pair {s : ℂ} (hs : 0 < s.re) (hs1 : s.re < 1) (h : mellin fermi s = 0) :
    mellin fermi (1 - s) = 0 := by
  have hre' : (1 - s).re = 1 - s.re := by simp
  have hz := (zeta_zero_iff_planck hs hs1).mpr h
  refine (zeta_zero_iff_planck (by rw [hre']; linarith) (by rw [hre']; linarith)).mp ?_
  rw [riemannZeta_one_sub (not_neg_nat hs) (fun e => by rw [e] at hs1; simp at hs1), hz, mul_zero]

/-! ## Whole exponents of a prime (FL1 to FL3)

FL1: a prime to a rational exponent a/b that is a whole number forces a/b to be whole.
FL2: a whole number strictly between 0 and 2 is 1.
FL3: `RiemannHypothesis` restated on the pair's exponent at every zero of Planck's integral in the
     strip. -/

/-- FL1. A Nat has no fractional multiplicity -/
theorem whole_multiplicity {p : ℕ} (hp : p.Prime) {a b m : ℕ} (hb : 0 < b)
    (h : (p : ℝ) ^ ((a : ℝ) / (b : ℝ)) = (m : ℝ)) : ∃ c : ℕ, a = b * c := by
  have hp0 : (0 : ℝ) ≤ p := Nat.cast_nonneg p
  have hb' : (b : ℝ) ≠ 0 := by exact_mod_cast hb.ne'
  have e : ((p : ℝ) ^ ((a : ℝ) / (b : ℝ))) ^ b = (p : ℝ) ^ a := by
    rw [← Real.rpow_natCast, ← Real.rpow_mul hp0, div_mul_cancel₀ _ hb', Real.rpow_natCast]
  rw [h] at e
  have e' : m ^ b = p ^ a := by exact_mod_cast e
  have hdvd : m ∣ p ^ a := e' ▸ dvd_pow_self m hb.ne'
  obtain ⟨c, _, rfl⟩ := (Nat.dvd_prime_pow hp).mp hdvd
  rw [← pow_mul] at e'
  have := Nat.pow_right_injective hp.two_le e'
  exact ⟨c, by rw [← this, mul_comm]⟩

/-- FL2. A whole multiplicity strictly between 0 and 2 is 1 -/
theorem half_of_whole {σ : ℝ} (h0 : 0 < σ) (h1 : σ < 1) {k : ℕ} (hk : 2 * σ = k) : σ = 1 / 2 := by
  have a : 0 < k := by exact_mod_cast (by linarith : (0 : ℝ) < k)
  have b : k < 2 := by exact_mod_cast (by linarith : (k : ℝ) < 2)
  have c : k = 1 := by omega
  rw [c] at hk
  push_cast at hk
  linarith

/-- FL3. `RiemannHypothesis` in frequency language -/
theorem riemannHypothesis_iff_whole_multiplicity :
    RiemannHypothesis ↔
      ∀ s : ℂ, 0 < s.re → s.re < 1 →
        ∫ u : ℝ, Complex.exp (s * u) * fermi (Real.exp u) = 0 →
        ∃ p : ℕ, p.Prime ∧ ∃ k : ℕ, (p : ℝ) ^ (2 * s.re) = (p : ℝ) ^ k := by
  constructor
  · intro hRH s h0 h1 hI
    have hz := (zeta_zero_iff_log h0 h1).mpr hI
    have hline := hRH s hz (not_trivial_of_re_pos h0) (fun e => by rw [e] at h1; simp at h1)
    refine ⟨2, Nat.prime_two, 1, ?_⟩
    rw [hline]
    norm_num
  · intro hP
    rw [riemannHypothesis_iff_planck_integral]
    intro s h12 h1 hI
    obtain ⟨p, hp, k, hk⟩ := hP s (by linarith) h1 hI
    have hp0 : (0 : ℝ) < p := by exact_mod_cast hp.pos
    have hlog : Real.log p ≠ 0 := (Real.log_pos (by exact_mod_cast hp.one_lt)).ne'
    have hl := congrArg Real.log hk
    rw [Real.log_rpow hp0, Real.log_pow] at hl
    have h2 : 2 * s.re = k := mul_right_cancel₀ hlog hl
    have := half_of_whole (by linarith) h1 h2
    linarith

/-! ## The occupancy in Planck's law

`occ x = 1 / (e^x + 1)` is the occupancy of a mode at the real energy x (fermi is its cast).
OC1: on the station side (x > 0) the occupancy is strictly between 0 and 1/2.
OC2: on the shadow side (x < 0) it is strictly between 1/2 and 1.
OC3: NO MODE ON THE STATION SIDE HAS OCCUPANCY BETWEEN 1/2 AND 1. -/

/-- the occupancy of a mode at the real energy x -/
noncomputable def occ (x : ℝ) : ℝ := 1 / (Real.exp x + 1)

theorem fermi_eq_occ (x : ℝ) : fermi x = ((occ x : ℝ) : ℂ) := rfl

/-- OC1. Station side: occupancy strictly between 0 and 1/2 -/
theorem occ_station {x : ℝ} (hx : 0 < x) : 0 < occ x ∧ occ x < 1 / 2 := by
  have h1 : 1 < Real.exp x := by
    have := Real.exp_lt_exp.mpr hx
    rwa [Real.exp_zero] at this
  constructor
  · unfold occ; positivity
  · unfold occ
    rw [div_lt_div_iff₀ (by linarith) (by norm_num)]
    linarith

/-- OC2. Shadow side: occupancy strictly between 1/2 and 1 -/
theorem occ_shadow {x : ℝ} (hx : x < 0) : 1 / 2 < occ x ∧ occ x < 1 := by
  have h0 : 0 < Real.exp x := Real.exp_pos x
  have h1 : Real.exp x < 1 := by
    have := Real.exp_lt_exp.mpr hx
    rwa [Real.exp_zero] at this
  constructor
  · unfold occ
    rw [div_lt_div_iff₀ (by norm_num) (by linarith)]
    linarith
  · unfold occ
    rw [div_lt_one (by linarith)]
    linarith

/-- OC3. No mode on the station side has occupancy between 1/2 and 1 -/
theorem no_station_occupancy_between : ¬∃ x : ℝ, 0 < x ∧ 1 / 2 < occ x ∧ occ x < 1 := by
  rintro ⟨x, hx, h, _⟩
  linarith [(occ_station hx).2]

end PlanckIntegral
end Traditional
end InformationTheory
