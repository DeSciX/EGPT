-- EGPT — Electronic Graph Paper Theory
-- Copyright (C) 2026 Essam Abadir
-- Licensed under the DeSciX Community Source Code License (DCSL) v1.0.
-- See LICENSE and DeSciX_Community_License_v1.pdf in the repository root.
-- Provided WITHOUT ANY WARRANTY. See the DCSL for details.

module

public import Mathlib.NumberTheory.LSeries.Nonvanishing
public import Mathlib.NumberTheory.EulerProduct.DirichletLSeries
public import Mathlib.NumberTheory.SumPrimeReciprocals
public import Mathlib.Analysis.Complex.LocallyUniformLimit
public import Mathlib.Analysis.SpecialFunctions.Complex.LogBounds
public import Mathlib.Analysis.Analytic.Uniqueness

/-!
# Traditional: ModesInStrip: the modes' own sum, taken into the strip

Each prime family p contributes −log(1 − p^(−s)) = p^(−s) + p^(−2s)/2 + p^(−3s)/3 + …: the family taken
once, twice, three times, …
MS1: everything from the family taken TWICE upward sums over all the families for every s right of 1/2.
     The line 1/2 is exactly where the pair's exponent 2·(real part) passes 1.
MS2: right of 1, ζ is e^(the families taken once) times e^(the families taken twice and more).
-/

/-! In the standard dress (`Traditional/`), outside the core; statements print `Classical.choice`. -/

@[expose] public section

namespace InformationTheory
namespace Traditional
namespace ModesInStrip

theorem weight_norm (p : ℕ) (hp : 0 < p) (s : ℂ) : ‖(p : ℂ) ^ (-s)‖ = (p : ℝ) ^ (-s.re) := by
  rw [Complex.norm_natCast_cpow_of_pos hp]
  simp

/-- MS1. Twice and upward: summable over all the families, for every s right of 1/2 -/
theorem twice_and_up_summable {s : ℂ} (hs : 1 / 2 < s.re) :
    Summable (fun p : Nat.Primes =>
      -Complex.log (1 - ((p : ℕ) : ℂ) ^ (-s)) - ((p : ℕ) : ℂ) ^ (-s)) := by
  set c : ℝ := (2 : ℝ) ^ (-(1 / 2 : ℝ)) with hc
  have hc1 : c < 1 := Real.rpow_lt_one_of_one_lt_of_neg one_lt_two (by norm_num)
  have hsum : Summable (fun p : Nat.Primes => (1 - c)⁻¹ / 2 * ((p : ℕ) : ℝ) ^ (-(2 * s.re))) :=
    (Nat.Primes.summable_rpow.mpr (by linarith)).mul_left _
  refine Summable.of_norm_bounded hsum fun p => ?_
  have hp2 : (2 : ℝ) ≤ ((p : ℕ) : ℝ) := by exact_mod_cast p.prop.two_le
  have hp0 : (0 : ℝ) < ((p : ℕ) : ℝ) := by linarith
  set z : ℂ := ((p : ℕ) : ℂ) ^ (-s) with hz
  have hzn : ‖z‖ = ((p : ℕ) : ℝ) ^ (-s.re) := weight_norm p p.prop.pos s
  have hzc : ‖z‖ ≤ c := by
    rw [hzn]
    calc ((p : ℕ) : ℝ) ^ (-s.re) ≤ (2 : ℝ) ^ (-s.re) :=
          Real.rpow_le_rpow_of_nonpos (by norm_num) hp2 (by linarith)
      _ ≤ (2 : ℝ) ^ (-(1 / 2 : ℝ)) :=
          Real.rpow_le_rpow_of_exponent_le one_le_two (by linarith)
  have hz1 : ‖-z‖ < 1 := by rw [norm_neg]; linarith
  have hb := Complex.norm_log_one_add_sub_self_le hz1
  rw [norm_neg] at hb
  have e : -Complex.log (1 - z) - z = -(Complex.log (1 + -z) - -z) := by
    rw [← sub_eq_add_neg]
    ring
  rw [e, norm_neg]
  have hsq : ‖z‖ ^ 2 = ((p : ℕ) : ℝ) ^ (-(2 * s.re)) := by
    rw [hzn, ← Real.rpow_natCast, ← Real.rpow_mul hp0.le]
    congr 1
    push_cast
    ring
  have hinv : (1 - ‖z‖)⁻¹ ≤ (1 - c)⁻¹ := inv_anti₀ (by linarith) (by linarith)
  calc ‖Complex.log (1 + -z) - -z‖ ≤ ‖z‖ ^ 2 * (1 - ‖z‖)⁻¹ / 2 := hb
    _ ≤ ‖z‖ ^ 2 * (1 - c)⁻¹ / 2 := by
        apply div_le_div_of_nonneg_right _ (by norm_num)
        exact mul_le_mul_of_nonneg_left hinv (by positivity)
    _ = (1 - c)⁻¹ / 2 * ((p : ℕ) : ℝ) ^ (-(2 * s.re)) := by rw [hsq]; ring

