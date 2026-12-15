-- EGPT — Electronic Graph Paper Theory
-- Copyright (C) 2026 Essam Abadir
-- Licensed under the DeSciX Community Source Code License (DCSL) v1.0.
-- See LICENSE and DeSciX_Community_License_v1.pdf in the repository root.
-- Provided WITHOUT ANY WARRANTY. See the DCSL for details.

module

public import LongWay.Further.RideCost
public import LongWay.Traditional.PlanckSphere
public import Mathlib.NumberTheory.LSeries.Dirichlet
public import Mathlib.NumberTheory.LSeries.Convolution
public import Mathlib.NumberTheory.LSeries.Linearity

/-!
# Traditional: RideSeries: the regrouped population's series, and the sphere's integral of the cavity

The core file `Physics/RideCost` regroups the cavity's (mode, ride) pairs by their cost: the pairs on
the cost `n` are `waysC C n` (the modes whose label divides `n`), and the labels they bring add to
`costC C n`. Here the same population is read in the standard dress, for a finite cavity `C` with
labels `≥ 1` and `1 < re s`.

(R1) THE GENERATOR OF THE RIDE NUMBERS. Each mode `f` contributes `f^(−s)` once; its rides
`k = 1, 2, 3, …` are every whole number, each once, whose series is `riemannZeta` (Mathlib's
`LSeriesHasSum_one`, used as a transport). Regrouped by cost, the population's series is the
product: `L(waysC C, s) = ζ(s) · Σ_{f ∈ C} f^(−s)` (`ways_series`), and with each pair bringing
its mode's label, `L(costC C, s) = ζ(s) · Σ_{f ∈ C} f^(1−s)` (`cost_series`). The product is
Mathlib's Dirichlet convolution of the modes' finitely supported count with the constant one
(`LSeriesHasSum.convolution`, a transport); the convolution's term at `n` is the count of modes
dividing `n` (`mode_conv`), which is the fibre the core counts (`ways_cast`, `cost_cast`, from
`RideCost.landing_eq`).

