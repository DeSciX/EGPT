-- EGPT — Electronic Graph Paper Theory
-- Copyright (C) 2026 Essam Abadir
-- Licensed under the DeSciX Community Source Code License (DCSL) v1.0.
-- See LICENSE and DeSciX_Community_License_v1.pdf in the repository root.
-- Provided WITHOUT ANY WARRANTY. See the DCSL for details.

module

public import LongWay.Emc2.TickBudget
public import LongWay.Common.TwoReadings
public import Mathlib.Algebra.Ring.Int.Defs
public import Mathlib.Data.Int.Cast.Lemmas

/-!
# One tick on three axes: the budget of hops, its two parts, and the units

A hop is one unit step on one of three axes, forward or back: `Hop = Fin 3 × Bool`. A tick is
the list of the body's hops, one to an occupant. On each axis the hops are a board of
`Conservation` (weight one unit, reading `+1`, `−1`, or `0` when the hop is on another axis).

The second rule of the grid, one unit step to a tick, is `one_step_a_tick`: the squared
readings, added over the three axes, are the hops themselves. From it the budget of hops
parts in two with nothing left over: `hops² = |drift|² + within`, where `within` is `N²` times
the spread of the hops. With the units on, that is `E² − C²·|P|² = μ²·C²·within`.
No statement here uses `Classical.choice`.

## Main statements
* `MassShell.one_step_a_tick` — the hops on the three axes add to the hops of the tick.
* `MassShell.within_eq` — `within = N² − |D|²`.
* `MassShell.within_is_minus_covariance` — `within` is minus `N² ×` the covariance of the hop's
  reading with what any budget leaves, added over the axes.
* `MassShell.within_append` — grouping: the whole's `within` is the parts' plus the cross term.
* `MassShell.within_flatten` — the same for a list of bodies: every unordered pair once.
* `MassShell.within_on_axis` — a tick on one axis: `within = 4 ×` opposite pairs.
* `MassShell.energy_unit` — the unit of energy is the speed times the unit of momentum.
* `MassShell.mass_shell` — `E² − C²·|P|² = μ²·C²·within`.
-/

@[expose] public section

namespace InformationTheory
namespace Physics
namespace MassShell

open Conservation

/-- a hop: an axis and a sense (forward `true`, back `false`) -/
abbrev Hop := Fin 3 × Bool

/-- the hop's reading on axis `a`: `+1` forward, `−1` back, `0` on another axis -/
def comp (a : Fin 3) (h : Hop) : ℤ := if h.1 = a then (if h.2 then 1 else -1) else 0