/-- the families taken once: summable right of 1 -/
theorem once_summable {s : ℂ} (hs : 1 < s.re) :
    Summable (fun p : Nat.Primes => ((p : ℕ) : ℂ) ^ (-s)) := by
  refine Summable.of_norm ?_
  have h := Nat.Primes.summable_rpow.mpr (show -s.re < -1 by linarith)
  refine h.congr fun p => ?_
  exact (weight_norm p p.prop.pos s).symm

/-- MS2. Right of 1: ζ is e^(the families once) times e^(the families twice and more) -/
theorem zeta_once_times_rest {s : ℂ} (hs : 1 < s.re) :
    riemannZeta s
      = Complex.exp (∑' p : Nat.Primes, ((p : ℕ) : ℂ) ^ (-s))
        * Complex.exp (∑' p : Nat.Primes,
            (-Complex.log (1 - ((p : ℕ) : ℂ) ^ (-s)) - ((p : ℕ) : ℂ) ^ (-s))) := by
  rw [← Complex.exp_add, ← (once_summable hs).tsum_add (twice_and_up_summable (by linarith)),
    ← riemannZeta_eulerProduct_exp_log hs]
  congr 1
  refine tsum_congr fun p => ?_
  ring

/-! ## The families taken twice and more, as one function with no zero right of 1/2

MS3: the term of one family is bounded, on every half plane right of a > 1/2, by a constant times p^(−2a).
MS4: `rest s`, the sum over all the families of the family taken twice and more, is analytic right of 1/2.
MS5: for ANY continuation E of e^(the families taken once) to the half plane right of 1/2 less the
     point 1, ζ = E · e^(rest) there, and e^(rest) is never zero.
MS6: `RiemannHypothesis` holds exactly when E has no zero with real part strictly between 1/2 and 1.
MS7: such an E exists. -/

/-- the family p taken twice and more, at s -/
noncomputable def term (p : Nat.Primes) (s : ℂ) : ℂ :=
  -Complex.log (1 - ((p : ℕ) : ℂ) ^ (-s)) - ((p : ℕ) : ℂ) ^ (-s)

/-- the sum over all the families -/
noncomputable def rest (s : ℂ) : ℂ := ∑' p : Nat.Primes, term p s

noncomputable def cst : ℝ := (1 - (2 : ℝ) ^ (-(1 / 2 : ℝ)))⁻¹ / 2

theorem weight_lt_one (p : Nat.Primes) {s : ℂ} (hs : 0 < s.re) : ‖((p : ℕ) : ℂ) ^ (-s)‖ < 1 := by
  rw [weight_norm p p.prop.pos s]
  exact Real.rpow_lt_one_of_one_lt_of_neg (by exact_mod_cast p.prop.one_lt) (by linarith)

/-- MS3. One family's term, on the half plane right of a > 1/2 -/
theorem term_norm_le {a : ℝ} (ha : 1 / 2 < a) (p : Nat.Primes) {s : ℂ} (hs : a < s.re) :
    ‖term p s‖ ≤ cst * ((p : ℕ) : ℝ) ^ (-(2 * a)) := by
  have hc1 : (2 : ℝ) ^ (-(1 / 2 : ℝ)) < 1 :=
    Real.rpow_lt_one_of_one_lt_of_neg one_lt_two (by norm_num)
  have hp2 : (2 : ℝ) ≤ ((p : ℕ) : ℝ) := by exact_mod_cast p.prop.two_le
  have hp0 : (0 : ℝ) < ((p : ℕ) : ℝ) := by linarith
  have hzn : ‖((p : ℕ) : ℂ) ^ (-s)‖ = ((p : ℕ) : ℝ) ^ (-s.re) := weight_norm p p.prop.pos s
  have hzc : ‖((p : ℕ) : ℂ) ^ (-s)‖ ≤ (2 : ℝ) ^ (-(1 / 2 : ℝ)) := by
    rw [hzn]
    calc ((p : ℕ) : ℝ) ^ (-s.re) ≤ (2 : ℝ) ^ (-s.re) :=
          Real.rpow_le_rpow_of_nonpos (by norm_num) hp2 (by linarith)
      _ ≤ (2 : ℝ) ^ (-(1 / 2 : ℝ)) :=
          Real.rpow_le_rpow_of_exponent_le one_le_two (by linarith)
  have hz1 : ‖-(((p : ℕ) : ℂ) ^ (-s))‖ < 1 := by rw [norm_neg]; linarith
  have hb := Complex.norm_log_one_add_sub_self_le hz1
  rw [norm_neg] at hb
  have e : term p s = -(Complex.log (1 + -(((p : ℕ) : ℂ) ^ (-s))) - -(((p : ℕ) : ℂ) ^ (-s))) := by
    unfold term
    rw [← sub_eq_add_neg]
    ring
  rw [e, norm_neg]
  have hsq : ‖((p : ℕ) : ℂ) ^ (-s)‖ ^ 2 ≤ ((p : ℕ) : ℝ) ^ (-(2 * a)) := by
    rw [hzn, ← Real.rpow_natCast, ← Real.rpow_mul hp0.le]
    apply Real.rpow_le_rpow_of_exponent_le (by linarith)
    push_cast
    linarith
  have hinv : (1 - ‖((p : ℕ) : ℂ) ^ (-s)‖)⁻¹ ≤ (1 - (2 : ℝ) ^ (-(1 / 2 : ℝ)))⁻¹ :=
    inv_anti₀ (by linarith) (by linarith)
  have hpos : (0 : ℝ) ≤ (1 - (2 : ℝ) ^ (-(1 / 2 : ℝ)))⁻¹ := inv_nonneg.mpr (by linarith)
  calc ‖Complex.log (1 + -(((p : ℕ) : ℂ) ^ (-s))) - -(((p : ℕ) : ℂ) ^ (-s))‖
      ≤ ‖((p : ℕ) : ℂ) ^ (-s)‖ ^ 2 * (1 - ‖((p : ℕ) : ℂ) ^ (-s)‖)⁻¹ / 2 := hb
    _ ≤ ((p : ℕ) : ℝ) ^ (-(2 * a)) * (1 - (2 : ℝ) ^ (-(1 / 2 : ℝ)))⁻¹ / 2 := by
        apply div_le_div_of_nonneg_right _ (by norm_num)
        exact mul_le_mul hsq hinv (inv_nonneg.mpr (by linarith)) (Real.rpow_nonneg hp0.le _)
    _ = cst * ((p : ℕ) : ℝ) ^ (-(2 * a)) := by unfold cst; ring

theorem term_differentiableAt (p : Nat.Primes) {s : ℂ} (hs : 0 < s.re) :
    DifferentiableAt ℂ (term p) s := by
  have hp : (((p : ℕ) : ℂ)) ≠ 0 := Nat.cast_ne_zero.mpr p.prop.ne_zero
  have hcp : DifferentiableAt ℂ (fun s : ℂ => ((p : ℕ) : ℂ) ^ (-s)) s :=
    (differentiableAt_id.neg).const_cpow (Or.inl hp)
  have hlt := weight_lt_one p hs
  have hre : (((p : ℕ) : ℂ) ^ (-s)).re ≤ ‖((p : ℕ) : ℂ) ^ (-s)‖ :=
    (le_abs_self _).trans (Complex.abs_re_le_norm _)
  have hslit : 1 - ((p : ℕ) : ℂ) ^ (-s) ∈ Complex.slitPlane :=
    Complex.mem_slitPlane_iff.mpr (Or.inl (by rw [Complex.sub_re, Complex.one_re]; linarith))
  exact ((((differentiableAt_const (1 : ℂ)).sub hcp).clog hslit).neg).sub hcp

/-- MS4. The families taken twice and more: analytic right of 1/2 -/
theorem rest_differentiableAt {s : ℂ} (hs : 1 / 2 < s.re) : DifferentiableAt ℂ rest s := by
  set a : ℝ := (1 / 2 + s.re) / 2 with ha
  have ha1 : 1 / 2 < a := by rw [ha]; linarith
  have ha2 : a < s.re := by rw [ha]; linarith
  have ha0 : (0 : ℝ) < a := by linarith
  have hopen : IsOpen {w : ℂ | a < w.re} := isOpen_lt continuous_const Complex.continuous_re
  have hsum : Summable (fun p : Nat.Primes => cst * ((p : ℕ) : ℝ) ^ (-(2 * a))) :=
    (Nat.Primes.summable_rpow.mpr (by linarith)).mul_left _
  have h := Complex.differentiableOn_tsum_of_summable_norm hsum
    (fun p w hw => (term_differentiableAt p (lt_trans ha0 hw)).differentiableWithinAt)
    hopen (fun p w hw => term_norm_le ha1 p hw)
  exact h.differentiableAt (hopen.mem_nhds ha2)

theorem rest_eq_once_split {s : ℂ} (hs : 1 < s.re) :
    riemannZeta s = Complex.exp (∑' p : Nat.Primes, ((p : ℕ) : ℂ) ^ (-s)) * Complex.exp (rest s) :=
  zeta_once_times_rest hs

def Cp : Set ℂ := {s | 1 / 2 < s.re ∧ s.re - 1 < s.im}
def Cm : Set ℂ := {s | 1 / 2 < s.re ∧ s.re - 1 < -s.im}

theorem Cp_open : IsOpen Cp := by
  show IsOpen ({s : ℂ | 1 / 2 < s.re} ∩ {s : ℂ | s.re - 1 < s.im})
  exact (isOpen_lt continuous_const Complex.continuous_re).inter
    (isOpen_lt (f := fun s : ℂ => s.re - 1) (g := fun s : ℂ => s.im) (by fun_prop) (by fun_prop))

theorem Cm_open : IsOpen Cm := by
  show IsOpen ({s : ℂ | 1 / 2 < s.re} ∩ {s : ℂ | s.re - 1 < -s.im})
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

/-- the half plane right of 1/2, less the point 1 -/
def U : Set ℂ := {s | 1 / 2 < s.re ∧ s ≠ 1}

theorem eq_on_region {C : Set ℂ} (hCo : IsOpen C) (hCc : IsPreconnected C) (hCU : C ⊆ U)
    {s0 : ℂ} (hs0 : s0 ∈ C) (hs0re : 1 < s0.re) (E : ℂ → ℂ) (hE : DifferentiableOn ℂ E U)
    (hEs : ∀ s : ℂ, 1 < s.re → E s = Complex.exp (∑' p : Nat.Primes, ((p : ℕ) : ℂ) ^ (-s))) :
    Set.EqOn riemannZeta (fun s => E s * Complex.exp (rest s)) C := by
  have ha : AnalyticOnNhd ℂ riemannZeta C :=
    DifferentiableOn.analyticOnNhd
      (fun s hs => (differentiableAt_riemannZeta (hCU hs).2).differentiableWithinAt) hCo
  have hb : AnalyticOnNhd ℂ (fun s => E s * Complex.exp (rest s)) C :=
    DifferentiableOn.analyticOnNhd
      (fun s hs => (((hE.mono hCU).differentiableAt (hCo.mem_nhds hs)).mul
        (rest_differentiableAt (hCU hs).1).cexp).differentiableWithinAt) hCo
  refine ha.eqOn_of_preconnected_of_eventuallyEq hb hCc hs0 ?_
  filter_upwards [(isOpen_lt continuous_const Complex.continuous_re).mem_nhds
    (show s0 ∈ {s : ℂ | 1 < s.re} from hs0re)] with s hs
  show riemannZeta s = E s * Complex.exp (rest s)
  rw [hEs s hs]
  exact rest_eq_once_split hs

/-- MS5. For any continuation E of e^(the families taken once): ζ = E · e^(rest) right of 1/2 -/
theorem zeta_eq_E_mul {E : ℂ → ℂ} (hE : DifferentiableOn ℂ E U)
    (hEs : ∀ s : ℂ, 1 < s.re → E s = Complex.exp (∑' p : Nat.Primes, ((p : ℕ) : ℂ) ^ (-s)))
    {s : ℂ} (hs : 1 / 2 < s.re) (h1 : s ≠ 1) :
    riemannZeta s = E s * Complex.exp (rest s) := by
  by_cases hre : 1 < s.re
  · rw [hEs s hre]
    exact rest_eq_once_split hre
  · push Not at hre
    by_cases him : s.re - 1 < s.im
    · have h0 : (2 + 2 * Complex.I : ℂ) ∈ Cp := by
        show (1 / 2 : ℝ) < (2 + 2 * Complex.I : ℂ).re ∧
          (2 + 2 * Complex.I : ℂ).re - 1 < (2 + 2 * Complex.I : ℂ).im
        norm_num
      exact eq_on_region Cp_open Cp_convex.isPreconnected
        (fun s hs => ⟨hs.1, fun e => one_notMem_Cp (e ▸ hs)⟩) h0 (by norm_num) E hE hEs
        (show s ∈ Cp from ⟨hs, him⟩)
    · push Not at him
      have him' : s.re - 1 < -s.im := by
        rcases hre.lt_or_eq with h | h
        · linarith
        · have hne : s.im ≠ 0 := fun h0 => h1 (Complex.ext (by simpa using h) (by simpa using h0))
          have hlt : s.im < 0 := lt_of_le_of_ne (by linarith) hne
          linarith
      have h0 : (2 - 2 * Complex.I : ℂ) ∈ Cm := by
        show (1 / 2 : ℝ) < (2 - 2 * Complex.I : ℂ).re ∧
          (2 - 2 * Complex.I : ℂ).re - 1 < -(2 - 2 * Complex.I : ℂ).im
        norm_num
      exact eq_on_region Cm_open Cm_convex.isPreconnected
        (fun s hs => ⟨hs.1, fun e => one_notMem_Cm (e ▸ hs)⟩) h0 (by norm_num) E hE hEs
        (show s ∈ Cm from ⟨hs, him'⟩)

theorem not_neg_nat {s : ℂ} (hs : 0 < s.re) : ∀ m : ℕ, s ≠ -m := by
  intro m h
  have e : (-(m : ℂ)).re = -(m : ℝ) := by simp
  have hm : (0 : ℝ) ≤ m := Nat.cast_nonneg m
  rw [h, e] at hs
  linarith

theorem rh_iff_no_zero_right :
    RiemannHypothesis ↔ ∀ s : ℂ, 1 / 2 < s.re → s.re < 1 → riemannZeta s ≠ 0 := by
  constructor
  · intro hRH s h12 h1 hz
    have hpos : 0 < s.re := by linarith
    have htriv : ¬∃ n : ℕ, s = -2 * (n + 1) := by
      rintro ⟨n, hn⟩
      have hre := congrArg Complex.re hn
      have e : (-2 * ((n : ℂ) + 1)).re = -2 * ((n : ℝ) + 1) := by
        rw [show (-2 * ((n : ℂ) + 1)) = ((-2 * ((n : ℝ) + 1) : ℝ) : ℂ) by push_cast; ring,
          Complex.ofReal_re]
      rw [e] at hre
      have : (0 : ℝ) ≤ n := Nat.cast_nonneg n
      linarith
    have hline := hRH s hz htriv (fun e => by rw [e] at h1; simp at h1)
    linarith
  · intro hP s hz htriv hs1
    rcases lt_or_ge 0 s.re with hpos | hnonpos
    · rcases lt_or_ge s.re 1 with hlt | hge
      · by_contra hne
        rcases lt_or_gt_of_ne hne with hl | hr
        · have hz' : riemannZeta (1 - s) = 0 := by
            rw [riemannZeta_one_sub (not_neg_nat hpos) hs1, hz, mul_zero]
          have hre' : (1 - s).re = 1 - s.re := by simp
          exact hP (1 - s) (by rw [hre']; linarith) (by rw [hre']; linarith) hz'
        · exact hP s hr hlt hz
      · exact absurd hz (riemannZeta_ne_zero_of_one_le_re hge)
    · exact absurd ((riemannZeta_eq_zero_iff_of_re_nonpos hnonpos).mp hz) htriv

/-- MS6. `RiemannHypothesis` rests on the families taken once, and on nothing else -/
theorem riemannHypothesis_iff_once {E : ℂ → ℂ} (hE : DifferentiableOn ℂ E U)
    (hEs : ∀ s : ℂ, 1 < s.re → E s = Complex.exp (∑' p : Nat.Primes, ((p : ℕ) : ℂ) ^ (-s))) :
    RiemannHypothesis ↔ ∀ s : ℂ, 1 / 2 < s.re → s.re < 1 → E s ≠ 0 := by
  rw [rh_iff_no_zero_right]
  have key : ∀ s : ℂ, 1 / 2 < s.re → s.re < 1 → (riemannZeta s ≠ 0 ↔ E s ≠ 0) := by
    intro s h12 h1
    rw [zeta_eq_E_mul hE hEs h12 (fun e => by rw [e] at h1; simp at h1)]
    exact ⟨fun h hE0 => h (by rw [hE0, zero_mul]),
      fun h => mul_ne_zero h (Complex.exp_ne_zero _)⟩
  exact ⟨fun h s h12 h1 => (key s h12 h1).mp (h s h12 h1),
    fun h s h12 h1 => (key s h12 h1).mpr (h s h12 h1)⟩

/-- MS7. A continuation of e^(the families taken once) exists -/
theorem once_continues :
    ∃ E : ℂ → ℂ, DifferentiableOn ℂ E U ∧
      ∀ s : ℂ, 1 < s.re → E s = Complex.exp (∑' p : Nat.Primes, ((p : ℕ) : ℂ) ^ (-s)) := by
  refine ⟨fun s => riemannZeta s / Complex.exp (rest s), ?_, ?_⟩
  · intro s hs
    exact ((differentiableAt_riemannZeta hs.2).div (rest_differentiableAt hs.1).cexp
      (Complex.exp_ne_zero _)).differentiableWithinAt
  · intro s hs
    show riemannZeta s / Complex.exp (rest s) = _
    rw [rest_eq_once_split hs, mul_div_assoc, div_self (Complex.exp_ne_zero _), mul_one]

end ModesInStrip
end Traditional
end InformationTheory
