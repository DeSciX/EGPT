-- EGPT — Electronic Graph Paper Theory
-- Copyright (C) 2026 Essam Abadir
-- Licensed under the DeSciX Community Source Code License (DCSL) v1.0.
-- See LICENSE and DeSciX_Community_License_v1.pdf in the repository root.
-- Provided WITHOUT ANY WARRANTY. See the DCSL for details.

module

public import LongWay.Traditional.Reflection

/-!
# Traditional: the completed generator as station plus shadow over the walled levels

The levels are `v ≥ 0` on one side of the wall `v = 0`; the levels below the wall are the same
levels seen in it. Each level carries one object read from the generator, `wallObject v =
K(e^v) − 1` with `K = HurwitzZeta.evenKernel 0` (Mathlib's theta kernel). The point `s` reads level
`v` with the STATION weight `e^(s v/2)` and the SHADOW weight `e^((1−s) v/2)`. Mathlib builds
`completedRiemannZeta` as half the Mellin object of `hurwitzEvenFEPair 0` at `s/2`, less two pole
terms (`completedRiemannZeta_eq`); the Mellin object is the integral over every real level of the
modified kernel `f_modif` (`WeakFEPair.Λ₀ = mellin f_modif`). Splitting that integral at the wall and
reading the levels below it through `Reflection.theta_even` folds it onto the walled levels.
Nothing here states or proves `RiemannHypothesisWN → RiemannHypothesis`, and nothing takes a
hypothesis about the zeros.

## Main statements
* (W1) THE FOLD. `fold`: `Λ(s) = (∫_{v>0} (station + shadow) · wallObject v) / 2 − wallTerms s`,
  for every `s`, with `wallTerms s = 1/s + 1/(1−s)` (Mathlib's two pole terms, carried exactly;
  `wallTerms_eq`); `fold_integrableOn`. The steps: `level_above`,
  `level_below` (the wall), `lambda0_line`, `line_integrable`, `parts_integrable`, `lambda0_fold`.
* (W2) STATION PLUS SHADOW ON ONE LEVEL. `standing_cosh`: station + shadow
  `= 2 e^(v/4) cosh((s − 1/2) v/2)`; `cosh_parts`, `standing_parts`, `standing_re`
  (`2 e^(v/4) cosh(a v/2) cos(τ v/2)`), `standing_im` (`2 e^(v/4) sinh(a v/2) sin(τ v/2)`),
  `a = σ − 1/2`.
* (W3) AT THE CENTRE. `standing_im_centre`, `wallTerms_centre_im`, `centre_sinh_sum`.
* (W4) EQUAL STRENGTH. `equal_strength` (`EqualParts.equal_parts_iff` at the fold's weights),
  `fold_budget`, `fold_budget_norm`.

Mathlib's reals and analysis are used (`completedRiemannZeta_eq`, `WeakFEPair.f_modif`,
`IsStrongFEPair.hasMellin`, `integral_comp_exp`, `integral_comp_neg_Ioi` as transports);
statements print `Classical.choice`.
-/

@[expose] public section

namespace InformationTheory
namespace Traditional
namespace StandingWave

open MeasureTheory Set ComplexConjugate

/-- the object one walled level `v` carries: the theta kernel at the level's count, less its constant
term at infinity, `K(e^v) − 1` -/
noncomputable def wallObject (v : ℝ) : ℝ := HurwitzZeta.evenKernel 0 (Real.exp v) - 1

/-- the station weight of level `v` at the point `s` (the fold's units: `s/2` on the level) -/
noncomputable def station (s : ℂ) (v : ℝ) : ℂ := Complex.exp (s / 2 * v)

/-- the shadow weight of level `v` at the point `s`: the station weight at `1 − s` -/
noncomputable def shadow (s : ℂ) (v : ℝ) : ℂ := Complex.exp ((1 - s) / 2 * v)

/-- the boundary terms of Mathlib's construction, its two poles, as one object -/
noncomputable def wallTerms (s : ℂ) : ℂ := 1 / s + 1 / (1 - s)

/-- Mathlib's modified kernel above the wall (`x > 1`) -/
theorem f_modif_above {x : ℝ} (hx : 1 < x) :
    (HurwitzZeta.hurwitzEvenFEPair 0).f_modif x = ((HurwitzZeta.evenKernel 0 x : ℝ) : ℂ) - 1 := by
  simp [WeakFEPair.f_modif, HurwitzZeta.hurwitzEvenFEPair, Set.indicator, hx, not_lt.mpr hx.le]

/-- Mathlib's modified kernel below the wall (`0 < x < 1`) -/
theorem f_modif_below {x : ℝ} (h0 : 0 < x) (h1 : x < 1) :
    (HurwitzZeta.hurwitzEvenFEPair 0).f_modif x
      = ((HurwitzZeta.evenKernel 0 x : ℝ) : ℂ) - ((x ^ (-(1 / 2 : ℝ)) : ℝ) : ℂ) := by
  simp [WeakFEPair.f_modif, HurwitzZeta.hurwitzEvenFEPair, Set.indicator, h0, h1, not_lt.mpr h1.le]

/-- (W1) on a level `v > 0` the modified kernel is the level's object -/
theorem level_above {v : ℝ} (hv : 0 < v) :
    (HurwitzZeta.hurwitzEvenFEPair 0).f_modif (Real.exp v) = (wallObject v : ℂ) := by
  rw [f_modif_above (Real.one_lt_exp_iff.mpr hv), wallObject]
  push_cast; ring

/-- (W1) THE WALL: the level `−v` below the wall carries `e^(v/2)` times the object of the level `v`
(`Reflection.theta_even`) -/
theorem level_below {v : ℝ} (hv : 0 < v) :
    (HurwitzZeta.hurwitzEvenFEPair 0).f_modif (Real.exp (-v))
      = ((Real.exp (v / 2) : ℝ) : ℂ) * (wallObject v : ℂ) := by
  rw [f_modif_below (Real.exp_pos _) (Real.exp_lt_one_iff.mpr (by linarith)), wallObject]
  have ht := Reflection.theta_even v
  have hk : HurwitzZeta.evenKernel 0 (Real.exp (-v)) = Real.exp (v / 2) * HurwitzZeta.evenKernel 0 (Real.exp v) := by
    have h4 : Real.exp (-v / 4) ≠ 0 := (Real.exp_pos _).ne'
    have e : Real.exp (v / 2) = Real.exp (v / 4) / Real.exp (-v / 4) := by
      rw [← Real.exp_sub]; congr 1; ring
    rw [e, div_mul_eq_mul_div, ht]
    field_simp
  have hp : Real.exp (-v) ^ (-(1 / 2 : ℝ)) = Real.exp (v / 2) := by
    rw [← Real.exp_mul]; congr 1; ring
  rw [hk, hp]
  push_cast; ring

/-- (W1) Mathlib's Mellin object as an integral over every real level (`integral_comp_exp`) -/
theorem lambda0_line (z : ℂ) :
    (HurwitzZeta.hurwitzEvenFEPair 0).Λ₀ z
      = ∫ u : ℝ, Complex.exp (z * u) * (HurwitzZeta.hurwitzEvenFEPair 0).f_modif (Real.exp u) := by
  show mellin _ z = _
  unfold mellin
  rw [← integral_comp_exp (fun t : ℝ => (t : ℂ) ^ (z - 1) • (HurwitzZeta.hurwitzEvenFEPair 0).f_modif t)]
  refine integral_congr_ae (Filter.Eventually.of_forall fun u => ?_)
  have hE : ((Real.exp u : ℝ) : ℂ) ≠ 0 := by exact_mod_cast (Real.exp_pos u).ne'
  have hl : Complex.log ((Real.exp u : ℝ) : ℂ) = (u : ℂ) := by
    rw [← Complex.ofReal_log (Real.exp_pos u).le, Real.log_exp]
  simp only [smul_eq_mul, Complex.real_smul]
  rw [Complex.cpow_def_of_ne_zero hE, hl, ← mul_assoc, Complex.ofReal_exp, ← Complex.exp_add]
  congr 2
  ring

/-- (W1) the integrand over every real level is integrable (`IsStrongFEPair.hasMellin`, a transport) -/
theorem line_integrable (z : ℂ) :
    Integrable (fun u : ℝ => Complex.exp (z * u) * (HurwitzZeta.hurwitzEvenFEPair 0).f_modif (Real.exp u)) := by
  have hm : MellinConvergent (HurwitzZeta.hurwitzEvenFEPair 0).f_modif z :=
    ((HurwitzZeta.hurwitzEvenFEPair 0).isStrongFEPair_toStrongFEPair.hasMellin z).1
  have h := (integrable_comp_exp (fun t : ℝ => (t : ℂ) ^ (z - 1) • (HurwitzZeta.hurwitzEvenFEPair 0).f_modif t)).mpr hm
  refine h.congr (Filter.Eventually.of_forall fun u => ?_)
  have hE : ((Real.exp u : ℝ) : ℂ) ≠ 0 := by exact_mod_cast (Real.exp_pos u).ne'
  have hl : Complex.log ((Real.exp u : ℝ) : ℂ) = (u : ℂ) := by
    rw [← Complex.ofReal_log (Real.exp_pos u).le, Real.log_exp]
  simp only [smul_eq_mul, Complex.real_smul]
  rw [Complex.cpow_def_of_ne_zero hE, hl, ← mul_assoc, Complex.ofReal_exp, ← Complex.exp_add]
  congr 2
  ring

/-- (W1) a level below the wall, read on its mirror above it -/
theorem level_minus (z : ℂ) {v : ℝ} (hv : 0 < v) :
    Complex.exp (z * ((-v : ℝ) : ℂ)) * (HurwitzZeta.hurwitzEvenFEPair 0).f_modif (Real.exp (-v))
      = Complex.exp ((1 / 2 - z) * v) * (wallObject v : ℂ) := by
  rw [level_below hv, ← mul_assoc, Complex.ofReal_exp, ← Complex.exp_add]
  congr 2
  push_cast; ring

/-- (W1) the two parts on the walled levels are integrable -/
theorem parts_integrable (z : ℂ) :
    IntegrableOn (fun v : ℝ => Complex.exp (z * v) * (wallObject v : ℂ)) (Ioi 0) ∧
      IntegrableOn (fun v : ℝ => Complex.exp ((1 / 2 - z) * v) * (wallObject v : ℂ)) (Ioi 0) := by
  have hint := line_integrable z
  refine ⟨hint.integrableOn.congr_fun (fun v hv => ?_) measurableSet_Ioi,
    (hint.comp_neg).integrableOn.congr_fun (fun v hv => ?_) measurableSet_Ioi⟩
  · simp only [level_above (mem_Ioi.mp hv)]
  · exact level_minus z (mem_Ioi.mp hv)

/-- (W1) Mathlib's Mellin object folded at the wall: one integral over the walled levels -/
theorem lambda0_fold (z : ℂ) :
    (HurwitzZeta.hurwitzEvenFEPair 0).Λ₀ z
      = ∫ v in Ioi (0 : ℝ), (Complex.exp (z * v) + Complex.exp ((1 / 2 - z) * v)) * (wallObject v : ℂ) := by
  have hint := line_integrable z
  obtain ⟨iA, iB⟩ := parts_integrable z
  have hA : EqOn (fun u : ℝ => Complex.exp (z * u) * (HurwitzZeta.hurwitzEvenFEPair 0).f_modif (Real.exp u))
      (fun v : ℝ => Complex.exp (z * v) * (wallObject v : ℂ)) (Ioi 0) := fun v hv => by
    simp only [level_above (mem_Ioi.mp hv)]
  have hB : EqOn (fun u : ℝ => Complex.exp (z * ((-u : ℝ) : ℂ)) * (HurwitzZeta.hurwitzEvenFEPair 0).f_modif (Real.exp (-u)))
      (fun v : ℝ => Complex.exp ((1 / 2 - z) * v) * (wallObject v : ℂ)) (Ioi 0) := fun v hv =>
    level_minus z (mem_Ioi.mp hv)
  have hneg := integral_comp_neg_Ioi (0 : ℝ)
    (fun u : ℝ => Complex.exp (z * u) * (HurwitzZeta.hurwitzEvenFEPair 0).f_modif (Real.exp u))
  rw [neg_zero] at hneg
  rw [lambda0_line, ← integral_add_compl measurableSet_Ioi hint, compl_Ioi, ← hneg,
    setIntegral_congr_fun measurableSet_Ioi hA,
    setIntegral_congr_fun measurableSet_Ioi hB, ← integral_add iA iB]
  refine setIntegral_congr_fun measurableSet_Ioi fun v _ => ?_
  ring

/-- (W1) the fold's two weights at `z = s/2` are the station and the shadow -/
theorem fold_exponents (s : ℂ) (v : ℝ) :
    (Complex.exp (s / 2 * v) + Complex.exp ((1 / 2 - s / 2) * v)) * (wallObject v : ℂ)
      = (station s v + shadow s v) * (wallObject v : ℂ) := by
  unfold station shadow; congr 3; ring

/-- (W1) THE FOLD: the completed generator is half the walled levels' sum of (station + shadow) ×
object, less Mathlib's two boundary terms, for every `s` -/
theorem fold (s : ℂ) :
    completedRiemannZeta s
      = (∫ v in Ioi (0 : ℝ), (station s v + shadow s v) * (wallObject v : ℂ)) / 2 - wallTerms s := by
  rw [completedRiemannZeta_eq]
  have e : completedRiemannZeta₀ s = (HurwitzZeta.hurwitzEvenFEPair 0).Λ₀ (s / 2) / 2 := rfl
  rw [e, lambda0_fold, wallTerms]
  simp_rw [fold_exponents]
  ring

/-- (W1) the fold's integrand is integrable over the walled levels -/
theorem fold_integrableOn (s : ℂ) :
    IntegrableOn (fun v : ℝ => (station s v + shadow s v) * (wallObject v : ℂ)) (Ioi 0) := by
  obtain ⟨iA, iB⟩ := parts_integrable (s / 2)
  refine (iA.add iB).congr_fun (fun v _ => ?_) measurableSet_Ioi
  rw [← fold_exponents]
  simp only [Pi.add_apply]
  ring

/-- (W1) the boundary terms, Mathlib's two poles, as one fraction away from the poles -/
theorem wallTerms_eq {s : ℂ} (h0 : s ≠ 0) (h1 : s ≠ 1) : wallTerms s = 1 / (s * (1 - s)) := by
  have h1' : 1 - s ≠ 0 := sub_ne_zero.mpr (Ne.symm h1)
  unfold wallTerms
  field_simp
  ring

/-! ## (W2) Station plus shadow on one level -/

/-- (W2) STATION PLUS SHADOW: twice the fourth root of the level's count times the cosh of the
point's distance from the centre, at the half level -/
theorem standing_cosh (s : ℂ) (v : ℝ) :
    station s v + shadow s v
      = 2 * ((Real.exp (v / 4) : ℝ) : ℂ) * Complex.cosh ((s - 1 / 2) * ((v / 2 : ℝ) : ℂ)) := by
  rw [mul_comm 2, mul_assoc, Complex.two_cosh, Complex.ofReal_exp, mul_add, ← Complex.exp_add,
    ← Complex.exp_add]
  unfold station shadow
  congr 2 <;> push_cast <;> ring

/-- (W2) the cosh of a complex level, in real and imaginary parts -/
theorem cosh_parts (a τ w : ℝ) :
    Complex.cosh (((a : ℂ) + (τ : ℂ) * Complex.I) * (w : ℂ))
      = ((Real.cosh (a * w) * Real.cos (τ * w) : ℝ) : ℂ)
        + ((Real.sinh (a * w) * Real.sin (τ * w) : ℝ) : ℂ) * Complex.I := by
  have e : ((a : ℂ) + (τ : ℂ) * Complex.I) * (w : ℂ) = ((a * w : ℝ) : ℂ) + ((τ * w : ℝ) : ℂ) * Complex.I := by
    push_cast; ring
  rw [e, Complex.cosh_add, Complex.cosh_mul_I, Complex.sinh_mul_I, ← Complex.ofReal_cosh,
    ← Complex.ofReal_sinh, ← Complex.ofReal_cos, ← Complex.ofReal_sin]
  push_cast; ring

/-- (W2) the point less the centre -/
theorem point_centred (σ τ : ℝ) :
    ((σ : ℂ) + (τ : ℂ) * Complex.I) - 1 / 2 = ((σ - 1 / 2 : ℝ) : ℂ) + (τ : ℂ) * Complex.I := by
  push_cast; ring

/-- (W2) station plus shadow at `σ + iτ`, in real and imaginary parts -/
theorem standing_parts (σ τ v : ℝ) :
    station ((σ : ℂ) + (τ : ℂ) * Complex.I) v + shadow ((σ : ℂ) + (τ : ℂ) * Complex.I) v
      = ((2 * Real.exp (v / 4) * (Real.cosh ((σ - 1 / 2) * (v / 2)) * Real.cos (τ * (v / 2))) : ℝ) : ℂ)
        + ((2 * Real.exp (v / 4) * (Real.sinh ((σ - 1 / 2) * (v / 2)) * Real.sin (τ * (v / 2))) : ℝ) : ℂ)
          * Complex.I := by
  rw [standing_cosh, point_centred, cosh_parts]
  push_cast; ring

/-- (W2) the real part: `2 e^(v/4) cosh(a v/2) cos(τ v/2)`, `a = σ − 1/2` -/
theorem standing_re (σ τ v : ℝ) :
    (station ((σ : ℂ) + (τ : ℂ) * Complex.I) v + shadow ((σ : ℂ) + (τ : ℂ) * Complex.I) v).re
      = 2 * Real.exp (v / 4) * (Real.cosh ((σ - 1 / 2) * (v / 2)) * Real.cos (τ * (v / 2))) := by
  rw [standing_parts]
  simp only [Complex.add_re, Complex.ofReal_re, Complex.ofReal_im, Complex.mul_re, Complex.I_re,
    Complex.I_im]
  ring

/-- (W2) the imaginary part: `2 e^(v/4) sinh(a v/2) sin(τ v/2)`, `a = σ − 1/2` -/
theorem standing_im (σ τ v : ℝ) :
    (station ((σ : ℂ) + (τ : ℂ) * Complex.I) v + shadow ((σ : ℂ) + (τ : ℂ) * Complex.I) v).im
      = 2 * Real.exp (v / 4) * (Real.sinh ((σ - 1 / 2) * (v / 2)) * Real.sin (τ * (v / 2))) := by
  rw [standing_parts]
  simp only [Complex.add_im, Complex.ofReal_re, Complex.ofReal_im, Complex.mul_im, Complex.I_re,
    Complex.I_im]
  ring

/-! ## (W3) At the centre -/

/-- (W3) at the centre the imaginary part of station plus shadow is zero on every level -/
theorem standing_im_centre (τ v : ℝ) :
    (station (((1 / 2 : ℝ) : ℂ) + (τ : ℂ) * Complex.I) v
      + shadow (((1 / 2 : ℝ) : ℂ) + (τ : ℂ) * Complex.I) v).im = 0 := by
  rw [standing_im]; simp

/-- (W3) at the centre the boundary terms are real -/
theorem wallTerms_centre_im (τ : ℝ) : (wallTerms (((1 / 2 : ℝ) : ℂ) + (τ : ℂ) * Complex.I)).im = 0 := by
  have e : 1 - (((1 / 2 : ℝ) : ℂ) + (τ : ℂ) * Complex.I) = conj (((1 / 2 : ℝ) : ℂ) + (τ : ℂ) * Complex.I) := by
    apply Complex.ext <;> simp
    norm_num
  unfold wallTerms
  have e2 : 1 / conj (((1 / 2 : ℝ) : ℂ) + (τ : ℂ) * Complex.I)
      = conj (1 / (((1 / 2 : ℝ) : ℂ) + (τ : ℂ) * Complex.I)) := by rw [map_div₀, map_one]
  rw [e, Complex.add_im, e2, Complex.conj_im]
  ring

/-- (W3) at the centre the second sum is zero identically -/
theorem centre_sinh_sum (τ : ℝ) :
    (∫ v in Ioi (0 : ℝ), Real.exp (v / 4) * (Real.sinh ((1 / 2 - 1 / 2) * (v / 2)) * Real.sin (τ * (v / 2)))
          * wallObject v)
      - (wallTerms (((1 / 2 : ℝ) : ℂ) + (τ : ℂ) * Complex.I)).im = 0 := by
  rw [wallTerms_centre_im]; simp

/-! ## (W4) Equal strength and the budget -/

/-- (W4) the station weight at the half level `v/2` -/
theorem station_half (s : ℂ) (v : ℝ) : station s v = Complex.exp (s * ((v / 2 : ℝ) : ℂ)) := by
  unfold station; congr 1; push_cast; ring

/-- (W4) the shadow weight at the half level `v/2` -/
theorem shadow_half (s : ℂ) (v : ℝ) : shadow s v = Complex.exp ((1 - s) * ((v / 2 : ℝ) : ℂ)) := by
  unfold shadow; congr 1; push_cast; ring

/-- (W4) EQUAL STRENGTH: on every level `v ≠ 0`, station and shadow have equal size exactly at
`re s = 1/2` (`EqualParts.equal_parts_iff`) -/
theorem equal_strength (s : ℂ) {v : ℝ} (hv : v ≠ 0) :
    ‖station s v‖ = ‖shadow s v‖ ↔ s.re = 1 / 2 := by
  rw [station_half, shadow_half]
  exact EqualParts.equal_parts_iff s (by intro h; apply hv; linarith)

/-- (W4) station times shadow is the level's budget in the fold's units, `e^(v/2)` -/
theorem fold_budget (s : ℂ) (v : ℝ) : station s v * shadow s v = Complex.exp (((v / 2 : ℝ) : ℂ)) := by
  rw [station_half, shadow_half]
  exact EqualParts.weights_add_up s (v / 2)

/-- (W4) the sizes multiply to the level's budget -/
theorem fold_budget_norm (s : ℂ) (v : ℝ) : ‖station s v‖ * ‖shadow s v‖ = Real.exp (v / 2) := by
  rw [← norm_mul, fold_budget, ← Complex.ofReal_exp, Complex.norm_real, Real.norm_of_nonneg (Real.exp_pos _).le]

end StandingWave
end Traditional
end InformationTheory
