-- EGPT — Electronic Graph Paper Theory
-- Copyright (C) 2026 Essam Abadir
-- Licensed under the DeSciX Community Source Code License (DCSL) v1.0.
-- See LICENSE and DeSciX_Community_License_v1.pdf in the repository root.
-- Provided WITHOUT ANY WARRANTY. See the DCSL for details.

module

public import LongWay.Fluid.LatticeEquation
public import LongWay.Fluid.Channels
public import Mathlib.Analysis.Calculus.LHopital
public import Mathlib.Analysis.Calculus.Deriv.Shift
public import Mathlib.Analysis.Calculus.Deriv.Pow

/-!
# Traditional: the grid's momentum law in the dress of a differential equation

This file is the classical dress, for a reader who wants the grid's law with Mathlib's derivative.
It is outside the core (`Traditional/`); it uses Mathlib's reals, `HasDerivAt`, `deriv`, filters
and limits, and its statements print `Classical.choice`.

The compiled law, per axis, in grid units (`LatticeEquation.momentum_equation`):
`2·(g′ − g) = [Π(below) − Π(above)] + [g(below) − 2·g + g(above)]`, exact for every population of
placed units. The scale of the station (`StationScale`): a length `1/L` goes with a tick `1/L²`;
here the cell length is `h` and the tick `h²`.

What is ASSUMED: that there are real fields `G` (drift) and `Q` (flux), of position along the axis
and time, whose samples at a scale `h` are the grid's readings under the scaling
`drift = h·G`, `flux = P₀ + h²·Q`; that the sampled law holds for every scale `0 < h < ε`
(`differential_form`'s hypothesis `hlaw`, which is what (D1) gives from the grid's law at that
scale); and the regularity stated inline: `G x ·` differentiable at `t`, `Q · t` differentiable at
`x`, `G · t` differentiable near `x` and its derivative differentiable at `x`.

What is PROVED: (D1) `bridge`, `bridge_div`, `bridge_momentum`: the grid's exact law, read through
the scaling, is the sampled law, by algebra. (D2) `differential_form`: under the assumptions, the
fields satisfy `2·∂ₜG = −2·∂ₓQ + ∂ₓ²G` at `(x, t)`, because the grid's law is exact at every
scale: the three difference quotients of the sampled law tend to the three derivatives
(`time_quotient`, `centred_first`, `second_difference`) and a limit is unique.

NOT claimed: that such fields exist or are smooth; anything about solutions for all time; that this
per-axis equation is the textbook Navier–Stokes equation in every term. (D3): the flux's own law
(`Channels.flux_equation`) under the same scaling is given as a bridge only (`flux_bridge`): it puts
`h²` on the time side and `h` on the drift side, so it is not the momentum proof with the roles
exchanged, and no differential form is stated for it.
-/

@[expose] public section

set_option linter.style.longLine false
set_option linter.style.header false
set_option linter.style.emptyLine false
set_option linter.unusedVariables false

namespace InformationTheory
namespace Physics
namespace DifferentialForm

open Filter Topology Set Stress LocalBalance LatticeEquation

/-! ## (D1) The bridge -/

