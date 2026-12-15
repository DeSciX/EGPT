-- EGPT — Electronic Graph Paper Theory
-- Copyright (C) 2026 Essam Abadir
-- Licensed under the DeSciX Community Source Code License (DCSL) v1.0.
-- See LICENSE and DeSciX_Community_License_v1.pdf in the repository root.
-- Provided WITHOUT ANY WARRANTY. See the DCSL for details.

module

public import LongWay.Traditional.Leftover
public import Mathlib.NumberTheory.Harmonic.ZetaAsymp
public import Mathlib.Analysis.MellinTransform
public import Mathlib.MeasureTheory.Function.Floor
public import Mathlib.Analysis.SpecialFunctions.ImproperIntegrals
public import Mathlib.Analysis.Complex.CauchyIntegral
public import Mathlib.Analysis.Complex.Convex
public import Mathlib.Analysis.PSeriesComplex

/-!
# Traditional: LeftoverStrip: the window's law carried to the strip

`Leftover.window_leftover` is the window's law, exact on every finite window `[1, N]` and at every
complex `s`: `(1 − s) · Σ_{k=1..N} k^(−s) = N^(1−s) − s − (1 − s) · s · ∫_1^N fract x · x^(−s−1)`.
The wall term `N^(1−s)` is the classical share's flow through the far wall; `−s` is its flow
through the near wall at 1; the rest is the leftover `fract x` at every level. Here the law is
carried to all levels `x ≥ 1` in the standard dress. The only data are the point `s` and the
compiled finite-window law; Mathlib's limits, integrals and analytic continuation are the dress and
the transports, named as such below. The core keeps only the exact finite-window law.

(S1) THE LEFTOVER'S TRANSFORM EXISTS on `0 < re s` (`leftover_integrable`).

(S2) RIGHT OF THE LINE AT 1. For `1 < re s`:
`(1 − s) · riemannZeta s = −s − (1 − s) · s · ∫_{x>1} fract x · x^(−s−1)` (`zeta_right`), and
divided, `riemannZeta s = s/(s − 1) − s · ∫_{x>1} fract x · x^(−s−1)` (`zeta_right_div`).
Transport: the window let grow in `window_leftover` (`partial_sums`, `wall_vanishes`,
`intervalIntegral_tendsto_integral_Ioi`, `tendsto_nhds_unique`).

(S3) THE STRIP. For `0 < re s`, `s ≠ 1`: the same identity (`zeta_strip`). Transport: analytic
continuation (`transform_differentiableAt` by `mellin_differentiableAt_of_isBigO_rpow`;
`riemannZeta_eq_inv_sub_add`, `differentiable_riemannZeta₀`; the identity theorem
`AnalyticOnNhd.eqOn_of_preconnected_of_eventuallyEq` on the convex half-plane `0 < re s`).

(S4) THE READING, a RESTATEMENT of the zero condition in the leftover's terms (`zero_reading`):
for `0 < re s`, `s ≠ 1`, `riemannZeta s = 0 ↔ (s − 1) · ∫_{x>1} fract x · x^(−s−1) = 1`. It
closes nothing.

