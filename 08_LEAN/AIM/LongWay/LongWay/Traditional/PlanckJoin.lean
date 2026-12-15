-- EGPT — Electronic Graph Paper Theory
-- Copyright (C) 2026 Essam Abadir
-- Licensed under the DeSciX Community Source Code License (DCSL) v1.0.
-- See LICENSE and DeSciX_Community_License_v1.pdf in the repository root.
-- Provided WITHOUT ANY WARRANTY. See the DCSL for details.

module

public import LongWay.Further.OneBudget
public import LongWay.Traditional.PlanckSphere
public import InformationTheory.EntropyNumber.Hierarchy
public import InformationTheory.Transport.EntropyNumber.Real

/-!
# Traditional: the cavity's occupancy in the level's own steps, and one temperature as equal steps

This file is in the standard dress (`Traditional/`), outside the core: it uses Mathlib's reals,
`Real.log` and `Real.exp`, and its statements print `Classical.choice` (through Mathlib's reals and
the library's `entropyRealEquivReal`). The data of every statement are the cavity's mode labels `C`
and one budget `E` (a level-0 object in (a)); the level, the step, the bend and the occupancy are
definitions computed from them.

* THE LEVEL `λ(e) = log Ω(C, e)` (`level`), THE STEP `β(e) = λ(e) − λ(e − 1)` (`step`), THE BEND
  `δ(e) = β(e) − β(e − 1)` (`bend`, the second difference of the level).
* (J3) THE OCCUPANCY BY STEPS (`rides_by_steps`): the rides on mode `i` (label `f`) over all
  arrangements at `E` are `Ω(E) · Σ_k exp(−Σ_{j < k·f} β(E − j))`, the sum over the rides `k ≥ 1` the
  budget allows whose count `Ω(E − k·f)` is positive (the others add zero rides); with a mode of
  label `1` no ride drops out (`rides_by_steps_one`). Nothing is assumed about the steps.
* (a) BETWEEN THE TWO LEVELS (`rides_two_levels`): the budget a level-0 object (`Nat_L 0`, through
  `entropyNatEquivNat`), each level a level-one object (`Nat_L 1`, through `entropyRealEquivReal`).
* (b) THE CARRY BY PARTS (`steps_by_parts`, `term_by_parts`, `rides_by_parts`):
  `Σ_{j<n} β(E − j) = n·β(E) − Σ_{m<n} (n − 1 − m)·δ(E − m)`, so each term is Planck's term at the
  budget's own step, `exp(−k·f·β(E))`, times `exp(Σ_{m<k·f} (k·f − 1 − m)·δ(E − m))`, exactly.
* (c) THE CASE OF EQUAL STEPS (`rides_equal_steps_real`, `rides_equal_steps_bose`): where the steps
  on the stretch of the `K` rides are all `β(E)`, `rides · (e^{f·β(E)} − 1) = Ω(E)·(1 − e^{−K·f·β(E)})`,
  and with `β(E) ≠ 0`, `rides = Ω(E) · bose(f·β(E)) · (1 − e^{−K·f·β(E)})`.
* (d) THE BOOKS (`energy_by_steps`, `energy_steps`): `E·Ω(E) = Ω(E)·Σ_i fᵢ·Σ_k exp(−Σ steps)`, and
  where `Ω(E) > 0`, `E = Σ_i fᵢ·Σ_k exp(−Σ steps)`.

SHOWN: the identities above, from `OneBudget.rides_any` and `OneBudget.energy_books`.
NOT claimed: that the steps are equal on any stretch; any bound, limit or estimate.
-/

@[expose] public section

set_option linter.style.longLine false
set_option linter.style.header false
set_option linter.style.emptyLine false

namespace InformationTheory
namespace Traditional
namespace PlanckJoin

open Physics Physics.OneBudget
open Physics.PlanckLaw (sumBelow)
open TwoReadings (sum sum_mul_left sum_congr_mem sum_append)
open PlanckSphere (bose)

/-! ## The level, the step and the bend, computed from the count -/

/-- THE LEVEL of a budget `e`: the logarithm of its count (Mathlib's `Real.log`, the dress) -/
noncomputable def level (C : List ℕ) (e : ℕ) : ℝ := Real.log (Omega C e)

/-- THE STEP at `e`: what the unit from `e − 1` to `e` adds to the level -/
noncomputable def step (C : List ℕ) (e : ℕ) : ℝ := level C e - level C (e - 1)

/-- THE BEND at `e`: the second difference of the level, the step at `e` less the step below -/
noncomputable def bend (C : List ℕ) (e : ℕ) : ℝ := step C e - step C (e - 1)

/-! ## Sums below a position over ℝ -/

theorem telescope (F : ℕ → ℝ) (E : ℕ) :
    ∀ n, sumBelow (fun j => F (E - j) - F (E - j - 1)) n = F E - F (E - n)
  | 0 => by
      show (0 : ℝ) = F E - F (E - 0)
      rw [Nat.sub_zero, sub_self]
  | n + 1 => by
      show sumBelow (fun j => F (E - j) - F (E - j - 1)) n + (F (E - n) - F (E - n - 1))
        = F E - F (E - (n + 1))
      rw [telescope F E n, Nat.sub_sub]
      ring

theorem sumBelow_congr_real (g h : ℕ → ℝ) :
    ∀ n, (∀ j, j < n → g j = h j) → sumBelow g n = sumBelow h n
  | 0, _ => rfl
  | n + 1, H => by
      show sumBelow g n + g n = sumBelow h n + h n
      rw [sumBelow_congr_real g h n (fun j hj => H j (Nat.lt_succ_of_lt hj)), H n (Nat.lt_succ_self n)]

theorem sumBelow_const_real (c : ℝ) : ∀ n, sumBelow (fun _ => c) n = n * c
  | 0 => by show (0 : ℝ) = (0 : ℕ) * c; rw [Nat.cast_zero, zero_mul]
  | n + 1 => by
      show sumBelow (fun _ => c) n + c = ((n + 1 : ℕ) : ℝ) * c
      rw [sumBelow_const_real c n]; push_cast; ring

theorem sumBelow_mul_real (c : ℝ) (g : ℕ → ℝ) :
    ∀ n, sumBelow (fun j => c * g j) n = c * sumBelow g n
  | 0 => by show (0 : ℝ) = c * 0; rw [mul_zero]
  | n + 1 => by
      show sumBelow (fun j => c * g j) n + c * g n = c * (sumBelow g n + g n)
      rw [sumBelow_mul_real c g n]; ring

theorem cast_sumBelow (g : ℕ → ℕ) : ∀ n, ((sumBelow g n : ℕ) : ℝ) = sumBelow (fun j => (g j : ℝ)) n
  | 0 => by show ((0 : ℕ) : ℝ) = 0; rw [Nat.cast_zero]
  | n + 1 => by
      show ((sumBelow g n + g n : ℕ) : ℝ) = sumBelow (fun j => (g j : ℝ)) n + (g n : ℝ)
      rw [Nat.cast_add, cast_sumBelow g n]

theorem cast_sum (g : ℕ → ℕ) : ∀ L : List ℕ, ((sum g L : ℕ) : ℝ) = sum (fun k => (g k : ℝ)) L
  | [] => by show ((0 : ℕ) : ℝ) = 0; rw [Nat.cast_zero]
  | x :: L => by
      show ((g x + sum g L : ℕ) : ℝ) = (g x : ℝ) + sum (fun k => (g k : ℝ)) L
      rw [Nat.cast_add, cast_sum g L]

/-- the terms of zero count drop out of a sum of counts -/
theorem sum_filter_pos (g : ℕ → ℕ) :
    ∀ L : List ℕ, sum g L = sum g (L.filter fun k => Nat.blt 0 (g k))
  | [] => rfl
  | x :: L => by
      by_cases hx : 0 < g x
      · rw [List.filter_cons_of_pos (p := fun k => Nat.blt 0 (g k)) (a := x) (l := L)
          (Nat.blt_eq.mpr hx)]
        show g x + sum g L = g x + sum g _
        rw [sum_filter_pos g L]
      · rw [List.filter_cons_of_neg (p := fun k => Nat.blt 0 (g k)) (a := x) (l := L)
          (fun h => hx (Nat.blt_eq.mp h))]
        show g x + sum g L = _
        rw [Nat.eq_zero_of_not_pos hx, Nat.zero_add, sum_filter_pos g L]

/-! ## (J3) The occupancy in the level's own steps -/

/-- THE STEPS OF A STRETCH ADD TO THE DROP OF THE LEVEL: `Σ_{j<n} β(E − j) = λ(E) − λ(E − n)` -/
theorem steps_sum (C : List ℕ) (E n : ℕ) :
    sumBelow (fun j => step C (E - j)) n = level C E - level C (E - n) :=
  telescope (level C) E n

/-- ONE TERM: where the counts at `E − n` and `E` are positive,
`Ω(E − n) = Ω(E) · exp(−Σ_{j<n} β(E − j))` -/
theorem count_by_steps (C : List ℕ) (E n : ℕ) (h0 : 0 < Omega C (E - n)) (hE : 0 < Omega C E) :
    (Omega C (E - n) : ℝ) = Omega C E * Real.exp (-(sumBelow (fun j => step C (E - j)) n)) := by
  have h0' : (0 : ℝ) < Omega C (E - n) := by exact_mod_cast h0
  have hE' : (0 : ℝ) < Omega C E := by exact_mod_cast hE
  rw [steps_sum, neg_sub, Real.exp_sub, level, level, Real.exp_log h0', Real.exp_log hE']
  field_simp

/-- (J3) THE OCCUPANCY BY STEPS. The rides on the mode at `i` over all arrangements at `E` are
`Ω(E)` times the sum, over the rides `k` the budget allows with a positive count left, of
`exp(−Σ_{j < k·f} β(E − j))`: the steps the `k` rides pass, read from the count. -/
theorem rides_by_steps (C : List ℕ) (hpos : ∀ f ∈ C, 1 ≤ f) (i : ℕ) (hi : i < C.length) (E : ℕ) :
    (ridesOn i C E : ℝ)
      = Omega C E * sum (fun k => Real.exp (-(sumBelow (fun j => step C (E - j)) (k * C.getD i 0))))
          ((posRides (C.getD i 0) E).filter fun k => Nat.blt 0 (Omega C (E - k * C.getD i 0))) := by
  rw [rides_any C hpos i hi E, sum_filter_pos (fun k => Omega C (E - k * C.getD i 0)), cast_sum,
    ← sum_mul_left]
  refine sum_congr_mem _ _ _ (fun k hk => ?_)
  have h0 : 0 < Omega C (E - k * C.getD i 0) := Nat.blt_eq.mp (List.mem_filter.1 hk).2
  exact count_by_steps C E _ h0 (omega_pos_of_ride C hpos i hi E k (List.mem_filter.1 hk).1 h0)

/-- with a mode of label `1` every count is positive and no ride drops out -/
theorem rides_by_steps_one (C : List ℕ) (hpos : ∀ f ∈ C, 1 ≤ f) (h1 : 1 ∈ C) (i : ℕ)
    (hi : i < C.length) (E : ℕ) :
    (ridesOn i C E : ℝ)
      = Omega C E * sum (fun k => Real.exp (-(sumBelow (fun j => step C (E - j)) (k * C.getD i 0))))
          (posRides (C.getD i 0) E) := by
  rw [rides_by_steps C hpos i hi E,
    List.filter_eq_self.2 (fun k _ => Nat.blt_eq.mpr (omega_pos_of_one C h1 _))]

/-! ## (a) Typed between the two levels of the hierarchy -/

/-- the budget `j` units below a level-0 budget, a level-0 object -/
def below (b : Nat_L 0) (j : ℕ) : Nat_L 0 := entropyNatEquivNat.symm (entropyNatEquivNat b - j)

/-- the level of a level-0 budget, as a level-one object -/
noncomputable def levelOne (C : List ℕ) (b : Nat_L 0) : Nat_L 1 :=
  entropyRealEquivReal.symm (level C (entropyNatEquivNat b))

/-- (a) THE OCCUPANCY BETWEEN THE TWO LEVELS: the budget a level-0 object `b`, each step the
difference of two level-one objects, the levels of `b` less `j` and `j + 1` units -/
theorem rides_two_levels (C : List ℕ) (hpos : ∀ f ∈ C, 1 ≤ f) (i : ℕ) (hi : i < C.length)
    (b : Nat_L 0) :
    (ridesOn i C (entropyNatEquivNat b) : ℝ)
      = Omega C (entropyNatEquivNat b) * sum (fun k => Real.exp (-(sumBelow
          (fun j => entropyRealEquivReal (levelOne C (below b j))
            - entropyRealEquivReal (levelOne C (below b (j + 1)))) (k * C.getD i 0))))
          ((posRides (C.getD i 0) (entropyNatEquivNat b)).filter
            fun k => Nat.blt 0 (Omega C (entropyNatEquivNat b - k * C.getD i 0))) := by
  have hs : (fun j => entropyRealEquivReal (levelOne C (below b j))
      - entropyRealEquivReal (levelOne C (below b (j + 1))))
      = fun j => step C (entropyNatEquivNat b - j) := by
    funext j
    simp only [levelOne, below, Equiv.apply_symm_apply, step, Nat.sub_sub]
  rw [hs]
  exact rides_by_steps C hpos i hi _

/-! ## (b) The carry by parts -/

/-- the bends of a stretch add to the drop of the step: `Σ_{m<n} δ(E − m) = β(E) − β(E − n)` -/
theorem bends_sum (C : List ℕ) (E n : ℕ) :
    sumBelow (fun m => bend C (E - m)) n = step C E - step C (E - n) :=
  telescope (step C) E n

/-- (b) THE STEPS BY PARTS: `Σ_{j<n} β(E − j) = n·β(E) − Σ_{m<n} (n − 1 − m)·δ(E − m)` -/
theorem steps_by_parts (C : List ℕ) (E : ℕ) : ∀ n,
    sumBelow (fun j => step C (E - j)) n
      = n * step C E - sumBelow (fun m => ((n - 1 - m : ℕ) : ℝ) * bend C (E - m)) n
  | 0 => by
      show (0 : ℝ) = ((0 : ℕ) : ℝ) * step C E - 0
      rw [Nat.cast_zero, zero_mul, sub_zero]
  | n + 1 => by
      have hw : sumBelow (fun m => ((n + 1 - 1 - m : ℕ) : ℝ) * bend C (E - m)) n
          = sumBelow (fun m => ((n - 1 - m : ℕ) : ℝ) * bend C (E - m) + bend C (E - m)) n :=
        sumBelow_congr_real _ _ n (fun m hm => by
          rw [show n + 1 - 1 - m = (n - 1 - m) + 1 by omega, Nat.cast_succ]; ring)
      show sumBelow (fun j => step C (E - j)) n + step C (E - n)
        = ((n + 1 : ℕ) : ℝ) * step C E
          - (sumBelow (fun m => ((n + 1 - 1 - m : ℕ) : ℝ) * bend C (E - m)) n
            + ((n + 1 - 1 - n : ℕ) : ℝ) * bend C (E - n))
      rw [hw, Physics.PlanckLaw.sumBelow_add, bends_sum, steps_by_parts C E n,
        show n + 1 - 1 - n = 0 by omega]
      push_cast
      ring

/-- (b) EACH TERM IS PLANCK'S TERM AT THE BUDGET'S OWN STEP TIMES AN EXACT FACTOR -/
theorem term_by_parts (C : List ℕ) (E n : ℕ) :
    Real.exp (-(sumBelow (fun j => step C (E - j)) n))
      = Real.exp (-((n : ℝ) * step C E))
        * Real.exp (sumBelow (fun m => ((n - 1 - m : ℕ) : ℝ) * bend C (E - m)) n) := by
  rw [steps_by_parts, ← Real.exp_add]
  congr 1
  ring

/-- (b) THE OCCUPANCY BY PARTS -/
theorem rides_by_parts (C : List ℕ) (hpos : ∀ f ∈ C, 1 ≤ f) (i : ℕ) (hi : i < C.length) (E : ℕ) :
    (ridesOn i C E : ℝ)
      = Omega C E * sum (fun k => Real.exp (-(((k * C.getD i 0 : ℕ) : ℝ) * step C E))
          * Real.exp (sumBelow (fun m => ((k * C.getD i 0 - 1 - m : ℕ) : ℝ) * bend C (E - m))
              (k * C.getD i 0)))
          ((posRides (C.getD i 0) E).filter fun k => Nat.blt 0 (Omega C (E - k * C.getD i 0))) := by
  rw [rides_by_steps C hpos i hi E]
  congr 1
  exact TwoReadings.sum_ext (fun k => term_by_parts C E _) _

/-! ## (c) The case of equal steps -/

theorem geometric_exp (x : ℝ) : ∀ K : ℕ,
    sum (fun k : ℕ => Real.exp (-((k : ℝ) * x))) ((List.range K).map Nat.succ) * (Real.exp x - 1)
      = 1 - Real.exp (-((K : ℝ) * x))
  | 0 => by
      show (0 : ℝ) * (Real.exp x - 1) = 1 - Real.exp (-(((0 : ℕ) : ℝ) * x))
      simp
  | K + 1 => by
      rw [List.range_succ, List.map_append, sum_append]
      show (sum (fun k : ℕ => Real.exp (-((k : ℝ) * x))) ((List.range K).map Nat.succ)
          + (Real.exp (-(((K + 1 : ℕ) : ℝ) * x)) + 0)) * (Real.exp x - 1)
        = 1 - Real.exp (-(((K + 1 : ℕ) : ℝ) * x))
      have hm : Real.exp (-(((K + 1 : ℕ) : ℝ) * x)) * Real.exp x = Real.exp (-((K : ℝ) * x)) := by
        rw [← Real.exp_add]; congr 1; push_cast; ring
      rw [add_zero, add_mul, geometric_exp x K, mul_sub, hm, mul_one]
      ring

/-- (c) THE CASE OF EQUAL STEPS, cross-multiplied: where every count on the rides is positive
and every step on the stretch of the `K` rides is the budget's own step `β(E)`,
`rides · (e^{f·β(E)} − 1) = Ω(E) · (1 − e^{−K·f·β(E)})` -/
theorem rides_equal_steps_real (C : List ℕ) (hpos : ∀ f ∈ C, 1 ≤ f) (i : ℕ) (hi : i < C.length)
    (E : ℕ) (hcnt : ∀ k ∈ posRides (C.getD i 0) E, 0 < Omega C (E - k * C.getD i 0))
    (heq : ∀ j, j < (posRides (C.getD i 0) E).length * C.getD i 0 → step C (E - j) = step C E) :
    (ridesOn i C E : ℝ) * (Real.exp (C.getD i 0 * step C E) - 1)
      = Omega C E * (1 - Real.exp (-(((posRides (C.getD i 0) E).length : ℝ)
          * (C.getD i 0 * step C E)))) := by
  have hf : 1 ≤ C.getD i 0 := hpos _ (getD_mem C i hi)
  rw [rides_by_steps C hpos i hi E, List.filter_eq_self.2 (fun k hk => Nat.blt_eq.mpr (hcnt k hk))]
  have hR := posRides_range hf E
  have hterm : ∀ k ∈ posRides (C.getD i 0) E,
      Real.exp (-(sumBelow (fun j => step C (E - j)) (k * C.getD i 0)))
        = Real.exp (-((k : ℝ) * (C.getD i 0 * step C E))) := by
    intro k hk
    have hk' : k ≤ (posRides (C.getD i 0) E).length := by
      rw [hR] at hk
      obtain ⟨j, hj, rfl⟩ := List.mem_map.1 hk
      exact List.mem_range.1 hj
    rw [sumBelow_congr_real _ (fun _ => step C E) _ (fun j hj => heq j (Nat.lt_of_lt_of_le hj
      (Nat.mul_le_mul_right _ hk'))), sumBelow_const_real]
    push_cast; ring_nf
  rw [TwoReadings.sum_congr_mem _ _ _ hterm, mul_assoc, hR, geometric_exp, List.length_map,
    List.length_range]

/-- (c) with `PlanckSphere.bose`, where the budget's step is not zero:
`rides = Ω(E) · bose(f·β(E)) · (1 − e^{−K·f·β(E)})` -/
theorem rides_equal_steps_bose (C : List ℕ) (hpos : ∀ f ∈ C, 1 ≤ f) (i : ℕ) (hi : i < C.length)
    (E : ℕ) (hcnt : ∀ k ∈ posRides (C.getD i 0) E, 0 < Omega C (E - k * C.getD i 0))
    (heq : ∀ j, j < (posRides (C.getD i 0) E).length * C.getD i 0 → step C (E - j) = step C E)
    (hne : step C E ≠ 0) :
    (ridesOn i C E : ℝ)
      = Omega C E * bose (C.getD i 0 * step C E)
        * (1 - Real.exp (-(((posRides (C.getD i 0) E).length : ℝ) * (C.getD i 0 * step C E)))) := by
  have hf : (1 : ℝ) ≤ C.getD i 0 := by exact_mod_cast hpos _ (getD_mem C i hi)
  have hx : (C.getD i 0 : ℝ) * step C E ≠ 0 := mul_ne_zero (by linarith) hne
  have hd : Real.exp (C.getD i 0 * step C E) - 1 ≠ 0 := by
    intro h
    apply hx
    have : Real.exp (C.getD i 0 * step C E) = Real.exp 0 := by rw [Real.exp_zero]; linarith
    exact Real.exp_injective this
  have h := rides_equal_steps_real C hpos i hi E hcnt heq
  have h2 : (ridesOn i C E : ℝ) = (Omega C E * (1 - Real.exp (-(((posRides (C.getD i 0) E).length : ℝ)
      * (C.getD i 0 * step C E))))) / (Real.exp (C.getD i 0 * step C E) - 1) := by
    rw [← h]; field_simp
  rw [h2, bose]
  ring

/-! ## (d) The books -/

/-- (d) THE BOOKS IN STEPS: `E · Ω(E) = Σ_i fᵢ · Ω(E) · Σ_k exp(−Σ steps)` -/
theorem energy_by_steps (C : List ℕ) (hpos : ∀ f ∈ C, 1 ≤ f) (E : ℕ) :
    (E : ℝ) * Omega C E
      = Omega C E * sumBelow (fun i => (C.getD i 0 : ℝ)
          * sum (fun k => Real.exp (-(sumBelow (fun j => step C (E - j)) (k * C.getD i 0))))
            ((posRides (C.getD i 0) E).filter fun k => Nat.blt 0 (Omega C (E - k * C.getD i 0))))
          C.length := by
  have h := congrArg (fun x : ℕ => (x : ℝ)) (energy_books C E)
  simp only [cast_sumBelow, Nat.cast_mul] at h
  rw [← h, ← sumBelow_mul_real]
  refine sumBelow_congr_real _ _ _ (fun i hi => ?_)
  rw [rides_by_steps C hpos i hi E]
  ring

/-- (d) THE CAVITY'S ENERGY, nothing supplied: where the budget has an arrangement,
`E = Σ_i fᵢ · Σ_k exp(−Σ_{j<k·fᵢ} β(E − j))` -/
theorem energy_steps (C : List ℕ) (hpos : ∀ f ∈ C, 1 ≤ f) (E : ℕ) (hE : 0 < Omega C E) :
    (E : ℝ) = sumBelow (fun i => (C.getD i 0 : ℝ)
          * sum (fun k => Real.exp (-(sumBelow (fun j => step C (E - j)) (k * C.getD i 0))))
            ((posRides (C.getD i 0) E).filter fun k => Nat.blt 0 (Omega C (E - k * C.getD i 0))))
          C.length := by
  have hE' : (Omega C E : ℝ) ≠ 0 := by exact_mod_cast hE.ne'
  have h := energy_by_steps C hpos E
  rw [mul_comm] at h
  exact mul_left_cancel₀ hE' h

end PlanckJoin
end Traditional
end InformationTheory