(R2) THE SPHERE. Each mode enters the sphere scaled by its own label: the Mellin transform of
`x ↦ Σ_{f ∈ C} bose(f·x)` is `Γ(s) ζ(s) Σ_{f ∈ C} f^(−s)` (`cavity_mellin`, from
`PlanckSphere.mellin_bose` and Mathlib's `mellin_comp_mul_left`), so the cavity's sum over its
modes, as the sphere's integral, IS `Γ(s)` times the series of the regrouped population
(`cavity_sphere`, `cavity_sphere_series`).

Statements print `Classical.choice` (Mathlib's reals, sums and integrals). Nothing here states or
uses anything about the zeros.
-/

@[expose] public section

namespace InformationTheory
namespace Traditional
namespace RideSeries

open Physics.RideCost (waysC costC landing landing_eq)
open PlanckSphere (bose boseC boseC_convergent mellin_bose)
open Set MeasureTheory LSeries
open scoped LSeries.notation

/-! ## (R1) The generator of the ride numbers -/

/-- one mode alone: the sequence valued `w` at its label and `0` elsewhere has the series
`w · f^(−s)` -/
theorem mode_hasSum (f : ℕ) (hf : 1 ≤ f) (w s : ℂ) :
    LSeriesHasSum (fun n => if n = f then w else 0) s (w * (f : ℂ) ^ (-s)) := by
  have ht : term (fun n => if n = f then w else 0) s
      = fun n => if n = f then w / (f : ℂ) ^ s else 0 := by
    funext n
    rcases eq_or_ne n 0 with rfl | hn
    · rw [term_zero]
      exact (ite_eq_right_iff.2 (fun h => absurd h (by omega))).symm
    · rw [term_of_ne_zero hn]
      split_ifs with h
      · rw [h]
      · exact zero_div _
  rw [LSeriesHasSum, ht, Complex.cpow_neg, ← div_eq_mul_inv]
  exact hasSum_ite_eq f _

/-- the convolution of one mode with the ride numbers is the indicator of the mode's label dividing
the cost -/
theorem mode_conv (f : ℕ) (w : ℂ) {n : ℕ} (hn : n ≠ 0) :
    ((fun m => if m = f then w else 0) ⍟ (1 : ℕ → ℂ)) n = if f ∣ n then w else 0 := by
  rw [convolution_def]
  simp only [Pi.one_apply, mul_one]
  rw [Nat.sum_divisorsAntidiagonal (fun a _ => if a = f then w else 0), Finset.sum_ite_eq']
  simp [Nat.mem_divisors, hn]

/-- one mode with all its rides: the series of the costs it lands on is `w · f^(−s) · ζ(s)`
(the ride numbers' series is `riemannZeta`, Mathlib's `LSeriesHasSum_one`, a transport) -/
theorem mode_dvd_hasSum (f : ℕ) (hf : 1 ≤ f) (w : ℂ) {s : ℂ} (hs : 1 < s.re) :
    LSeriesHasSum (fun n => if f ∣ n then w else 0) s (w * (f : ℂ) ^ (-s) * riemannZeta s) :=
  (LSeriesHasSum_congr s _ (fun hn => mode_conv f w hn)).1
    ((mode_hasSum f hf w s).convolution (LSeriesHasSum_one hs))

/-- the whole cavity: the series of the costs its pairs land on, each pair weighted by `w` of its
mode -/
theorem modes_dvd_hasSum (w : ℕ → ℂ) {s : ℂ} (hs : 1 < s.re) : ∀ C : List ℕ, (∀ f ∈ C, 1 ≤ f) →
    LSeriesHasSum (fun n => (C.map fun f : ℕ => if f ∣ n then w f else 0).sum) s
      ((C.map fun f : ℕ => w f * (f : ℂ) ^ (-s)).sum * riemannZeta s)
  | [], _ => by
      have h0 : term (fun n => (([] : List ℕ).map fun f => if f ∣ n then w f else 0).sum) s = 0 := by
        funext n
        simp [term_def]
      rw [LSeriesHasSum, h0, List.map_nil, List.sum_nil, zero_mul]
      exact hasSum_zero
  | f :: C, hpos => by
      have h1 := mode_dvd_hasSum f (hpos f (List.mem_cons_self ..)) (w f) hs
      have h2 := modes_dvd_hasSum w hs C (fun g hg => hpos g (List.mem_cons_of_mem f hg))
      have h3 := h1.add h2
      simp only [List.map_cons, List.sum_cons, add_mul]
      exact h3

/-- the core's multiplicity, cast: at a cost `n ≠ 0`, the pairs landing on `n` are the modes whose
label divides `n` (`RideCost.landing_eq`) -/
theorem ways_cast {n : ℕ} (hn : n ≠ 0) : ∀ C : List ℕ, (∀ f ∈ C, 1 ≤ f) →
    (C.map fun f : ℕ => if f ∣ n then (1 : ℂ) else 0).sum = (waysC C n : ℂ)
  | [], _ => by simp [waysC, TwoReadings.sum]
  | f :: C, hpos => by
      rw [List.map_cons, List.sum_cons,
        ways_cast hn C (fun g hg => hpos g (List.mem_cons_of_mem f hg))]
      show _ = ((landing f n + waysC C n : ℕ) : ℂ)
      rw [Nat.cast_add, landing_eq f n (hpos f (List.mem_cons_self ..)) (Nat.pos_of_ne_zero hn)]
      congr 1
      cases e : Nat.beq (n % f) 0
      · have hd : ¬ f ∣ n := fun h => Nat.ne_of_beq_eq_false e (Nat.mod_eq_zero_of_dvd h)
        simp [hd]
      · have hd : f ∣ n := Nat.dvd_of_mod_eq_zero (Nat.eq_of_beq_eq_true e)
        simp [hd]

/-- the core's cost books, cast: at a cost `n ≠ 0`, the labels the pairs on `n` bring are the
labels that divide `n` -/
theorem cost_cast {n : ℕ} (hn : n ≠ 0) : ∀ C : List ℕ, (∀ f ∈ C, 1 ≤ f) →
    (C.map fun f : ℕ => if f ∣ n then (f : ℂ) else 0).sum = (costC C n : ℂ)
  | [], _ => by simp [costC, TwoReadings.sum]
  | f :: C, hpos => by
      rw [List.map_cons, List.sum_cons,
        cost_cast hn C (fun g hg => hpos g (List.mem_cons_of_mem f hg))]
      show _ = ((landing f n * f + costC C n : ℕ) : ℂ)
      rw [Nat.cast_add, landing_eq f n (hpos f (List.mem_cons_self ..)) (Nat.pos_of_ne_zero hn)]
      congr 1
      cases e : Nat.beq (n % f) 0
      · have hd : ¬ f ∣ n := fun h => Nat.ne_of_beq_eq_false e (Nat.mod_eq_zero_of_dvd h)
        simp [hd]
      · have hd : f ∣ n := Nat.dvd_of_mod_eq_zero (Nat.eq_of_beq_eq_true e)
        simp [hd]

/-- (R1) THE REGROUPED POPULATION'S SERIES: `Σ_n waysC C n · n^(−s) = ζ(s) · Σ_{f ∈ C} f^(−s)` -/
theorem ways_series (C : List ℕ) (hpos : ∀ f ∈ C, 1 ≤ f) {s : ℂ} (hs : 1 < s.re) :
    LSeries (fun n => (waysC C n : ℂ)) s = riemannZeta s * (C.map fun f : ℕ => (f : ℂ) ^ (-s)).sum := by
  have h := (LSeriesHasSum_congr s _ (fun hn => ways_cast hn C hpos)).1
    (modes_dvd_hasSum (fun _ => 1) hs C hpos)
  rw [h.LSeries_eq, mul_comm]
  simp only [one_mul]

/-- (R1) THE BOOKS OF ENERGY'S SERIES: `Σ_n costC C n · n^(−s) = ζ(s) · Σ_{f ∈ C} f^(1−s)` -/
theorem cost_series (C : List ℕ) (hpos : ∀ f ∈ C, 1 ≤ f) {s : ℂ} (hs : 1 < s.re) :
    LSeries (fun n => (costC C n : ℂ)) s
      = riemannZeta s * (C.map fun f : ℕ => (f : ℂ) ^ (1 - s)).sum := by
  have h := (LSeriesHasSum_congr s _ (fun hn => cost_cast hn C hpos)).1
    (modes_dvd_hasSum (fun f => (f : ℂ)) hs C hpos)
  rw [h.LSeries_eq, mul_comm]
  congr 1
  refine congrArg List.sum (List.map_congr_left (fun f hf => ?_))
  have hf0 : (f : ℂ) ≠ 0 := by exact_mod_cast (Nat.pos_iff_ne_zero.1 (hpos f hf))
  rw [Complex.cpow_sub _ _ hf0, Complex.cpow_one, Complex.cpow_neg, div_eq_mul_inv]

/-! ## (R2) The sphere -/

/-- (R2) each mode enters the sphere scaled by its own label: the Mellin transform of the cavity's
sum over its modes is `Γ(s) ζ(s) Σ_{f ∈ C} f^(−s)` -/
theorem cavity_mellin {s : ℂ} (hs : 1 < s.re) : ∀ C : List ℕ, (∀ f ∈ C, 1 ≤ f) →
    HasMellin (fun x : ℝ => (C.map fun f : ℕ => boseC ((f : ℝ) * x)).sum) s
      (Complex.Gamma s * riemannZeta s * (C.map fun f : ℕ => (f : ℂ) ^ (-s)).sum)
  | [], _ => by
      refine ⟨?_, ?_⟩
      · simp [MellinConvergent]
      · simp [mellin]
  | f :: C, hpos => by
      have hf : (0 : ℝ) < f := by exact_mod_cast hpos f (List.mem_cons_self ..)
      have hg : MellinConvergent (fun x => boseC ((f : ℝ) * x)) s :=
        (MellinConvergent.comp_mul_left hf).2 (boseC_convergent hs)
      have ih := cavity_mellin hs C (fun g hg => hpos g (List.mem_cons_of_mem f hg))
      have h := hasMellin_add hg ih.1
      simp only [List.map_cons, List.sum_cons]
      refine ⟨h.1, ?_⟩
      rw [h.2, ih.2, mellin_comp_mul_left _ _ hf, mellin_bose hs, smul_eq_mul]
      push_cast
      ring

/-- (R2) THE SPHERE'S INTEGRAL OF THE CAVITY:
`∫_{x>0} x^(s−1) Σ_{f ∈ C} bose(f·x) = Γ(s) ζ(s) Σ_{f ∈ C} f^(−s)` -/
theorem cavity_sphere (C : List ℕ) (hpos : ∀ f ∈ C, 1 ≤ f) {s : ℂ} (hs : 1 < s.re) :
    ∫ x in Ioi (0 : ℝ), (x : ℂ) ^ (s - 1) * (C.map fun f : ℕ => ((bose ((f : ℝ) * x) : ℝ) : ℂ)).sum
      = Complex.Gamma s * riemannZeta s * (C.map fun f : ℕ => (f : ℂ) ^ (-s)).sum :=
  (cavity_mellin hs C hpos).2

/-- (R2) THE SPHERE IS THE REGROUPED POPULATION: the cavity's sum over its modes, as the sphere's
integral, is `Γ(s)` times the series `Σ_n waysC C n · n^(−s)` -/
theorem cavity_sphere_series (C : List ℕ) (hpos : ∀ f ∈ C, 1 ≤ f) {s : ℂ} (hs : 1 < s.re) :
    ∫ x in Ioi (0 : ℝ), (x : ℂ) ^ (s - 1) * (C.map fun f : ℕ => ((bose ((f : ℝ) * x) : ℝ) : ℂ)).sum
      = Complex.Gamma s * LSeries (fun n => (waysC C n : ℂ)) s := by
  rw [cavity_sphere C hpos hs, ways_series C hpos hs, mul_assoc]

end RideSeries
end Traditional
end InformationTheory