/-- the drift on axis `a` (the tick's hops read on axis `a` are the board `TwoReadings.board (comp a)`) -/
def drift (a : Fin 3) (t : List Hop) : ℤ := quanta (TwoReadings.board (comp a) t)

/-- the hops on axis `a` -/
def steps (a : Fin 3) (t : List Hop) : ℤ := quantaSq (TwoReadings.board (comp a) t)

/-- `N² ×` the spread of the hops on axis `a` -/
def spread (a : Fin 3) (t : List Hop) : ℤ :=
  units (TwoReadings.board (comp a) t) * quantaSq (TwoReadings.board (comp a) t)
    - quanta (TwoReadings.board (comp a) t) * quanta (TwoReadings.board (comp a) t)

/-- the part of the budget that stays inside the body: `N² ×` the spread, over the three axes -/
def within (t : List Hop) : ℤ := spread 0 t + spread 1 t + spread 2 t

/-- the drift squared, over the three axes -/
def driftSq (t : List Hop) : ℤ := drift 0 t * drift 0 t + drift 1 t * drift 1 t + drift 2 t * drift 2 t

/-- the units of the axis board `TwoReadings.board (comp a) t` are the hops of the tick -/
theorem units_axisBoard (a : Fin 3) :
    ∀ t : List Hop, units (TwoReadings.board (comp a) t) = (t.length : ℤ)
  | [] => rfl
  | h :: t => by
      have ih := units_axisBoard a t
      simp only [TwoReadings.board, List.map_cons, units, List.length_cons] at ih ⊢
      rw [ih]; push_cast; ring

theorem comp_sq_sum (h : Hop) :
    comp 0 h * comp 0 h + comp 1 h * comp 1 h + comp 2 h * comp 2 h = 1 := by
  obtain ⟨a, b⟩ := h
  revert a b; decide

/-- One unit step to a tick: the hops on the three axes are the hops of the tick. -/
theorem one_step_a_tick : ∀ t : List Hop, steps 0 t + steps 1 t + steps 2 t = (t.length : ℤ)
  | [] => rfl
  | h :: t => by
      have ih := one_step_a_tick t
      have hc := comp_sq_sum h
      simp only [steps, TwoReadings.board, List.map_cons, quantaSq, List.length_cons, one_mul] at ih hc ⊢
      push_cast
      rw [← ih, ← hc]; ring

/-- The budget parts in two: `within = N² − |D|²`. -/
theorem within_eq (t : List Hop) :
    within t = (t.length : ℤ) * t.length - driftSq t := by
  have h := one_step_a_tick t
  simp only [steps] at h
  simp only [within, spread, driftSq, drift, units_axisBoard]
  rw [← h]; ring

/-- `within` is minus `N² ×` the covariance of the hop's reading with what the budget leaves,
for any budget `B`, added over the axes: the covariance theorem of the board. -/
theorem within_is_minus_covariance (B : ℤ) (t : List Hop) :
    within t
      = -((units (TwoReadings.board (comp 0) t) * quantaModes B (TwoReadings.board (comp 0) t)
            - quanta (TwoReadings.board (comp 0) t) * modes B (TwoReadings.board (comp 0) t))
          + (units (TwoReadings.board (comp 1) t) * quantaModes B (TwoReadings.board (comp 1) t)
            - quanta (TwoReadings.board (comp 1) t) * modes B (TwoReadings.board (comp 1) t))
          + (units (TwoReadings.board (comp 2) t) * quantaModes B (TwoReadings.board (comp 2) t)
            - quanta (TwoReadings.board (comp 2) t) * modes B (TwoReadings.board (comp 2) t))) := by
  rw [covariance_is_minus_variance B (TwoReadings.board (comp 0) t),
    covariance_is_minus_variance B (TwoReadings.board (comp 1) t),
    covariance_is_minus_variance B (TwoReadings.board (comp 2) t)]
  simp only [within, spread]; ring

theorem drift_append (a : Fin 3) : ∀ t u : List Hop, drift a (t ++ u) = drift a t + drift a u
  | [], u => by simp [drift, TwoReadings.board, quanta]
  | h :: t, u => by
      have ih := drift_append a t u
      simp only [drift, TwoReadings.board, List.map_cons, List.cons_append, quanta] at ih ⊢
      rw [ih]; ring

/-- Grouping. A body made of two bodies: its `within` is the two parts' `within` plus twice
(the product of their hops less the product of their drifts). The same at every level. -/
theorem within_append (t u : List Hop) :
    within (t ++ u) = within t + within u
      + 2 * ((t.length : ℤ) * u.length
          - (drift 0 t * drift 0 u + drift 1 t * drift 1 u + drift 2 t * drift 2 u)) := by
  rw [within_eq, within_eq, within_eq]
  simp only [driftSq, drift_append, List.length_append]
  push_cast; ring

/-- the cross term of two bodies: the product of their hops less the dot product of their drifts -/
def pair (t u : List Hop) : ℤ :=
  (t.length : ℤ) * u.length
    - (drift 0 t * drift 0 u + drift 1 t * drift 1 u + drift 2 t * drift 2 u)

/-- the cross term of one body against each body of a list -/
def cross (t : List Hop) : List (List Hop) → ℤ
  | [] => 0
  | u :: us => pair t u + cross t us

/-- the cross terms of all unordered pairs of bodies in a list -/
def pairs : List (List Hop) → ℤ
  | [] => 0
  | t :: ts => cross t ts + pairs ts

/-- the parts' `within`, added over the list -/
def withinSum : List (List Hop) → ℤ
  | [] => 0
  | t :: ts => within t + withinSum ts

theorem within_nil : within ([] : List Hop) = 0 := by
  rw [within_eq]; simp [driftSq, drift, TwoReadings.board, quanta]

/-- one body against a list of bodies is that body against the list's flattened body -/
theorem cross_eq_pair_flatten (t : List Hop) : ∀ us : List (List Hop),
    cross t us = pair t us.flatten
  | [] => by simp [cross, pair, drift, TwoReadings.board, quanta]
  | u :: us => by
      have ih := cross_eq_pair_flatten t us
      simp only [cross, List.flatten_cons, ih, pair, drift_append, List.length_append]
      push_cast; ring

/-- The hierarchy. A body made of a list of bodies has, as its `within`, the parts' `within`
plus twice the cross terms of every unordered pair of parts. -/
theorem within_flatten : ∀ bodies : List (List Hop),
    within bodies.flatten = withinSum bodies + 2 * pairs bodies
  | [] => by simp [withinSum, pairs, within_nil]
  | t :: ts => by
      have ih := within_flatten ts
      rw [List.flatten_cons, within_append, ih]
      simp only [withinSum, pairs, cross_eq_pair_flatten, pair]; ring

/-- a path of the source laid on axis 0 -/
def onAxis (p : RandomWalkPath) : List Hop := p.map (fun b => ((0 : Fin 3), b))

theorem drift_cons (a : Fin 3) (h : Hop) (t : List Hop) : drift a (h :: t) = comp a h + drift a t := by
  simp only [drift, TwoReadings.board, List.map_cons, quanta]; ring

theorem drift_onAxis_zero : ∀ p : RandomWalkPath, drift 0 (onAxis p) = TickBudget.drift p
  | [] => by simp [drift, onAxis, TwoReadings.board, quanta, TickBudget.drift, TickBudget.forward, TickBudget.back]
  | b :: p => by
      have ih := drift_onAxis_zero p
      change drift 0 (((0 : Fin 3), b) :: onAxis p) = TickBudget.drift (b :: p)
      rw [drift_cons, ih]
      cases b <;> simp [comp, TickBudget.drift, TickBudget.forward, TickBudget.back] <;> ring

theorem drift_onAxis_other (a : Fin 3) (ha : (0 : Fin 3) ≠ a) :
    ∀ p : RandomWalkPath, drift a (onAxis p) = 0
  | [] => by simp [drift, onAxis, TwoReadings.board, quanta]
  | b :: p => by
      have ih := drift_onAxis_other a ha p
      change drift a (((0 : Fin 3), b) :: onAxis p) = 0
      rw [drift_cons, ih]; simp [comp, ha]

/-- A tick on one axis: `within` is four times the opposite pairs of the path. -/
theorem within_on_axis (p : RandomWalkPath) : within (onAxis p) = 4 * TickBudget.pairs p := by
  rw [within_eq, ← TickBudget.budget_sq]
  simp only [driftSq]
  rw [drift_onAxis_zero, drift_onAxis_other 1 (by decide), drift_onAxis_other 2 (by decide)]
  simp only [onAxis, List.length_map]
  ring

/-! ## The units -/

variable {R : Type} [CommRing R]

/-- the energy of the tick: one unit of energy, `μ × C`, to a hop -/
def energy (μ C : R) (t : List Hop) : R := μ * C * (t.length : R)

/-- the momentum on axis `a`: one unit of momentum, `μ`, to a hop of drift -/
def momentum (μ : R) (a : Fin 3) (t : List Hop) : R := μ * ((drift a t : ℤ) : R)

/-- AN EXCHANGE OF UNITS. The units `κ`, `ε`, `μ`, `C`, `h` are chosen, tied only by the two
exchange equations: a tick `h` is the time of a one-pixel move and the pixel is `C × h`; one count
a tick is `ε`, one count a pixel is `μ`. Under that exchange the unit of energy is the speed times
the unit of momentum, `ε = C × μ`. Nothing here is read from a budget. -/
theorem energy_unit [IsCancelMulZero R] (κ ε μ C h : R) (hh : h ≠ 0)
    (perTick : ε * h = κ) (perPixel : μ * (C * h) = κ) : ε = C * μ := by
  have e : ε * h = (C * μ) * h := by rw [perTick, ← perPixel]; ring
  exact mul_right_cancel₀ hh e

/-- `E² − C²·|P|² = μ²·C²·within`: the budget of hops less the part that goes somewhere is
the part that stays inside. -/
theorem mass_shell (μ C : R) (t : List Hop) :
    energy μ C t * energy μ C t
      - C * C * (momentum μ 0 t * momentum μ 0 t + momentum μ 1 t * momentum μ 1 t
          + momentum μ 2 t * momentum μ 2 t)
      = μ * μ * (C * C) * ((within t : ℤ) : R) := by
  rw [within_eq]
  simp only [energy, momentum, driftSq]
  push_cast; ring

end MassShell
end Physics
end InformationTheory
