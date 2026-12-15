-- EGPT — Electronic Graph Paper Theory
-- Copyright (C) 2026 Essam Abadir
-- Licensed under the DeSciX Community Source Code License (DCSL) v1.0.
-- See LICENSE and DeSciX_Community_License_v1.pdf in the repository root.
-- Provided WITHOUT ANY WARRANTY. See the DCSL for details.

module

public import LongWay.Traditional.Reflection
public import LongWay.Traditional.RideSeries
public import LongWay.Further.Station

/-!
# Traditional: the zeta function's windows are a station, and each depth is the one below, scaled

A WINDOW (`Tie.window S t s`) is a finite set `S` of primes, each a mode with the seats
`0, 1, …, 2^t − 1`; a seat `k` of the mode `p` weighs `k · log p`. An ARRANGEMENT is, for each
prime of `S`, the number of seats it fills (`k_p < 2^t`). The window is the station's population:
every arrangement entered once, at `exp (−s · its weight)`. Every statement here is an exact
identity or iff of finite sums and products, for every `s`; the data are the window `(S, t)` and
the rate `s`.

## Main statements
* (Z1) THE WINDOW IS THE STATION'S POPULATION. `window_arrangements`: the window is the sum over
  all arrangements of `∏_p (p^(−s))^(k_p)`; `term_exp`: that product is
  `exp (−s · Σ_p k_p · log p)`; `window_population`: the two together. The station: `seats S t`
  (for each `p ∈ S` and each level `j < t` one seat, family `[p]`, weight `2^j · log p`, the binary
  digits of `BoardSum.unary_is_binary`); `lift_population` (any station with real weights: the sum
  over its lift's records of `exp (−s · weight)` is `∏` over its units of `1 + exp (−s · weight)`);
  `window_is_station`: the window is the population of the lift of `seats S t`, each record once.
* (Z2) THE MIRROR IS THE STATION'S MIRROR. `term_mirror`: the term of an arrangement at `−s` is
  `Reflection.window_mirror`'s factor times the term of the mirrored arrangement `2^t − 1 − k_p` at
  `s`; `mirror_arrangement`: the mirror sends arrangements to arrangements and is its own inverse.
  `window_mirror` stays the owner of the summed statement.
* (Z3) THE SCALE LAW. `mode_one`: `mode 1 s p = 1 + p^(−s)`; `mode_levels`:
  `mode t s p = ∏_{j<t} mode 1 (2^j · s) p`; `mode_scale`:
  `mode (t+1) s p = mode t s p · mode 1 (2^t · s) p`; `window_levels`:
  `window S t s = ∏_{j<t} window S 1 (2^j · s)`; `window_scale`.
* (Z4) EXCLUSION AND THE BOSONIC MODE. The two-seat mode is exclusion (`mode_one`) and the many-seat
  mode is the product of two-seat modes at the rates `2^j · s` (`mode_levels`).
  `two_seat_occupancy`: at a real rate `σ`, the filled seat's share of the two-seat mode is
  `PlanckIntegral.fermi (σ · log p)`; `exclusion_is_exchange`: with `PlanckSphere.bose_exchange`
  (the owner of `bose x − 2 · bose (2x) = occ x`), the exchange at `x = σ · log p` is the two-seat
  share `p^(−σ) / (1 + p^(−σ))`. `PlanckSphere.fermi_lift_strip` stays the owner of the strip
  statement and is not restated.
* (Z5) WHERE A WINDOW VANISHES. `window_zero_iff`: `window S t s = 0 ↔ ∃ j < t,
  window S 1 (2^j · s) = 0`; `two_seat_zero_iff`: `window S 1 s' = 0 ↔ ∃ p ∈ S, p^(−s') = −1`;
  `two_seat_mode_zero_iff`: `mode 1 s' p = 0 ↔ re s' = 0 ∧ p^(−s') = −1`; `zero_fixed`: the
  agreement with `Tie.window_zero_on_line` (the owner): a zero is fixed by the window's mirror
  `s ↦ −conj s` (`Reflection.zero_line_fixed`).
* (Z6) RIGHT OF ONE, CITED. `right_of_one`: `Tie.windows_tend` and `RideSeries.ways_series`, the
  owners, collected; no limit is taken here.

## What is not claimed
Nothing here states or proves Mathlib's `RiemannHypothesis`, and nothing here is a statement about
the zeros of `riemannZeta` in the strip. The windows have no limit there (`Tie.windows_no_limit`, on
the books). This module is the zeta function's finite windows read as an instance of the station,
and the exact scale law between depths. No statement takes a hypothesis about zeros.

Mathlib's complex numbers and analysis are used; statements print `Classical.choice`. Not core.
-/

@[expose] public section

namespace InformationTheory
namespace Traditional
namespace ZetaIsStation

open Finset Filter Topology ComplexConjugate

/-! ## (Z3) The scale law -/

/-- a prime's weight at the rate `n · s` is its weight at `s`, `n` times over -/
theorem weight_scale (p : Nat.Primes) (n : ℕ) (s : ℂ) :
    ((p : ℕ) : ℂ) ^ (-(((n : ℕ) : ℂ) * s)) = (((p : ℕ) : ℂ) ^ (-s)) ^ n := by
  rw [← Complex.cpow_nat_mul]
  congr 1
  ring

/-- (Z3, Z4) THE TWO-SEAT MODE IS EXCLUSION: a seat empty or filled -/
theorem mode_one (s : ℂ) (p : Nat.Primes) : Tie.mode 1 s p = 1 + ((p : ℕ) : ℂ) ^ (-s) := by
  unfold Tie.mode
  simp [Finset.sum_range_succ]

/-- (Z3) the many-seat mode is the product of the two-seat modes at the rates `2^j · s` -/
theorem mode_levels (t : ℕ) (s : ℂ) (p : Nat.Primes) :
    Tie.mode t s p = ∏ j ∈ range t, Tie.mode 1 (((2 ^ j : ℕ) : ℂ) * s) p := by
  have e : Tie.mode t s p = ∑ k ∈ range (2 ^ t), (((p : ℕ) : ℂ) ^ (-s)) ^ k := rfl
  rw [e, BoardSum.unary_is_binary]
  refine Finset.prod_congr rfl fun j _ => ?_
  rw [mode_one, weight_scale]

/-- (Z3) THE SCALE LAW for one mode: depth `t + 1` is depth `t` times the two-seat mode at `2^t · s` -/
theorem mode_scale (t : ℕ) (s : ℂ) (p : Nat.Primes) :
    Tie.mode (t + 1) s p = Tie.mode t s p * Tie.mode 1 (((2 ^ t : ℕ) : ℂ) * s) p := by
  rw [mode_levels, mode_levels t, Finset.prod_range_succ]

/-- (Z3) THE SCALE LAW, CLOSED: the window at depth `t` is the product over the levels `j < t` of
the two-seat window at the rate `2^j · s` -/
theorem window_levels (S : Finset Nat.Primes) (t : ℕ) (s : ℂ) :
    Tie.window S t s = ∏ j ∈ range t, Tie.window S 1 (((2 ^ j : ℕ) : ℂ) * s) := by
  simp only [Tie.window]
  rw [Finset.prod_comm]
  exact Finset.prod_congr rfl fun p _ => mode_levels t s p

/-- (Z3) the one-step form: depth `t + 1` is depth `t` times the two-seat window at `2^t · s` -/
theorem window_scale (S : Finset Nat.Primes) (t : ℕ) (s : ℂ) :
    Tie.window S (t + 1) s = Tie.window S t s * Tie.window S 1 (((2 ^ t : ℕ) : ℂ) * s) := by
  rw [window_levels, window_levels S t, Finset.prod_range_succ]

/-! ## (Z5) Where a window vanishes, from the scale law -/

/-- (Z5) a window vanishes exactly where one of its levels' two-seat windows does -/
theorem window_zero_iff (S : Finset Nat.Primes) (t : ℕ) (s : ℂ) :
    Tie.window S t s = 0 ↔ ∃ j < t, Tie.window S 1 (((2 ^ j : ℕ) : ℂ) * s) = 0 := by
  rw [window_levels, Finset.prod_eq_zero_iff]
  simp only [Finset.mem_range]

/-- (Z5) the two-seat window vanishes exactly where some prime's weight is `−1` -/
theorem two_seat_zero_iff (S : Finset Nat.Primes) (s' : ℂ) :
    Tie.window S 1 s' = 0 ↔ ∃ p ∈ S, ((p : ℕ) : ℂ) ^ (-s') = -1 := by
  simp only [Tie.window]
  rw [Finset.prod_eq_zero_iff]
  refine exists_congr fun p => and_congr_right fun _ => ?_
  rw [mode_one]
  constructor
  · intro h; linear_combination h
  · intro h; linear_combination h

/-- (Z5) the exact zeros of the two-seat mode of `p` -/
theorem two_seat_mode_zero_iff (p : Nat.Primes) (s' : ℂ) :
    Tie.mode 1 s' p = 0 ↔ s'.re = 0 ∧ ((p : ℕ) : ℂ) ^ (-s') = -1 := by
  constructor
  · intro h
    refine ⟨Tie.window_zero_on_line {p} 1 s' ?_, ?_⟩
    · simp only [Tie.window, Finset.prod_singleton]
      exact h
    · rw [mode_one] at h
      linear_combination h
  · rintro ⟨-, h⟩
    rw [mode_one, h]
    ring

/-- (Z5) agreement with `Tie.window_zero_on_line` (the owner): a zero of a window is fixed by the
window's mirror `s ↦ −conj s` -/
theorem zero_fixed (S : Finset Nat.Primes) (t : ℕ) (s : ℂ) (h : Tie.window S t s = 0) :
    -conj s = s :=
  (Reflection.zero_line_fixed s).mpr (Tie.window_zero_on_line S t s h)

/-! ## (Z2) The mirror is the station's mirror -/

/-- (Z2) THE MIRROR ON ONE ARRANGEMENT: its term at `−s` is `window_mirror`'s factor times the term
of the mirrored arrangement `2^t − 1 − k_p` at `s` -/
theorem term_mirror (S : Finset Nat.Primes) (t : ℕ) (s : ℂ) (k : S → ℕ)
    (hk : ∀ p, k p < 2 ^ t) :
    ∏ p : S, ((((p : Nat.Primes) : ℕ) : ℂ) ^ (-(-s))) ^ (k p)
      = (∏ p ∈ S, (((p : ℕ) : ℂ) ^ s) ^ (2 ^ t - 1))
        * ∏ p : S, ((((p : Nat.Primes) : ℕ) : ℂ) ^ (-s)) ^ (2 ^ t - 1 - k p) := by
  rw [← Finset.prod_coe_sort S (fun p : Nat.Primes => (((p : ℕ) : ℂ) ^ s) ^ (2 ^ t - 1)),
    ← Finset.prod_mul_distrib]
  refine Finset.prod_congr rfl fun p _ => ?_
  have hx := Reflection.prime_cpow_ne_zero (p : Nat.Primes) s
  have hkp := hk p
  rw [neg_neg, Complex.cpow_neg, inv_pow,
    ← pow_sub₀ _ hx (by omega : 2 ^ t - 1 - k p ≤ 2 ^ t - 1)]
  congr 1
  omega

/-- (Z2) the mirror sends arrangements to arrangements, and is its own inverse -/
theorem mirror_arrangement (S : Finset Nat.Primes) (t : ℕ) (k : S → ℕ) (hk : ∀ p, k p < 2 ^ t) :
    (∀ p, 2 ^ t - 1 - k p < 2 ^ t) ∧ (fun p => 2 ^ t - 1 - (2 ^ t - 1 - k p)) = k := by
  have h1 : 1 ≤ 2 ^ t := Nat.one_le_two_pow
  refine ⟨fun p => by omega, funext fun p => ?_⟩
  have := hk p
  omega

/-! ## (Z1) The window is the station's population -/

/-- (Z1) the window is the sum, over all arrangements (`k_p < 2^t` for each `p ∈ S`), of
`∏_p (p^(−s))^(k_p)` -/
theorem window_arrangements (S : Finset Nat.Primes) (t : ℕ) (s : ℂ) :
    Tie.window S t s
      = ∑ k ∈ Fintype.piFinset (fun _ : S => range (2 ^ t)),
          ∏ p : S, ((((p : Nat.Primes) : ℕ) : ℂ) ^ (-s)) ^ (k p) := by
  simp only [Tie.window, Tie.mode]
  rw [← Finset.prod_coe_sort S, Finset.prod_univ_sum]

/-- (Z1) an arrangement's term is `exp (−s · its weight)`, the weight `Σ_p k_p · log p` -/
theorem term_exp (S : Finset Nat.Primes) (s : ℂ) (k : S → ℕ) :
    ∏ p : S, ((((p : Nat.Primes) : ℕ) : ℂ) ^ (-s)) ^ (k p)
      = Complex.exp (-s * ∑ p : S, ((k p : ℕ) : ℂ) * ((Real.log (((p : Nat.Primes) : ℕ) : ℝ) : ℝ) : ℂ)) := by
  rw [Finset.mul_sum, Complex.exp_sum]
  refine Finset.prod_congr rfl fun p _ => ?_
  rw [Complex.cpow_def_of_ne_zero (Nat.cast_ne_zero.mpr (p : Nat.Primes).2.ne_zero),
    ← Complex.exp_natCast_mul, Complex.ofReal_log (Nat.cast_nonneg _), Complex.ofReal_natCast]
  congr 1
  ring

/-- (Z1) THE WINDOW IS THE STATION'S POPULATION: every arrangement once, at `exp (−s · weight)` -/
theorem window_population (S : Finset Nat.Primes) (t : ℕ) (s : ℂ) :
    Tie.window S t s
      = ∑ k ∈ Fintype.piFinset (fun _ : S => range (2 ^ t)),
          Complex.exp (-s * ∑ p : S, ((k p : ℕ) : ℂ) * ((Real.log (((p : Nat.Primes) : ℕ) : ℝ) : ℝ) : ℂ)) := by
  rw [window_arrangements]
  exact Finset.sum_congr rfl fun k _ => term_exp S s k

/-- (Z1) for any units with real weights: the sum over all records (each unit occupied or not) of
`exp (−s · the occupied weight)` is the product over the units of `1 + exp (−s · weight)` -/
theorem records_sum {α : Type} (s : ℂ) (w : α → ℝ) : ∀ L : List α,
    ((TwoStages.allAddr L.length).map fun r =>
        Complex.exp (-s * ((TwoReadings.sum w (Station.occ L r) : ℝ) : ℂ))).sum
      = (L.map fun a => 1 + Complex.exp (-s * ((w a : ℝ) : ℂ))).prod
  | [] => by
      show Complex.exp (-s * ((TwoReadings.sum w [] : ℝ) : ℂ)) + 0 = 1
      simp [TwoReadings.sum]
  | a :: L => by
      have h1 : ∀ r, Complex.exp (-s * ((TwoReadings.sum w (Station.occ (a :: L) (true :: r)) : ℝ) : ℂ))
          = Complex.exp (-s * ((w a : ℝ) : ℂ))
            * Complex.exp (-s * ((TwoReadings.sum w (Station.occ L r) : ℝ) : ℂ)) := fun r => by
        show Complex.exp (-s * ((w a + TwoReadings.sum w (Station.occ L r) : ℝ) : ℂ)) = _
        rw [Complex.ofReal_add, mul_add, Complex.exp_add]
      have h2 : ∀ r, Station.occ (a :: L) (false :: r) = Station.occ L r := fun _ => rfl
      rw [List.length_cons, TwoStages.allAddr, List.map_append, List.sum_append, List.map_map,
        List.map_map, List.map_cons, List.prod_cons]
      simp only [Function.comp_def, h1, h2]
      rw [List.sum_map_mul_left, records_sum s w L]
      ring

/-- (Z1) a station's lift, read at the rate `s`: the sum over its records is the product over its
units of `1 + exp (−s · weight)` -/
theorem lift_population {α : Type} (S : Station α ℝ) (s : ℂ) :
    (S.lift.window.map fun r => Complex.exp (-s * ((S.lift.weight r : ℝ) : ℂ))).sum
      = (S.window.map fun a => 1 + Complex.exp (-s * ((S.weight a : ℝ) : ℂ))).prod :=
  records_sum s S.weight S.window

/-- the window's binary seats: for each prime `p` of `S` and each level `j < t` one seat, of the
family `[p]`, weighing `2^j · log p` -/
noncomputable def seats (S : Finset Nat.Primes) (t : ℕ) : Station (Nat.Primes × ℕ) ℝ where
  window := S.toList.flatMap fun p => (range t).toList.map fun j => (p, j)
  box a := [(a.1 : ℕ)]
  weight a := (2 : ℝ) ^ a.2 * Real.log ((a.1 : ℕ) : ℝ)

theorem prod_flatMap_map {α β : Type} (f : β → ℂ) (g : α → List β) : ∀ L : List α,
    ((L.flatMap g).map f).prod = (L.map fun a => ((g a).map f).prod).prod
  | [] => rfl
  | a :: L => by
      rw [List.flatMap_cons, List.map_append, List.prod_append, prod_flatMap_map f g L,
        List.map_cons, List.prod_cons]

/-- one binary seat at the rate `s`: `exp (−s · 2^j · log p) = (p^(−s))^(2^j)` -/
theorem seat_weight (p : Nat.Primes) (j : ℕ) (s : ℂ) :
    Complex.exp (-s * (((2 : ℝ) ^ j * Real.log ((p : ℕ) : ℝ) : ℝ) : ℂ))
      = (((p : ℕ) : ℂ) ^ (-s)) ^ (2 ^ j) := by
  rw [Complex.cpow_def_of_ne_zero (Nat.cast_ne_zero.mpr p.2.ne_zero), ← Complex.exp_natCast_mul,
    Complex.ofReal_mul, Complex.ofReal_log (Nat.cast_nonneg _), Complex.ofReal_natCast]
  congr 1
  push_cast
  ring

/-- (Z1) THE WINDOW IS THE POPULATION OF THE STATION'S LIFT: the sum over all records of the binary
seats of `S` at depth `t`, each record once, at `exp (−s · its weight)` -/
theorem window_is_station (S : Finset Nat.Primes) (t : ℕ) (s : ℂ) :
    Tie.window S t s
      = ((seats S t).lift.window.map fun r =>
          Complex.exp (-s * (((seats S t).lift.weight r : ℝ) : ℂ))).sum := by
  rw [lift_population]
  show _ = ((S.toList.flatMap fun p => (range t).toList.map fun j => (p, j)).map
      fun a => 1 + Complex.exp (-s * (((2 : ℝ) ^ a.2 * Real.log ((a.1 : ℕ) : ℝ) : ℝ) : ℂ))).prod
  rw [prod_flatMap_map, Finset.prod_map_toList]
  refine Finset.prod_congr rfl fun p _ => ?_
  rw [List.map_map, Finset.prod_map_toList]
  have e : Tie.mode t s p = ∑ k ∈ range (2 ^ t), (((p : ℕ) : ℂ) ^ (-s)) ^ k := rfl
  rw [e, BoardSum.unary_is_binary]
  refine Finset.prod_congr rfl fun j _ => ?_
  simp only [Function.comp_apply]
  rw [seat_weight]

/-! ## (Z4) Exclusion and the bosonic mode -/

/-- (Z4) at a real rate `σ`, the filled seat's share of the two-seat mode is the fermi occupancy at
the level `σ · log p` -/
theorem two_seat_occupancy (p : Nat.Primes) (σ : ℝ) :
    Tie.mode 1 σ p * PlanckIntegral.fermi (σ * Real.log ((p : ℕ) : ℝ)) = ((p : ℕ) : ℂ) ^ (-(σ : ℂ)) := by
  rw [mode_one, Tie.weight_real, PlanckIntegral.fermi_eq_occ, PlanckIntegral.occ, ← Complex.ofReal_one,
    ← Complex.ofReal_add, ← Complex.ofReal_mul]
  congr 1
  have hp : (0 : ℝ) < ((p : ℕ) : ℝ) := by exact_mod_cast p.2.pos
  rw [Real.rpow_def_of_pos hp]
  have hy : 0 < Real.exp (σ * Real.log ((p : ℕ) : ℝ)) := Real.exp_pos _
  have e : Real.exp (Real.log ((p : ℕ) : ℝ) * -σ) = (Real.exp (σ * Real.log ((p : ℕ) : ℝ)))⁻¹ := by
    rw [← Real.exp_neg]; congr 1; ring
  rw [e]
  field_simp

/-- (Z4) agreement with `PlanckSphere.bose_exchange` (the owner): at the level `x = σ · log p`, the
bosonic exchange `bose x − 2 · bose (2x)` is the two-seat share `p^(−σ) / (1 + p^(−σ))` -/
theorem exclusion_is_exchange (p : Nat.Primes) {σ : ℝ} (hσ : 0 < σ) :
    PlanckSphere.bose (σ * Real.log ((p : ℕ) : ℝ))
        - 2 * PlanckSphere.bose (2 * (σ * Real.log ((p : ℕ) : ℝ)))
      = ((p : ℕ) : ℝ) ^ (-σ) / (1 + ((p : ℕ) : ℝ) ^ (-σ)) := by
  have hp1 : (1 : ℝ) < ((p : ℕ) : ℝ) := by exact_mod_cast p.2.one_lt
  rw [PlanckSphere.bose_exchange (mul_pos hσ (Real.log_pos hp1)), PlanckIntegral.occ,
    Real.rpow_def_of_pos (by linarith)]
  have e : Real.exp (Real.log ((p : ℕ) : ℝ) * -σ) = (Real.exp (σ * Real.log ((p : ℕ) : ℝ)))⁻¹ := by
    rw [← Real.exp_neg]; congr 1; ring
  have hy : 0 < Real.exp (σ * Real.log ((p : ℕ) : ℝ)) := Real.exp_pos _
  rw [e]
  field_simp

/-! ## (Z6) Right of one, cited -/

/-- (Z6) right of one, the owners collected: the windows tend to `ζ(s) / ζ(2^t · s)`
(`Tie.windows_tend`) and the regrouped population's series is `ζ(s) · Σ_{f ∈ C} f^(−s)`
(`RideSeries.ways_series`); no limit is taken here -/
theorem right_of_one (t : ℕ) {s : ℂ} (hs : 1 < s.re) :
    Tendsto (fun S : Finset Nat.Primes => Tie.window S t s) atTop
        (𝓝 (riemannZeta s / riemannZeta (((2 ^ t : ℕ) : ℂ) * s)))
      ∧ ∀ C : List ℕ, (∀ f ∈ C, 1 ≤ f) →
        LSeries (fun n => (Physics.RideCost.waysC C n : ℂ)) s
          = riemannZeta s * (C.map fun f : ℕ => (f : ℂ) ^ (-s)).sum :=
  ⟨Tie.windows_tend t hs, fun C hpos => RideSeries.ways_series C hpos hs⟩

end ZetaIsStation
end Traditional
end InformationTheory
