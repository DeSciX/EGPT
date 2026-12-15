-- EGPT — Electronic Graph Paper Theory
-- Copyright (C) 2026 Essam Abadir
-- Licensed under the DeSciX Community Source Code License (DCSL) v1.0.
-- See LICENSE and DeSciX_Community_License_v1.pdf in the repository root.
-- Provided WITHOUT ANY WARRANTY. See the DCSL for details.

module

public import LongWay.Fluid.ThermalJoin
public import LongWay.RH.BoardCovariance
public import LongWay.Common.Records

/-!
# The thermal join on the tick: rides and boxes are the forward and back hops

A tick on one axis is a record of `N` hops, each forward or back (`RandomWalkPath`). The
records of `N` hops are the source's listing (`TwoStages.allAddr`), and those with `f` forward hops
are counted (`Records.countWith`). Their count is `C(N, f)` (`Records.records_choose`); this is the
weight of box `f` of the board (`board_weights`, `Conservation.board`).

It is Planck's count of arrangements with rides = the forward hops and boxes − 1 = the back hops:
`TickBudget.tick_conservation` gives forward + back = `N` with nothing assumed, so the count of
the records sharing a record's forward hops is `C(back + forward, forward)` (`records_planck`).
Planck's step is the passage from `f` to `f + 1` forward hops with the back hops kept
(`planck_step_records`).

THE JOIN ON THE TICK. On the tick's hop board at a budget of one hop (`TickBudget.hops`) the
quanta are the forward hops and the modes the back hops (`TickBudget.quanta_hops`,
`modes_hops`), so the two hypotheses of `ThermalJoin.thermal_join` are discharged: for every
record with `M + 1` forward hops (`thermal_join_record`), and for every record that opens with a
forward hop with no hypothesis at all (`thermal_join_on_tick`). The board's covariance is minus
the opposite pairs, and four opposite pairs are the pressure of the record laid on an axis
(`pressure_on_axis`).
No statement here uses `Classical.choice`.

## Main statements
* `ThermalTick.board_weights` — the records with `f` forward hops (`Records.records_choose`) are the
  board's boxes.
* `ThermalTick.records_planck` — Planck's count, rides = forward, boxes − 1 = back.
* `ThermalTick.planck_step_records` — Planck's step from `f` to `f + 1` forward hops.
* `ThermalTick.pressure_on_axis` — `stress 0 0 = 4 ×` the opposite pairs.
* `ThermalTick.thermal_join_record`, `thermal_join_on_tick` — the join, hypotheses discharged.
-/

@[expose] public section

namespace InformationTheory
namespace Physics
namespace ThermalTick

open Records MassShell Stress
open TwoStages (allAddr)

/-! ## The records of a tick, counted -/

/-- the back hops of a record -/
def backN (p : RandomWalkPath) : ℕ := p.count false

/-- The records are the board's boxes: the weight of box `k` of `Conservation.board` is the count
of the records of `t` hops with `k` forward hops. -/
theorem board_weights {R : Type} [CommRing R] (c : PNat → R) (t : ℕ) :
    (InformationTheory.Conservation.board c t).map Prod.fst
      = (List.finRange (t + 1)).map (fun k => ((countWith k.1 (allAddr t) : ℕ) : R)) := by
  rw [InformationTheory.Conservation.board, List.map_map]
  exact List.map_congr_left (fun k _ => by simp only [Function.comp_apply, records_choose])

/-! ## Planck's count is the count of records -/

theorem backN_true (p : RandomWalkPath) : backN (true :: p) = backN p := by
  simp [backN]

theorem backN_false (p : RandomWalkPath) : backN (false :: p) = backN p + 1 := by
  simp [backN]

theorem back_eq : ∀ p : RandomWalkPath, TickBudget.back p = (backN p : ℤ)
  | [] => rfl
  | false :: p => by
      change 1 + TickBudget.back p = _
      rw [back_eq p, backN_false]; push_cast; ring
  | true :: p => by
      change 0 + TickBudget.back p = _
      rw [back_eq p, backN_true, Int.zero_add]

/-- forward + back = the hops, in whole numbers, from `TickBudget.tick_conservation` -/
theorem forward_add_back (p : RandomWalkPath) : numOnes p + backN p = p.length := by
  have hc := TickBudget.tick_conservation p
  rw [TickBudget.forward_eq_numOnes, back_eq] at hc
  exact_mod_cast hc

/-- PLANCK'S COUNT IS THE COUNT OF RECORDS. The records of a tick's length sharing a record's
forward hops number `C(N' + M, M)`, Planck's count of arrangements with `M` = the forward hops
(rides) and `N'` = the back hops (boxes − 1). -/
theorem records_planck (p : RandomWalkPath) :
    countWith (numOnes p) (allAddr p.length) = (backN p + numOnes p).choose (numOnes p) := by
  rw [records_choose, ← forward_add_back p, Nat.add_comm (numOnes p)]

