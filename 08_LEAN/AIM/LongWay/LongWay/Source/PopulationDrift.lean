-- EGPT — Electronic Graph Paper Theory
-- Copyright (C) 2026 Essam Abadir
-- Licensed under the DeSciX Community Source Code License (DCSL) v1.0.
-- See LICENSE and DeSciX_Community_License_v1.pdf in the repository root.
-- Provided WITHOUT ANY WARRANTY. See the DCSL for details.

module

public import LongWay.Source.SourceStation
public import LongWay.Source.RateStream

/-!
# The vanishing property, on the whole population, at every budget

The population is every record of a budget of `t` flips, each once (`TwoStages.allAddr t`, the
`2^t` units one level up from the source's station). A record's DRIFT is what it holds less what it
leaves; a record is at the centre exactly when its drift is zero.

* `population_drift_sq`: over the whole population, the drift squared sums to `t × 2^t`: the
  budget's flips times the number of records. An identity at every budget; nothing is estimated
  and no limit is taken. Read per record, the mean square drift is the budget `t`; read as a share
  of the budget, the mean square offset from the half is one over the budget.
* `population_drift_sq_flips`: the same with one flip as the unit: the budget's `t` flips are the
  logarithm, base two, of its `2^t` records, so the drift squared over the population is the
  logarithm of the number of records times the number of records. The spread of the population IS
  the budget's information.
* `population_drift`: over the whole population the drifts cancel: what is held in all equals what
  is left in all.
* `IIDParticleSource.population_drift_sq`: the same, on an instance's own records.

No statement here uses `Classical.choice`.
-/

@[expose] public section

namespace InformationTheory

open Physics.TickBudget TwoStages TwoReadings

theorem drift_cons_true (p : RandomWalkPath) : drift (true :: p) = drift p + 1 := by
  show ((1 : ℤ) + forward p) - ((0 : ℤ) + back p) = (forward p - back p) + 1
  omega

theorem drift_cons_false (p : RandomWalkPath) : drift (false :: p) = drift p - 1 := by
  show ((0 : ℤ) + forward p) - ((1 : ℤ) + back p) = (forward p - back p) - 1
  omega

/-- one more flip on every record: the two branches' drifts squared are twice the drifts squared,
plus two for each record; the cross terms cancel between the branches -/
theorem branch_drift_sq : ∀ L : List RandomWalkPath,
    sum (fun p => drift (true :: p) * drift (true :: p)) L
        + sum (fun p => drift (false :: p) * drift (false :: p)) L
      = 2 * sum (fun p => drift p * drift p) L + 2 * (L.length : ℤ)
  | [] => rfl
  | p :: L => by
    have ih := branch_drift_sq L
    show (drift (true :: p) * drift (true :: p)
          + sum (fun p => drift (true :: p) * drift (true :: p)) L)
        + (drift (false :: p) * drift (false :: p)
          + sum (fun p => drift (false :: p) * drift (false :: p)) L)
      = 2 * (drift p * drift p + sum (fun p => drift p * drift p) L)
        + 2 * ((L.length + 1 : ℕ) : ℤ)
    rw [drift_cons_true, drift_cons_false]
    have e1 : (drift p + 1) * (drift p + 1) = drift p * drift p + 2 * drift p + 1 := by
      rw [Int.add_mul, Int.mul_add, Int.mul_one, Int.one_mul]; omega
    have e2 : (drift p - 1) * (drift p - 1) = drift p * drift p - 2 * drift p + 1 := by
      rw [Int.sub_mul, Int.mul_sub, Int.mul_one, Int.one_mul]; omega
    rw [e1, e2]
    omega

/-- one more flip on every record: the two branches' drifts are twice the drifts -/
theorem branch_drift : ∀ L : List RandomWalkPath,
    sum (fun p => drift (true :: p)) L + sum (fun p => drift (false :: p)) L
      = 2 * sum (fun p => drift p) L
  | [] => rfl
  | p :: L => by
    have ih := branch_drift L
    show (drift (true :: p) + sum (fun p => drift (true :: p)) L)
        + (drift (false :: p) + sum (fun p => drift (false :: p)) L)
      = 2 * (drift p + sum (fun p => drift p) L)
    rw [drift_cons_true, drift_cons_false]
    omega

/-- **THE DRIFTS CANCEL OVER THE WHOLE POPULATION**: over every record of a budget, what is held in
all equals what is left in all -/
theorem population_drift : ∀ t : ℕ, sum (fun p => drift p) (allAddr t) = 0
  | 0 => rfl
  | t + 1 => by
    have ih := population_drift t
    have hb := branch_drift (allAddr t)
    show sum (fun p => drift p)
      ((allAddr t).map (List.cons true) ++ (allAddr t).map (List.cons false)) = 0
    rw [sum_append, sum_map, sum_map]
    omega

/-- **THE VANISHING PROPERTY, EXACTLY**: over every record of a budget of `t` flips, the drift
squared sums to the budget's flips times the number of records -/
theorem population_drift_sq : ∀ t : ℕ,
    sum (fun p => drift p * drift p) (allAddr t) = (t : ℤ) * 2 ^ t
  | 0 => rfl
  | t + 1 => by
    have ih := population_drift_sq t
    have hb := branch_drift_sq (allAddr t)
    have hl : ((allAddr t).length : ℤ) = 2 ^ t := by
      rw [allAddr_length]; push_cast; rfl
    show sum (fun p => drift p * drift p)
      ((allAddr t).map (List.cons true) ++ (allAddr t).map (List.cons false)) = _
    rw [sum_append, sum_map, sum_map, hb, ih, hl]
    have hc : ((t + 1 : ℕ) : ℤ) = (t : ℤ) + 1 := by omega
    have e : ((t : ℤ) + 1) * (2 ^ t * 2) = (t : ℤ) * 2 ^ t * 2 + 2 ^ t * 2 := by
      rw [Int.add_mul, Int.one_mul, Int.mul_assoc]
    rw [hc, pow_succ, e]
    omega

/-- in the unit of one flip, the logarithm of `2^t` records is the `t` flips of the budget -/
theorem log2_two_pow' (t : ℕ) : Nat.log2 (2 ^ t) = t := by
  have hpos : 0 < 2 ^ t := Nat.pow_pos (by decide)
  have h0 : 2 ^ t ≠ 0 := Nat.ne_of_gt hpos
  have hlt : 2 ^ t < 2 ^ (t + 1) := by rw [Nat.pow_succ]; omega
  exact Nat.le_antisymm (Nat.le_of_lt_succ ((Nat.log2_lt h0).mpr hlt))
    ((Nat.le_log2 h0).mpr (Nat.le_refl _))

/-- **THE SPREAD IS THE BUDGET'S INFORMATION, IN FLIPS**: with one flip as the unit, the drift
squared over the whole population is the logarithm (base two) of the number of records, times the
number of records. The additive count `t` of the budget's flips is the logarithm of the product
count `2^t` of its records; the mean square drift of the population is that logarithm -/
theorem population_drift_sq_flips (t : ℕ) :
    sum (fun p => drift p * drift p) (allAddr t)
      = (Nat.log2 (allAddr t).length : ℤ) * ((allAddr t).length : ℤ) := by
  rw [allAddr_length, log2_two_pow', population_drift_sq]
  push_cast
  rfl

/-- the same on an instance: over the source's own records at its budget -/
theorem IIDParticleSource.population_drift_sq (α : Type) (t : ℕ) [IIDParticleSource α t] :
    sum (fun p => drift p * drift p) (IIDParticleSource.station α t).lift.window
      = (t : ℤ) * 2 ^ t := by
  have h : (IIDParticleSource.station α t).lift.window = allAddr t := by
    show allAddr (List.range t).length = allAddr t
    rw [List.length_range]
  rw [h]
  exact InformationTheory.population_drift_sq t

end InformationTheory