Statements print `Classical.choice` (Mathlib's reals, floors, integrals and analysis). Nothing here
states where any zero lies, and nothing states or proves `RiemannHypothesisWN → RiemannHypothesis`.

## Main statements
* `LeftoverStrip.leftover_integrable` — (S1).
* `LeftoverStrip.partial_sums`, `wall_vanishes` — the transports of (S2).
* `LeftoverStrip.zeta_right`, `zeta_right_div` — (S2).
* `LeftoverStrip.transform_differentiableAt` — the transport of (S3).
* `LeftoverStrip.zeta_strip` — (S3).
* `LeftoverStrip.zero_reading` — (S4), RESTATEMENT.
-/

@[expose] public section

namespace InformationTheory
namespace Traditional
namespace LeftoverStrip

open Set MeasureTheory Filter Topology Complex Asymptotics

/-- (S1) THE LEFTOVER'S TRANSFORM EXISTS right of 0: `fract x · x^(−s−1)` is integrable on
`Ioi 1`. The dress: domination by `x^(−re s − 1)` (`Integrable.mono'`,
`integrableOn_Ioi_rpow_of_lt`), the leftover lying in `[0, 1)`; the inequality is inside this
proof of integrability, not a result. -/
theorem leftover_integrable (s : ℂ) (hs : 0 < s.re) :
    IntegrableOn (fun x : ℝ => ((Int.fract x : ℝ) : ℂ) * (x : ℂ) ^ (-s - 1)) (Ioi 1) := by
  have hg : IntegrableOn (fun x : ℝ => x ^ (-s.re - 1)) (Ioi 1) :=
    integrableOn_Ioi_rpow_of_lt (by linarith) one_pos
  refine Integrable.mono' hg ?_ ?_
  · refine Measurable.aestronglyMeasurable ?_
    have h1 : Measurable fun x : ℝ => ((Int.fract x : ℝ) : ℂ) :=
      Complex.measurable_ofReal.comp measurable_fract
    have h2 : Measurable fun x : ℝ => (x : ℂ) ^ (-s - 1) :=
      Complex.measurable_ofReal.pow_const _
    exact h1.mul h2
  · filter_upwards [ae_restrict_mem measurableSet_Ioi] with x hx
    have hx0 : (0 : ℝ) < x := by linarith [hx.out]
    rw [norm_mul, norm_cpow_eq_rpow_re_of_pos hx0, Complex.norm_real,
      Real.norm_of_nonneg (Int.fract_nonneg x)]
    have hre : (-s - 1).re = -s.re - 1 := by simp
    rw [hre]
    have hp : 0 ≤ x ^ (-s.re - 1) := Real.rpow_nonneg hx0.le _
    calc Int.fract x * x ^ (-s.re - 1) ≤ 1 * x ^ (-s.re - 1) :=
          mul_le_mul_of_nonneg_right (Int.fract_lt_one x).le hp
      _ = x ^ (-s.re - 1) := one_mul _

/-- transport (right of 1): the ride-number series over the window `[1, N]` tends to
`riemannZeta s` as the window grows (Mathlib's `zeta_eq_tsum_one_div_nat_add_one_cpow`,
`Complex.summable_one_div_nat_cpow`, `HasSum.tendsto_sum_nat`) -/
theorem partial_sums (s : ℂ) (hs : 1 < s.re) :
    Tendsto (fun N : ℕ => ∑ k ∈ Finset.Icc 1 N, (k : ℂ) ^ (-s)) atTop (𝓝 (riemannZeta s)) := by
  have hsum : Summable (fun n : ℕ => 1 / ((n : ℂ) + 1) ^ s) := by
    have := (Complex.summable_one_div_nat_cpow (p := s)).2 hs
    have h2 := (summable_nat_add_iff 1).2 this
    simpa using h2
  have hT := hsum.hasSum.tendsto_sum_nat
  rw [← zeta_eq_tsum_one_div_nat_add_one_cpow hs] at hT
  refine hT.congr fun N => ?_
  induction N with
  | zero => simp
  | succ n ih =>
      rw [Finset.sum_range_succ, ih, Finset.sum_Icc_succ_top (by omega)]
      push_cast
      rw [cpow_neg, one_div]

/-- transport (right of 1): the far wall's term `N^(1−s)` tends to `0` as the window grows
(`norm_natCast_cpow_of_pos`, `tendsto_rpow_neg_atTop`) -/
theorem wall_vanishes (s : ℂ) (hs : 1 < s.re) :
    Tendsto (fun N : ℕ => (N : ℂ) ^ (1 - s)) atTop (𝓝 0) := by
  have hr : Tendsto (fun N : ℕ => (N : ℝ) ^ (-(s.re - 1))) atTop (𝓝 0) :=
    (tendsto_rpow_neg_atTop (by linarith)).comp tendsto_natCast_atTop_atTop
  rw [tendsto_zero_iff_norm_tendsto_zero]
  refine hr.congr' ?_
  filter_upwards [eventually_ge_atTop 1] with N hN
  rw [norm_natCast_cpow_of_pos (by omega)]
  congr 1
  simp

/-- (S2) RIGHT OF THE LINE AT 1, cross-multiplied: the window's law `Leftover.window_leftover`
with the window let grow. The series tends to `riemannZeta s` (`partial_sums`), the far wall's
term to `0` (`wall_vanishes`), the leftover's window integrals to its transform over `Ioi 1`
(`intervalIntegral_tendsto_integral_Ioi`); the limit is unique (`tendsto_nhds_unique`). -/
theorem zeta_right (s : ℂ) (hs : 1 < s.re) :
    (1 - s) * riemannZeta s
      = -s - (1 - s) * (s * ∫ x in Ioi (1 : ℝ), ((Int.fract x : ℝ) : ℂ) * (x : ℂ) ^ (-s - 1)) := by
  have hI := intervalIntegral_tendsto_integral_Ioi (1 : ℝ)
    (leftover_integrable s (by linarith)) tendsto_natCast_atTop_atTop
  have hL := (partial_sums s hs).const_mul (1 - s)
  have hR : Tendsto (fun N : ℕ => (N : ℂ) ^ (1 - s) - s
        - (1 - s) * (s * ∫ x in (1 : ℝ)..N, ((Int.fract x : ℝ) : ℂ) * (x : ℂ) ^ (-s - 1)))
      atTop (𝓝 (0 - s - (1 - s) * (s * ∫ x in Ioi (1 : ℝ),
        ((Int.fract x : ℝ) : ℂ) * (x : ℂ) ^ (-s - 1)))) :=
    ((wall_vanishes s hs).sub tendsto_const_nhds).sub ((hI.const_mul s).const_mul (1 - s))
  have hE : (fun N : ℕ => (1 - s) * ∑ k ∈ Finset.Icc 1 N, (k : ℂ) ^ (-s)) =ᶠ[atTop]
      fun N : ℕ => (N : ℂ) ^ (1 - s) - s
        - (1 - s) * (s * ∫ x in (1 : ℝ)..N, ((Int.fract x : ℝ) : ℂ) * (x : ℂ) ^ (-s - 1)) := by
    filter_upwards [eventually_ge_atTop 1] with N hN
    exact Leftover.window_leftover s N hN
  have := tendsto_nhds_unique (hL.congr' hE) hR
  rw [this]
  ring

/-- (S2) RIGHT OF THE LINE AT 1: `riemannZeta s = s/(s − 1) − s · ∫_{x>1} fract x · x^(−s−1)`
(`zeta_right` divided by `1 − s`, which is not `0` there) -/
theorem zeta_right_div (s : ℂ) (hs : 1 < s.re) :
    riemannZeta s
      = s / (s - 1) - s * ∫ x in Ioi (1 : ℝ), ((Int.fract x : ℝ) : ℂ) * (x : ℂ) ^ (-s - 1) := by
  have h := zeta_right s hs
  have hs1 : s - 1 ≠ 0 := by
    intro h0
    have : s = 1 := by linear_combination h0
    rw [this] at hs
    simp at hs
  field_simp
  linear_combination -h

/-- transport (right of 0): the leftover's transform is complex-differentiable in `s`. It is
Mathlib's Mellin transform of the leftover on `Ioi 1` (zero below 1) at `−s`
(`mellin`, `setIntegral_indicator`), differentiable by `mellin_differentiableAt_of_isBigO_rpow`
(growth `O(1)` at infinity, `0` near `0`). -/
theorem transform_differentiableAt (s : ℂ) (hs : 0 < s.re) :
    DifferentiableAt ℂ
      (fun z : ℂ => ∫ x in Ioi (1 : ℝ), ((Int.fract x : ℝ) : ℂ) * (x : ℂ) ^ (-z - 1)) s := by
  set g : ℝ → ℂ := indicator (Ioi 1) (fun x : ℝ => ((Int.fract x : ℝ) : ℂ)) with hgdef
  have hmel : (fun z : ℂ => ∫ x in Ioi (1 : ℝ), ((Int.fract x : ℝ) : ℂ) * (x : ℂ) ^ (-z - 1))
      = fun z => mellin g (-z) := by
    funext z
    rw [mellin]
    have : (fun t : ℝ => (t : ℂ) ^ (-z - 1) • g t)
        = indicator (Ioi 1) (fun x : ℝ => ((Int.fract x : ℝ) : ℂ) * (x : ℂ) ^ (-z - 1)) := by
      funext t
      by_cases ht : t ∈ Ioi (1 : ℝ) <;> simp [g, ht, mul_comm]
    rw [this, setIntegral_indicator measurableSet_Ioi, Ioi_inter_Ioi, max_eq_right zero_le_one]
  rw [hmel]
  have hgm : Measurable g :=
    (Complex.measurable_ofReal.comp measurable_fract).indicator measurableSet_Ioi
  have hgb : ∀ x, ‖g x‖ ≤ 1 := by
    intro x
    refine (norm_indicator_le_norm_self _ x).trans ?_
    rw [Complex.norm_real, Real.norm_of_nonneg (Int.fract_nonneg x)]
    exact (Int.fract_lt_one x).le
  have hloc : LocallyIntegrableOn g (Ioi 0) := by
    refine (locallyIntegrable_iff.2 fun k hk => ?_).locallyIntegrableOn _
    exact Measure.integrableOn_of_bounded hk.measure_lt_top.ne hgm.aestronglyMeasurable
      (Eventually.of_forall hgb)
  have htop : g =O[atTop] (· ^ (-(0 : ℝ))) := by
    refine IsBigO.of_bound 1 (Eventually.of_forall fun x => ?_)
    simp only [neg_zero, Real.rpow_zero, norm_one, mul_one]
    exact hgb x
  have hbot : g =O[𝓝[>] 0] (· ^ (-(-s.re - 1))) := by
    refine (isBigO_zero _ _).congr' ?_ EventuallyEq.rfl
    have : Iio (1 : ℝ) ∈ 𝓝[>] (0 : ℝ) := nhdsWithin_le_nhds (Iio_mem_nhds one_pos)
    filter_upwards [this] with x hx
    have hx' : x ∉ Ioi (1 : ℝ) := fun h => lt_asymm (mem_Iio.1 hx) (mem_Ioi.1 h)
    simp [g, hx']
  have hd : DifferentiableAt ℂ (mellin g) (-s) :=
    mellin_differentiableAt_of_isBigO_rpow hloc htop (by simp; linarith) hbot (by simp)
  exact hd.comp s differentiableAt_id.neg

/-- (S3) THE STRIP: for `0 < re s`, `s ≠ 1`,
`riemannZeta s = s/(s − 1) − s · ∫_{x>1} fract x · x^(−s−1)`. The dress: analytic continuation.
Mathlib's `riemannZeta₀` (`riemannZeta s = (s − 1)⁻¹ + riemannZeta₀ s` for `s ≠ 1`,
`riemannZeta_eq_inv_sub_add`) is differentiable everywhere (`differentiable_riemannZeta₀`), and
`1 − s · (the leftover's transform)` is differentiable right of 0 (`transform_differentiableAt`);
both are analytic on the half-plane (`DifferentiableOn.analyticOnNhd`), which is convex
(`convex_halfSpace_re_gt`, `Convex.isPreconnected`); they agree on `re s > 1` (`zeta_right_div`),
a neighbourhood of `2`; `AnalyticOnNhd.eqOn_of_preconnected_of_eventuallyEq` carries the
equality to the half-plane. -/
theorem zeta_strip (s : ℂ) (hs : 0 < s.re) (hs1 : s ≠ 1) :
    riemannZeta s
      = s / (s - 1) - s * ∫ x in Ioi (1 : ℝ), ((Int.fract x : ℝ) : ℂ) * (x : ℂ) ^ (-s - 1) := by
  set F : ℂ → ℂ := fun z => ∫ x in Ioi (1 : ℝ), ((Int.fract x : ℝ) : ℂ) * (x : ℂ) ^ (-z - 1)
    with hF
  set U : Set ℂ := {z : ℂ | 0 < z.re} with hU
  have hUo : IsOpen U := isOpen_lt continuous_const Complex.continuous_re
  have hA0 : AnalyticOnNhd ℂ riemannZeta₀ U :=
    differentiable_riemannZeta₀.differentiableOn.analyticOnNhd hUo
  have hA1 : AnalyticOnNhd ℂ (fun z => 1 - z * F z) U := by
    refine DifferentiableOn.analyticOnNhd (fun z hz => ?_) hUo
    exact (differentiableAt_const _ |>.sub
      (differentiableAt_id.mul (transform_differentiableAt z hz))).differentiableWithinAt
  have hV : {z : ℂ | 1 < z.re} ∈ 𝓝 (2 : ℂ) :=
    (isOpen_lt continuous_const Complex.continuous_re).mem_nhds (by norm_num)
  have hEq : riemannZeta₀ =ᶠ[𝓝 (2 : ℂ)] fun z => 1 - z * F z := by
    filter_upwards [hV] with z hz
    have hz1 : z ≠ 1 := by
      rintro rfl
      simp at hz
    have hz1' : z - 1 ≠ 0 := sub_ne_zero.2 hz1
    have h1 := riemannZeta_eq_inv_sub_add hz1
    have h2 := zeta_right_div z hz
    rw [h1] at h2
    have : riemannZeta₀ z = z / (z - 1) - z * F z - (z - 1)⁻¹ := by
      rw [hF]; linear_combination h2
    rw [this]
    field_simp
    ring
  have hall := hA0.eqOn_of_preconnected_of_eventuallyEq hA1
    (convex_halfSpace_re_gt 0).isPreconnected (by simp [hU] : (2 : ℂ) ∈ U) hEq
  have hs0 := hall (show s ∈ U from hs)
  rw [riemannZeta_eq_inv_sub_add hs1, hs0]
  have hs1' : s - 1 ≠ 0 := sub_ne_zero.2 hs1
  field_simp
  ring

/-- (S4) THE READING. RESTATEMENT of the zero condition in the leftover's terms; it closes
nothing. For `0 < re s`, `s ≠ 1` (the strip `0 < re s < 1` included): `riemannZeta s = 0` iff
`(s − 1)` times the leftover's transform is `1`, the classical unit's own term. From `zeta_strip`:
`riemannZeta s = s/(s − 1) · (1 − (s − 1) · ∫_{x>1} fract x · x^(−s−1))`, with `s ≠ 0`, `s ≠ 1`. -/
theorem zero_reading (s : ℂ) (hs : 0 < s.re) (hs1 : s ≠ 1) :
    riemannZeta s = 0
      ↔ (s - 1) * ∫ x in Ioi (1 : ℝ), ((Int.fract x : ℝ) : ℂ) * (x : ℂ) ^ (-s - 1) = 1 := by
  set I := ∫ x in Ioi (1 : ℝ), ((Int.fract x : ℝ) : ℂ) * (x : ℂ) ^ (-s - 1) with hI
  have hs0 : s ≠ 0 := by
    rintro rfl
    simp at hs
  have hs1' : s - 1 ≠ 0 := sub_ne_zero.2 hs1
  have hfac : riemannZeta s = s / (s - 1) * (1 - (s - 1) * I) := by
    rw [zeta_strip s hs hs1]
    field_simp
    ring
  rw [hfac, mul_eq_zero, sub_eq_zero, eq_comm (a := (1 : ℂ))]
  constructor
  · rintro (h | h)
    · exact absurd h (div_ne_zero hs0 hs1')
    · exact h
  · exact Or.inr

end LeftoverStrip
end Traditional
end InformationTheory