/-- PLANCK'S STEP ON THE RECORDS. From `f` to `f + 1` forward hops, the back hops `g` kept:
`count(f + 1) · (f + 1) = count(f) · (g + f + 1)`. -/
theorem planck_step_records (g f : ℕ) :
    countWith (f + 1) (allAddr (g + f + 1)) * (f + 1) = countWith f (allAddr (g + f)) * (g + f + 1) := by
  rw [records_choose, records_choose]; exact ThermalJoin.planck_step g f

/-! ## The pressure of a record laid on an axis -/

theorem comp_sq_axis (b : Bool) : comp 0 ((0 : Fin 3), b) * comp 0 ((0 : Fin 3), b) = 1 := by
  revert b; decide

theorem steps_onAxis : ∀ p : RandomWalkPath, steps 0 (onAxis p) = (p.length : ℤ)
  | [] => rfl
  | b :: p => by
      have ih := steps_onAxis p
      change 1 * comp 0 ((0 : Fin 3), b) * comp 0 ((0 : Fin 3), b) + steps 0 (onAxis p)
        = ((b :: p).length : ℤ)
      rw [ih, mul_assoc, comp_sq_axis b, one_mul, List.length_cons]; push_cast; ring

/-- The pressure of a record laid on an axis is four times its opposite pairs. -/
theorem pressure_on_axis (p : RandomWalkPath) : stress 0 0 (onAxis p) = 4 * TickBudget.pairs p := by
  rw [stress_diag]
  change Conservation.units (TwoReadings.board (comp 0) (onAxis p)) * steps 0 (onAxis p)
    - drift 0 (onAxis p) * drift 0 (onAxis p) = _
  rw [units_axisBoard, steps_onAxis, drift_onAxis_zero, ← TickBudget.budget_sq, onAxis, List.length_map]

/-! ## The join on the tick, its hypotheses discharged -/

open Conservation in
/-- THE THERMAL JOIN ON A RECORD. On the tick's hop board at a budget of one hop, for every record
with `M + 1` forward hops: the budget is the string of back hops and forward hops,
`1 · N = back + M + 1`; the loading rule with spacing `w` is a reading of it; Planck's step
multiplies the count by the budget over the forward hops; the board's covariance is minus the
spread of the forward reading, minus the opposite pairs; and four opposite pairs are the pressure
of the record laid on an axis. -/
theorem thermal_join_record (w : ℤ) (p : RandomWalkPath) (M : ℕ) (hf : numOnes p = M + 1) :
    1 * (p.length : ℤ) = (backN p : ℤ) + M + 1
      ∧ (TickBudget.back p = (w - 1) * TickBudget.forward p ↔ 1 * (p.length : ℤ) = w * TickBudget.forward p)
      ∧ ((backN p + M + 1).choose (M + 1) : ℤ) * TickBudget.forward p
          = ((backN p + M).choose M : ℤ) * (1 * (p.length : ℤ))
      ∧ (p.length : ℤ) * 0 - TickBudget.forward p * TickBudget.back p
          = -((p.length : ℤ) * TickBudget.forward p - TickBudget.forward p * TickBudget.forward p)
      ∧ 4 * TickBudget.pairs p = stress 0 0 (onAxis p) := by
  have rides : quanta (TickBudget.hops p) = (M : ℤ) + 1 := by
    rw [TickBudget.quanta_hops, TickBudget.forward_eq_numOnes, hf]; push_cast; ring
  have boxes : modes 1 (TickBudget.hops p) = (backN p : ℤ) := by
    rw [TickBudget.modes_hops, back_eq]
  have h := ThermalJoin.thermal_join 1 w (TickBudget.hops p) (backN p) M rides boxes
  rw [TickBudget.units_hops, TickBudget.quanta_hops, TickBudget.modes_hops,
    TickBudget.quantaModes_hops, TickBudget.quantaSq_hops] at h
  exact ⟨h.1, h.2.1, h.2.2.1, h.2.2.2, (pressure_on_axis p).symm⟩

/-- THE THERMAL JOIN ON THE TICK, NOTHING ASSUMED: every record that opens with a forward hop. -/
theorem thermal_join_on_tick (w : ℤ) (p : RandomWalkPath) :
    1 * ((true :: p).length : ℤ) = (backN (true :: p) : ℤ) + numOnes p + 1
      ∧ (TickBudget.back (true :: p) = (w - 1) * TickBudget.forward (true :: p)
          ↔ 1 * ((true :: p).length : ℤ) = w * TickBudget.forward (true :: p))
      ∧ ((backN (true :: p) + numOnes p + 1).choose (numOnes p + 1) : ℤ) * TickBudget.forward (true :: p)
          = ((backN (true :: p) + numOnes p).choose (numOnes p) : ℤ) * (1 * ((true :: p).length : ℤ))
      ∧ ((true :: p).length : ℤ) * 0 - TickBudget.forward (true :: p) * TickBudget.back (true :: p)
          = -(((true :: p).length : ℤ) * TickBudget.forward (true :: p)
              - TickBudget.forward (true :: p) * TickBudget.forward (true :: p))
      ∧ 4 * TickBudget.pairs (true :: p) = stress 0 0 (onAxis (true :: p)) :=
  thermal_join_record w (true :: p) (numOnes p) (numOnes_true p)

end ThermalTick
end Physics
end InformationTheory
