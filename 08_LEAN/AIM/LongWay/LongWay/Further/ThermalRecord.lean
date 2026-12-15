-- EGPT — Electronic Graph Paper Theory
-- Copyright (C) 2026 Essam Abadir
-- Licensed under the DeSciX Community Source Code License (DCSL) v1.0.
-- See LICENSE and DeSciX_Community_License_v1.pdf in the repository root.
-- Provided WITHOUT ANY WARRANTY. See the DCSL for details.

module

public import LongWay.Fluid.ThermalTick

/-!
# The thermal join on every record

`ThermalTick.thermal_join_record` holds for every record with `M + 1` forward hops. The record
with no forward hop is the remaining case (`thermal_join_zero`): the budget is the string of
back hops, `1 · N = back + 0`; the loading rule reads `back = 0 ↔ N = 0`; Planck's count of the
records with no forward hop is `C(back + 0, 0) = 1`, the one record of all back hops; the board's
covariance line holds with the forward reading zero; and four opposite pairs are the pressure of
the record laid on an axis. Every record is one of the two cases, by the case split on
`numOnes p` (`thermal_join_every_record`).
No statement here uses `Classical.choice`.

A tick `t : List Hop` on an axis `a` is read as its own record on `a` (`axisRecord`: its hops on `a`
in order, forward read `true`), which carries the tick's drift on `a` (`drift_axisRecord`); so the
join holds on every tick and every axis with only the tick and the axis as data
(`thermal_join_tick`).

## Main statements
* `ThermalRecord.thermal_join_zero` — the join on the record with no forward hop.
* `ThermalRecord.thermal_join_every_record` — (L8), the join covers every record.
* `ThermalRecord.drift_axisRecord`, `thermal_join_tick` — the join on a tick, on every axis.
-/

@[expose] public section

namespace InformationTheory
namespace Physics
namespace ThermalRecord

open Records MassShell Stress ThermalTick
open TwoStages (allAddr)

/-- THE THERMAL JOIN ON THE RECORD WITH NO FORWARD HOP. -/
theorem thermal_join_zero (w : ℤ) (p : RandomWalkPath) (h0 : numOnes p = 0) :
    1 * (p.length : ℤ) = (backN p : ℤ) + 0
      ∧ (TickBudget.back p = (w - 1) * TickBudget.forward p ↔ 1 * (p.length : ℤ) = w * TickBudget.forward p)
      ∧ countWith 0 (allAddr p.length) = (backN p + 0).choose 0
      ∧ ((backN p + 0).choose 0 : ℤ) = 1
      ∧ (p.length : ℤ) * 0 - TickBudget.forward p * TickBudget.back p
          = -((p.length : ℤ) * TickBudget.forward p - TickBudget.forward p * TickBudget.forward p)
      ∧ 4 * TickBudget.pairs p = stress 0 0 (onAxis p) := by
  have fwd0 : TickBudget.forward p = 0 := by rw [TickBudget.forward_eq_numOnes, h0]; rfl
  have hl : (backN p : ℤ) = p.length := by
    have e := forward_add_back p
    rw [h0, Nat.zero_add] at e
    rw [e]
  refine ⟨?_, ?_, ?_, ?_, ?_, (pressure_on_axis p).symm⟩
  · rw [hl]; ring
  · rw [fwd0, back_eq, hl, Int.mul_zero, Int.mul_zero, Int.one_mul]
  · rw [records_choose, Nat.choose_zero_right, Nat.choose_zero_right]
  · rw [Nat.choose_zero_right]; rfl
  · rw [fwd0]; ring

/-- THE THERMAL JOIN COVERS EVERY RECORD: a record has no forward hop, or `M + 1` of them, and the
join holds in each case. -/
theorem thermal_join_every_record (w : ℤ) (p : RandomWalkPath) :
    (numOnes p = 0
      ∧ 1 * (p.length : ℤ) = (backN p : ℤ) + 0
      ∧ (TickBudget.back p = (w - 1) * TickBudget.forward p ↔ 1 * (p.length : ℤ) = w * TickBudget.forward p)
      ∧ countWith 0 (allAddr p.length) = (backN p + 0).choose 0
      ∧ ((backN p + 0).choose 0 : ℤ) = 1
      ∧ (p.length : ℤ) * 0 - TickBudget.forward p * TickBudget.back p
          = -((p.length : ℤ) * TickBudget.forward p - TickBudget.forward p * TickBudget.forward p)
      ∧ 4 * TickBudget.pairs p = stress 0 0 (onAxis p))
    ∨ (∃ M : ℕ, numOnes p = M + 1
      ∧ 1 * (p.length : ℤ) = (backN p : ℤ) + M + 1
      ∧ (TickBudget.back p = (w - 1) * TickBudget.forward p ↔ 1 * (p.length : ℤ) = w * TickBudget.forward p)
      ∧ ((backN p + M + 1).choose (M + 1) : ℤ) * TickBudget.forward p
          = ((backN p + M).choose M : ℤ) * (1 * (p.length : ℤ))
      ∧ (p.length : ℤ) * 0 - TickBudget.forward p * TickBudget.back p
          = -((p.length : ℤ) * TickBudget.forward p - TickBudget.forward p * TickBudget.forward p)
      ∧ 4 * TickBudget.pairs p = stress 0 0 (onAxis p)) := by
  cases h : numOnes p with
  | zero => exact Or.inl ⟨rfl, thermal_join_zero w p h⟩
  | succ M => exact Or.inr ⟨M, rfl, thermal_join_record w p M h⟩