/-- (D1) the grid's exact law, read through the scaling `g = h·G`, `Π = P₀ + h²·Q` -/
theorem bridge {g' g gB gA PB PA : ℤ}
    (hlaw : 2 * (g' - g) = (PB - PA) + (gB - 2 * g + gA))
    {h G' G GB GA QB QA P₀ : ℝ}
    (s' : (g' : ℝ) = h * G') (s0 : (g : ℝ) = h * G)
    (sB : (gB : ℝ) = h * GB) (sA : (gA : ℝ) = h * GA)
    (pB : (PB : ℝ) = P₀ + h ^ 2 * QB) (pA : (PA : ℝ) = P₀ + h ^ 2 * QA) :
    h * (2 * (G' - G)) = h ^ 2 * (QB - QA) + h * (GB - 2 * G + GA) := by
  have e : ((2 * (g' - g) : ℤ) : ℝ) = (((PB - PA) + (gB - 2 * g + gA) : ℤ) : ℝ) := by rw [hlaw]
  push_cast at e
  rw [s', s0, sB, sA, pB, pA] at e
  linear_combination e

/-- (D1) at a scale `h ≠ 0` -/
theorem bridge_div {g' g gB gA PB PA : ℤ}
    (hlaw : 2 * (g' - g) = (PB - PA) + (gB - 2 * g + gA))
    {h G' G GB GA QB QA P₀ : ℝ} (hh : h ≠ 0)
    (s' : (g' : ℝ) = h * G') (s0 : (g : ℝ) = h * G)
    (sB : (gB : ℝ) = h * GB) (sA : (gA : ℝ) = h * GA)
    (pB : (PB : ℝ) = P₀ + h ^ 2 * QB) (pA : (PA : ℝ) = P₀ + h ^ 2 * QA) :
    2 * (G' - G) = h * (QB - QA) + (GB - 2 * G + GA) := by
  have e := bridge hlaw s' s0 sB sA pB pA
  apply mul_left_cancel₀ hh
  linear_combination e

/-- (D1) with the hypothesis discharged by the compiled law for a population `s` -/
theorem bridge_momentum (b : Fin 3) (x : Fin 3 → ℤ) (s : List Placed)
    {h G' G GB GA QB QA P₀ : ℝ}
    (s' : (momentumDensity b x (advance s) : ℝ) = h * G')
    (s0 : (momentumDensity b x s : ℝ) = h * G)
    (sB : (momentumDensity b (below b x) s : ℝ) = h * GB)
    (sA : (momentumDensity b (above b x) s : ℝ) = h * GA)
    (pB : (fluxDensity b b (below b x) s : ℝ) = P₀ + h ^ 2 * QB)
    (pA : (fluxDensity b b (above b x) s : ℝ) = P₀ + h ^ 2 * QA) :
    h * (2 * (G' - G)) = h ^ 2 * (QB - QA) + h * (GB - 2 * G + GA) :=
  bridge (momentum_equation b x s) s' s0 sB sA pB pA

/-- (D3) the flux's own law under the same scaling: `h²` on the time side, `h` on the drift side -/
theorem flux_bridge {P' P PB PA gB gA : ℤ}
    (hlaw : 2 * (P' - P) = (gB - gA) + (PB - 2 * P + PA))
    {h Q' Q QB QA GB GA P₀ : ℝ}
    (p' : (P' : ℝ) = P₀ + h ^ 2 * Q') (p0 : (P : ℝ) = P₀ + h ^ 2 * Q)
    (pB : (PB : ℝ) = P₀ + h ^ 2 * QB) (pA : (PA : ℝ) = P₀ + h ^ 2 * QA)
    (sB : (gB : ℝ) = h * GB) (sA : (gA : ℝ) = h * GA) :
    h ^ 2 * (2 * (Q' - Q)) = h * (GB - GA) + h ^ 2 * (QB - 2 * Q + QA) := by
  have e : ((2 * (P' - P) : ℤ) : ℝ) = (((gB - gA) + (PB - 2 * P + PA) : ℤ) : ℝ) := by rw [hlaw]
  push_cast at e
  rw [p', p0, pB, pA, sB, sA] at e
  linear_combination e

/-- (D3) with the hypothesis discharged by the compiled flux law for a population `s` -/
theorem flux_bridge_population (b : Fin 3) (x : Fin 3 → ℤ) (s : List Placed)
    {h Q' Q QB QA GB GA P₀ : ℝ}
    (p' : (fluxDensity b b x (advance s) : ℝ) = P₀ + h ^ 2 * Q')
    (p0 : (fluxDensity b b x s : ℝ) = P₀ + h ^ 2 * Q)
    (pB : (fluxDensity b b (below b x) s : ℝ) = P₀ + h ^ 2 * QB)
    (pA : (fluxDensity b b (above b x) s : ℝ) = P₀ + h ^ 2 * QA)
    (sB : (momentumDensity b (below b x) s : ℝ) = h * GB)
    (sA : (momentumDensity b (above b x) s : ℝ) = h * GA) :
    h ^ 2 * (2 * (Q' - Q)) = h * (GB - GA) + h ^ 2 * (QB - 2 * Q + QA) :=
  flux_bridge (Channels.flux_equation b x s) p' p0 pB pA sB sA

/-! ## (D2) The three limits -/

theorem tendsto_sq_punctured : Tendsto (fun h : ℝ => h ^ 2) (𝓝[>] 0) (𝓝[≠] 0) := by
  apply tendsto_nhdsWithin_iff.2
  refine ⟨?_, ?_⟩
  · have c : Tendsto (fun h : ℝ => h ^ 2) (𝓝 0) (𝓝 (0 ^ 2)) := (continuous_pow 2).tendsto 0
    rw [zero_pow two_ne_zero] at c
    exact c.mono_left nhdsWithin_le_nhds
  · filter_upwards [self_mem_nhdsWithin] with h (hh : 0 < h)
    exact pow_ne_zero 2 hh.ne'

theorem tendsto_neg_punctured : Tendsto (fun h : ℝ => -h) (𝓝[>] 0) (𝓝[≠] 0) := by
  apply tendsto_nhdsWithin_iff.2
  refine ⟨?_, ?_⟩
  · have c : Tendsto (fun h : ℝ => -h) (𝓝 0) (𝓝 (-0)) := continuous_neg.tendsto 0
    rw [neg_zero] at c
    exact c.mono_left nhdsWithin_le_nhds
  · filter_upwards [self_mem_nhdsWithin] with h (hh : 0 < h)
    exact neg_ne_zero.2 hh.ne'

theorem pos_le_punctured : 𝓝[>] (0 : ℝ) ≤ 𝓝[≠] 0 :=
  nhdsWithin_mono _ (fun h (hh : (0 : ℝ) < h) => hh.ne')

/-- the time quotient at step `h²` tends to the time derivative -/
theorem time_quotient {f : ℝ → ℝ} {f' t : ℝ} (hf : HasDerivAt f f' t) :
    Tendsto (fun h : ℝ => (f (t + h ^ 2) - f t) / h ^ 2) (𝓝[>] 0) (𝓝 f') := by
  have c := (hasDerivAt_iff_tendsto_slope_zero.1 hf).comp tendsto_sq_punctured
  refine c.congr (fun h => ?_)
  simp only [Function.comp_apply, smul_eq_mul]
  rw [div_eq_inv_mul]

/-- the centred first difference over `h` tends to `−2 ×` the derivative -/
theorem centred_first {f : ℝ → ℝ} {f' x : ℝ} (hf : HasDerivAt f f' x) :
    Tendsto (fun h : ℝ => (f (x - h) - f (x + h)) / h) (𝓝[>] 0) (𝓝 (-2 * f')) := by
  have hs := hasDerivAt_iff_tendsto_slope_zero.1 hf
  have h1 := hs.mono_left pos_le_punctured
  have h2 := hs.comp tendsto_neg_punctured
  rw [show -2 * f' = -f' - f' by ring]
  refine (h2.neg.sub h1).congr (fun h => ?_)
  simp only [Function.comp_apply, smul_eq_mul, inv_neg, ← sub_eq_add_neg]
  ring

/-- the second difference over `h²` tends to the second derivative -/
theorem second_difference {f f1 : ℝ → ℝ} {f2 x : ℝ}
    (hf : ∀ᶠ y in 𝓝 x, HasDerivAt f (f1 y) y) (hf1 : HasDerivAt f1 f2 x) :
    Tendsto (fun h : ℝ => (f (x - h) - 2 * f x + f (x + h)) / h ^ 2) (𝓝[>] 0) (𝓝 f2) := by
  obtain ⟨δ, hδ, hball⟩ := Metric.eventually_nhds_iff.1 hf
  have hφ' : ∀ h : ℝ, |h| < δ → HasDerivAt (fun h => f (x + h) + f (x - h) - 2 * f x)
      (f1 (x + h) + -f1 (x - h)) h := by
    intro h hh
    have a : HasDerivAt f (f1 (x + h)) (x + h) :=
      hball (by rw [Real.dist_eq, add_sub_cancel_left]; exact hh)
    have b : HasDerivAt f (f1 (x - h)) (x - h) :=
      hball (by rw [Real.dist_eq, sub_sub_cancel_left, abs_neg]; exact hh)
    exact ((a.comp_const_add x h).add (b.comp_const_sub x h)).sub_const (2 * f x)
  have hφ : ∀ h ∈ Ioo (0 : ℝ) δ, HasDerivAt (fun h => f (x + h) + f (x - h) - 2 * f x)
      (f1 (x + h) + -f1 (x - h)) h :=
    fun h hh => hφ' h (by rw [abs_of_pos hh.1]; exact hh.2)
  have hg : ∀ h ∈ Ioo (0 : ℝ) δ, HasDerivAt (fun h : ℝ => h ^ 2) (2 * h) h := by
    intro h _
    simpa using hasDerivAt_pow 2 h
  have hg' : ∀ h ∈ Ioo (0 : ℝ) δ, 2 * h ≠ 0 :=
    fun h hh => mul_ne_zero two_ne_zero hh.1.ne'
  have hfa : Tendsto (fun h => f (x + h) + f (x - h) - 2 * f x) (𝓝[>] 0) (𝓝 0) := by
    have c := ((hφ' 0 (by simpa using hδ)).continuousAt.tendsto).mono_left
      (nhdsWithin_le_nhds (s := Ioi (0 : ℝ)))
    convert c using 2
    simp only [add_zero, sub_zero]
    ring
  have hga : Tendsto (fun h : ℝ => h ^ 2) (𝓝[>] 0) (𝓝 0) := by
    have c : Tendsto (fun h : ℝ => h ^ 2) (𝓝 0) (𝓝 (0 ^ 2)) := (continuous_pow 2).tendsto 0
    rw [zero_pow two_ne_zero] at c
    exact c.mono_left nhdsWithin_le_nhds
  have hdiv : Tendsto (fun h => (f1 (x + h) + -f1 (x - h)) / (2 * h)) (𝓝[>] 0) (𝓝 f2) := by
    have hs := hasDerivAt_iff_tendsto_slope_zero.1 hf1
    have c := ((hs.mono_left pos_le_punctured).add (hs.comp tendsto_neg_punctured)).div_const 2
    rw [show f2 = (f2 + f2) / 2 by ring]
    refine c.congr (fun h => ?_)
    simp only [Function.comp_apply, smul_eq_mul, inv_neg, ← sub_eq_add_neg]
    ring
  have L := HasDerivAt.lhopital_zero_right_on_Ioo hδ hφ hg hg' hfa hga hdiv
  refine L.congr (fun h => ?_)
  ring

/-! ## (D2) The differential form -/

/-- (D2) with the derivatives named -/
theorem differential_form_hasDeriv {G Q : ℝ → ℝ → ℝ} {G1 : ℝ → ℝ} {x t ε Gt Qx Gxx : ℝ}
    (hε : 0 < ε)
    (hlaw : ∀ h : ℝ, 0 < h → h < ε →
      2 * (G x (t + h ^ 2) - G x t)
        = h * (Q (x - h) t - Q (x + h) t) + (G (x - h) t - 2 * G x t + G (x + h) t))
    (hGt : HasDerivAt (fun τ => G x τ) Gt t)
    (hQ : HasDerivAt (fun y => Q y t) Qx x)
    (hG1 : ∀ᶠ y in 𝓝 x, HasDerivAt (fun y => G y t) (G1 y) y)
    (hG2 : HasDerivAt G1 Gxx x) :
    2 * Gt = -2 * Qx + Gxx := by
  have T := (time_quotient hGt).const_mul 2
  have R := (centred_first hQ).add (second_difference hG1 hG2)
  refine tendsto_nhds_unique (T.congr' ?_) R
  filter_upwards [Ioo_mem_nhdsGT hε] with h hh
  have hne : h ≠ 0 := hh.1.ne'
  have e := hlaw h hh.1 hh.2
  show 2 * ((G x (t + h ^ 2) - G x t) / h ^ 2)
      = (Q (x - h) t - Q (x + h) t) / h + (G (x - h) t - 2 * G x t + G (x + h) t) / h ^ 2
  calc 2 * ((G x (t + h ^ 2) - G x t) / h ^ 2)
        = (2 * (G x (t + h ^ 2) - G x t)) / h ^ 2 := by ring
    _ = (h * (Q (x - h) t - Q (x + h) t) + (G (x - h) t - 2 * G x t + G (x + h) t)) / h ^ 2 := by
        rw [e]
    _ = (Q (x - h) t - Q (x + h) t) / h + (G (x - h) t - 2 * G x t + G (x + h) t) / h ^ 2 := by
        rw [add_div, pow_two, mul_div_mul_left _ _ hne]

/-- (D2) THE DIFFERENTIAL FORM: if the sampled law holds at every scale `0 < h < ε`, then
`2·∂ₜG = −2·∂ₓQ + ∂ₓ²G` at `(x, t)` -/
theorem differential_form {G Q : ℝ → ℝ → ℝ} {x t ε : ℝ} (hε : 0 < ε)
    (hlaw : ∀ h : ℝ, 0 < h → h < ε →
      2 * (G x (t + h ^ 2) - G x t)
        = h * (Q (x - h) t - Q (x + h) t) + (G (x - h) t - 2 * G x t + G (x + h) t))
    (hGt : DifferentiableAt ℝ (fun τ => G x τ) t)
    (hQ : DifferentiableAt ℝ (fun y => Q y t) x)
    (hG1 : ∀ᶠ y in 𝓝 x, DifferentiableAt ℝ (fun y => G y t) y)
    (hG2 : DifferentiableAt ℝ (deriv (fun y => G y t)) x) :
    2 * deriv (fun τ => G x τ) t
      = -2 * deriv (fun y => Q y t) x + deriv (deriv (fun y => G y t)) x :=
  differential_form_hasDeriv hε hlaw hGt.hasDerivAt hQ.hasDerivAt
    (hG1.mono fun y hy => hy.hasDerivAt) hG2.hasDerivAt

end DifferentialForm
end Physics
end InformationTheory
