-- EGPT — Electronic Graph Paper Theory
-- Copyright (C) 2026 Essam Abadir
-- Licensed under the DeSciX Community Source Code License (DCSL) v1.0.
-- See LICENSE and DeSciX_Community_License_v1.pdf in the repository root.
-- Provided WITHOUT ANY WARRANTY. See the DCSL for details.

module

public import InformationTheory.Basic
public import LongWay.RH.Conservation
public import Mathlib.Tactic.Ring
public import Mathlib.Tactic.NormNum

/-!
# One tick on one axis: the hops of a path of the source, as a board

The grid's rule is one occupant to a channel (a cell over one tick), with one unit step to a
tick, so a body of `N` occupants makes exactly `N` hops in a tick. On one axis a hop is forward or back: one flip of
the source. A tick is therefore a `RandomWalkPath`.

Each hop is read as a box of the any-cost board (`Conservation`): weight one unit, the forward
reading `1` on a forward hop and `0` on a back hop, at a budget of one hop. The back reading is
what the budget leaves. The conservation theorem then says forward + back = the hops, and the
covariance theorem says the opposite pairs are the spread of the forward reading.
No statement here uses `Classical.choice`.

## Main statements
* `TickBudget.tick_conservation` — forward hops + back hops = the hops of the tick.
* `TickBudget.pairs_are_the_spread` — forward × back = `N² ×` variance of the forward reading:
  `Conservation.covariance_is_minus_variance` at a budget of one hop.
* `TickBudget.budget_sq` — hops² = drift² + 4 × opposite pairs.
* `TickBudget.drift_eq_position` — the drift is the path's position, `calcParticlePosition 0`.
-/

@[expose] public section

namespace InformationTheory
namespace Physics
namespace TickBudget

open Conservation

/-- a hop as a box of the board: one unit; forward reading `1`, back reading `0` -/
def box (b : Bool) : ℤ × ℤ := (1, if b then 1 else 0)

/-- the tick's hops as a board -/
def hops (p : RandomWalkPath) : List (ℤ × ℤ) := p.map box

/-- the hops forward -/
def forward : RandomWalkPath → ℤ
  | [] => 0
  | b :: p => (if b then 1 else 0) + forward p

/-- the hops back -/
def back : RandomWalkPath → ℤ
  | [] => 0
  | b :: p => (if b then 0 else 1) + back p

/-- the drift: forward less back -/
def drift (p : RandomWalkPath) : ℤ := forward p - back p

/-- the opposite pairs: one forward hop with one back hop -/
def pairs (p : RandomWalkPath) : ℤ := forward p * back p

theorem units_hops : ∀ p : RandomWalkPath, units (hops p) = (p.length : ℤ)
  | [] => rfl
  | b :: p => by
      have ih := units_hops p
      simp only [hops, List.map_cons, units, box, List.length_cons] at ih ⊢
      rw [ih]; push_cast; ring

theorem quanta_hops : ∀ p : RandomWalkPath, quanta (hops p) = forward p
  | [] => rfl
  | b :: p => by
      have ih := quanta_hops p
      simp only [hops, List.map_cons, quanta, box, forward] at ih ⊢
      rw [ih]; ring

/-- the reading is `1` or `0`, so its square is itself -/
theorem quantaSq_hops : ∀ p : RandomWalkPath, quantaSq (hops p) = forward p
  | [] => rfl
  | b :: p => by
      have ih := quantaSq_hops p
      simp only [hops, List.map_cons, quantaSq, box, forward] at ih ⊢
      rw [ih]; cases b <;> simp

/-- at a budget of one hop, the back reading is what the budget leaves -/
theorem modes_hops : ∀ p : RandomWalkPath, modes 1 (hops p) = back p
  | [] => rfl
  | b :: p => by
      have ih := modes_hops p
      simp only [hops, List.map_cons, modes, box, back] at ih ⊢
      rw [ih]; cases b <;> simp

/-- no hop is both forward and back -/
theorem quantaModes_hops : ∀ p : RandomWalkPath, quantaModes 1 (hops p) = 0
  | [] => rfl
  | b :: p => by
      have ih := quantaModes_hops p
      simp only [hops, List.map_cons, quantaModes, box] at ih ⊢
      rw [ih]; cases b <;> simp

/-- Conservation on the tick: forward + back = the hops. -/
theorem tick_conservation (p : RandomWalkPath) : forward p + back p = (p.length : ℤ) := by
  have h := conservation (1 : ℤ) (hops p)
  rw [quanta_hops, modes_hops, units_hops] at h
  rw [h]; ring

/-- The opposite pairs are the spread of the forward reading: the covariance theorem of the
board at a budget of one hop. -/
theorem pairs_are_the_spread (p : RandomWalkPath) :
    pairs p = (p.length : ℤ) * forward p - forward p * forward p := by
  have h := covariance_is_minus_variance (1 : ℤ) (hops p)
  rw [quantaModes_hops, quanta_hops, modes_hops, units_hops, quantaSq_hops] at h
  have h2 : -(forward p * back p) = -((p.length : ℤ) * forward p - forward p * forward p) := by
    rw [← h]; ring
  exact neg_injective h2

/-- Hops² = drift² + 4 × opposite pairs. -/
theorem budget_sq (p : RandomWalkPath) :
    (p.length : ℤ) * p.length - drift p * drift p = 4 * pairs p := by
  unfold drift pairs
  rw [← tick_conservation p]; ring

/-- Hops² − drift² = 4 × (`N² ×` variance of the forward reading). -/
theorem within_is_four_spreads (p : RandomWalkPath) :
    (p.length : ℤ) * p.length - drift p * drift p
      = 4 * ((p.length : ℤ) * forward p - forward p * forward p) := by
  rw [budget_sq, pairs_are_the_spread]

/-- the forward hops are the path's count of `true` -/
theorem forward_eq_numOnes : ∀ p : RandomWalkPath, forward p = (numOnes p : ℤ)
  | [] => rfl
  | b :: p => by
      have ih := forward_eq_numOnes p
      cases b
      · simp only [forward, numOnes] at ih ⊢
        rw [ih]; simp
      · simp only [forward, numOnes] at ih ⊢
        rw [ih]; simp; ring

/-- The drift is the position the path walks to from the origin. -/
theorem drift_eq_position (p : RandomWalkPath) : drift p = calcParticlePosition 0 p := by
  have hc := tick_conservation p
  have hf := forward_eq_numOnes p
  have hle : numOnes p ≤ p.length := List.count_le_length
  have hb : back p = ((p.length - numOnes p : ℕ) : ℤ) := by
    rw [Nat.cast_sub hle, ← hf, ← hc]; ring
  unfold drift
  rw [hb, hf]
  simp [calcParticlePosition]

end TickBudget
end Physics
end InformationTheory