/-! ## The join on a tick, on every axis -/

/-- the tick's own record on axis `a`: its hops on `a` in order, a forward hop read `true` -/
def axisRecord (a : Fin 3) : List Hop → RandomWalkPath
  | [] => []
  | h :: t => if h.1 = a then h.2 :: axisRecord a t else axisRecord a t

/-- the drift of a tick on `a` is the drift of its record on `a`: forward less back -/
theorem drift_axisRecord (a : Fin 3) : ∀ t : List Hop, drift a t = TickBudget.drift (axisRecord a t)
  | [] => rfl
  | (c, e) :: t => by
      rw [drift_cons, drift_axisRecord a t]
      show comp a (c, e) + TickBudget.drift (axisRecord a t)
        = TickBudget.drift (if c = a then e :: axisRecord a t else axisRecord a t)
      rcases Decidable.em (c = a) with hc | hc
      · rw [if_pos hc]
        subst hc
        have e1 : comp c (c, e) = if e then 1 else -1 := if_pos rfl
        rw [e1]
        cases e
        · change -1 + (TickBudget.forward (axisRecord c t) - TickBudget.back (axisRecord c t))
            = (0 + TickBudget.forward (axisRecord c t)) - (1 + TickBudget.back (axisRecord c t))
          ring
        · change 1 + (TickBudget.forward (axisRecord c t) - TickBudget.back (axisRecord c t))
            = (1 + TickBudget.forward (axisRecord c t)) - (0 + TickBudget.back (axisRecord c t))
          ring
      · rw [if_neg hc]
        have e0 : comp a (c, e) = 0 := if_neg hc
        rw [e0, Int.zero_add]

/-- THE THERMAL JOIN ON A TICK, ON EVERY AXIS. The only data are a tick `t` and an axis `a`. The
tick's own record on `a` (`axisRecord`) carries its drift on `a`, and on that record, at a budget of
one hop, the join holds for every spacing `w`: the rides are its forward hops and the boxes less
one its back hops, both computed (`thermal_join_every_record`). On the tick's own hop board on `a`
at a budget of one hop, the covariance of quanta with modes is minus the pressure `stress a a t`. -/
theorem thermal_join_tick (a : Fin 3) (t : List Hop) :
    drift a t = TickBudget.drift (axisRecord a t)
    ∧ Conservation.units (TwoReadings.board (comp a) t)
          * Conservation.quantaModes 1 (TwoReadings.board (comp a) t)
        - drift a t * Conservation.modes 1 (TwoReadings.board (comp a) t)
      = -stress a a t
    ∧ ∀ w : ℤ,
      (numOnes (axisRecord a t) = 0
        ∧ 1 * ((axisRecord a t).length : ℤ) = (backN (axisRecord a t) : ℤ) + 0
        ∧ (TickBudget.back (axisRecord a t) = (w - 1) * TickBudget.forward (axisRecord a t)
            ↔ 1 * ((axisRecord a t).length : ℤ) = w * TickBudget.forward (axisRecord a t))
        ∧ countWith 0 (allAddr (axisRecord a t).length) = (backN (axisRecord a t) + 0).choose 0
        ∧ ((backN (axisRecord a t) + 0).choose 0 : ℤ) = 1
        ∧ ((axisRecord a t).length : ℤ) * 0
              - TickBudget.forward (axisRecord a t) * TickBudget.back (axisRecord a t)
            = -(((axisRecord a t).length : ℤ) * TickBudget.forward (axisRecord a t)
              - TickBudget.forward (axisRecord a t) * TickBudget.forward (axisRecord a t))
        ∧ 4 * TickBudget.pairs (axisRecord a t) = stress 0 0 (onAxis (axisRecord a t)))
      ∨ (∃ M : ℕ, numOnes (axisRecord a t) = M + 1
        ∧ 1 * ((axisRecord a t).length : ℤ) = (backN (axisRecord a t) : ℤ) + M + 1
        ∧ (TickBudget.back (axisRecord a t) = (w - 1) * TickBudget.forward (axisRecord a t)
            ↔ 1 * ((axisRecord a t).length : ℤ) = w * TickBudget.forward (axisRecord a t))
        ∧ ((backN (axisRecord a t) + M + 1).choose (M + 1) : ℤ) * TickBudget.forward (axisRecord a t)
            = ((backN (axisRecord a t) + M).choose M : ℤ) * (1 * ((axisRecord a t).length : ℤ))
        ∧ ((axisRecord a t).length : ℤ) * 0
              - TickBudget.forward (axisRecord a t) * TickBudget.back (axisRecord a t)
            = -(((axisRecord a t).length : ℤ) * TickBudget.forward (axisRecord a t)
              - TickBudget.forward (axisRecord a t) * TickBudget.forward (axisRecord a t))
        ∧ 4 * TickBudget.pairs (axisRecord a t) = stress 0 0 (onAxis (axisRecord a t))) :=
  ⟨drift_axisRecord a t,
    by rw [stress_diag]; exact Conservation.covariance_is_minus_variance 1 (TwoReadings.board (comp a) t),
    fun w => thermal_join_every_record w (axisRecord a t)⟩

end ThermalRecord
end Physics
end InformationTheory
