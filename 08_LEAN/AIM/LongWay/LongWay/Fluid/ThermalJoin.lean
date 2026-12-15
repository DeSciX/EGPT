-- EGPT — Electronic Graph Paper Theory
-- Copyright (C) 2026 Essam Abadir
-- Licensed under the DeSciX Community Source Code License (DCSL) v1.0.
-- See LICENSE and DeSciX_Community_License_v1.pdf in the repository root.
-- Provided WITHOUT ANY WARRANTY. See the DCSL for details.

module

public import LongWay.Fluid.MeasuredPush
public import Mathlib.Data.Nat.Choose.Basic

/-!
# The thermal join: the pressure and Planck's loading rule as the algebra of one board

(i) RADIATION'S EQUATION OF STATE, in whole numbers. On the cubic sample the pressure on each
axis is a third of the trace of the stress, and the trace is the part within:
`3 · stress a a = stress 0 0 + stress 1 1 + stress 2 2 = within = N²` (`radiation_eos`).

(ii) THE PRESSURE IS THE BOARD'S COVARIANCE. The stress on an axis is minus the covariance of a
hop's reading with what the budget leaves of it (`TwoReadings.cov_left`, which is
`Conservation.covariance_is_minus_variance`): the quantum against the mode
(`pressure_is_minus_covariance`, `trace_is_minus_covariance`, `sample_pressure_covariance`).

(iii) PLANCK'S STEP AND LOADING RULE for one mode, in whole numbers: `N + 1` boxes and `M`
units, `C(N + M, M)` arrangements; the `(M + 1)`-th unit multiplies the count by
`(N + M + 1)/(M + 1)` (`planck_step`, cleared). The equation `boxes + rides − 1 = w · rides`
and the equation `boxes − 1 = (w − 1) · rides` are one equation in two forms
(`step_eq_spacing_iff`, algebra).

THE JOIN (`thermal_join`) is algebra on any board of `Conservation` and any `B`: with its quanta
named the rides `M + 1` of a mode and its modes the boxes less one, `N`, the board's sum
`B · units` is the string `N + M + 1` of boxes and units; the loading rule with spacing `w` is the
equation `B · units = w · quanta`; Planck's step multiplies the count by `B · units` over the
quanta; and the board's covariance of quanta with modes is minus its spread. It reads nothing
from a budget by itself: `ThermalTick.thermal_join_record` instantiates it at a budget of one hop
on a tick's record, where the rides and boxes are the record's forward and back hops, computed;
`ThermalRecord.thermal_join_every_record` covers every record, and
`ThermalRecord.thermal_join_tick` every tick and axis. No limit, no real temperature, no
integral.
No statement here uses `Classical.choice`.

## Main statements
* `ThermalJoin.radiation_eos` — (i).
* `ThermalJoin.pressure_is_minus_covariance`, `trace_is_minus_covariance`,
  `sample_pressure_covariance` — (ii).
* `ThermalJoin.planck_step`, `step_eq_spacing_iff` — (iii).
* `ThermalJoin.thermal_join` — the join.
-/

@[expose] public section

namespace InformationTheory
namespace Physics
namespace ThermalJoin

open TwoReadings MassShell Stress PushResponse Conservation

/-! ## (i) Radiation's equation of state on the sample -/

theorem drift_placed (a : Fin 3) (t : ℕ) : drift a (Stress.hops (placed t)) = 0 := by
  rw [← FluidLaw.drift_hops, sum_hop]

theorem length_hops_placed (t : ℕ) :
    ((Stress.hops (placed t)).length : ℤ) = cnt (placed t) := by
  rw [← cnt_eq_length, Stress.hops, cnt_map]

/-- RADIATION'S EQUATION OF STATE, in whole numbers. On the cubic sample the pressure on each axis
is a third of the trace of the stress, the trace is the part within, and the part within is the
count squared (the sample does not drift). -/
theorem radiation_eos (t : ℕ) (a : Fin 3) :
    3 * stress a a (Stress.hops (placed t))
        = stress 0 0 (Stress.hops (placed t)) + stress 1 1 (Stress.hops (placed t))
          + stress 2 2 (Stress.hops (placed t))
      ∧ stress 0 0 (Stress.hops (placed t)) + stress 1 1 (Stress.hops (placed t))
          + stress 2 2 (Stress.hops (placed t)) = within (Stress.hops (placed t))
      ∧ within (Stress.hops (placed t)) = (cnt (placed t) : ℤ) * cnt (placed t) := by
  refine ⟨?_, stress_trace _, ?_⟩
  · simp only [stress_placed, CubicSample.δ_self]; ring
  · rw [within_eq, length_hops_placed]
    simp only [driftSq, drift_placed]; ring

/-- The same after the tick: the tick keeps the hops. -/
theorem radiation_eos_after (t : ℕ) (a : Fin 3) :
    3 * stress a a (Stress.hops (placedAfter t))
      = within (Stress.hops (placedAfter t)) := by
  rw [placedAfter, hops_advance, (radiation_eos t a).1, (radiation_eos t a).2.1]

/-! ## (ii) The pressure is the board's covariance -/

/-- The stress on an axis is minus the covariance of the hop's reading with what any budget `B`
leaves of it: the quantum against the mode (`TwoReadings.cov_left`). -/
theorem pressure_is_minus_covariance (B : ℤ) (a : Fin 3) (t : List Hop) :
    stress a a t = -cov (fun h => B - comp a h) (comp a) t := by
  rw [cov_left]; simp only [stress, var, neg_neg]

/-- The trace of the stress is minus the covariance, added over the axes. -/
theorem trace_is_minus_covariance (B : ℤ) (t : List Hop) :
    stress 0 0 t + stress 1 1 t + stress 2 2 t
      = -(cov (fun h => B - comp 0 h) (comp 0) t + cov (fun h => B - comp 1 h) (comp 1) t
          + cov (fun h => B - comp 2 h) (comp 2) t) := by
  rw [pressure_is_minus_covariance B 0, pressure_is_minus_covariance B 1,
    pressure_is_minus_covariance B 2]; ring

/-- On the sample: three times the pressure is minus the covariance of quantum and mode, added
over the axes, and that is the count squared. -/
theorem sample_pressure_covariance (B : ℤ) (t : ℕ) (a : Fin 3) :
    3 * stress a a (Stress.hops (placed t))
      = -(cov (fun h => B - comp 0 h) (comp 0) (Stress.hops (placed t))
          + cov (fun h => B - comp 1 h) (comp 1) (Stress.hops (placed t))
          + cov (fun h => B - comp 2 h) (comp 2) (Stress.hops (placed t)))
      ∧ 3 * stress a a (Stress.hops (placed t)) = (cnt (placed t) : ℤ) * cnt (placed t) := by
  obtain ⟨h1, h2, h3⟩ := radiation_eos t a
  exact ⟨h1.trans (trace_is_minus_covariance B _), h1.trans (h2.trans h3)⟩

/-! ## (iii) Planck's step for one mode -/

/-- PLANCK'S STEP. `N + 1` boxes, `M` units: `C(N + M, M)` arrangements. The `(M + 1)`-th unit
multiplies the count by `(N + M + 1)/(M + 1)`, cleared. -/
theorem planck_step (N M : ℕ) :
    (N + M + 1).choose (M + 1) * (M + 1) = (N + M).choose M * (N + M + 1) := by
  rw [← Nat.add_one_mul_choose_eq (N + M) M, Nat.mul_comm]

/-- The same in `Nat.multichoose` (the count of a mode's arrangements, any number per box). -/
theorem planck_step_multichoose (N M : ℕ) :
    (N + 1).multichoose (M + 1) * (M + 1) = (N + 1).multichoose M * (N + M + 1) := by
  rw [Nat.multichoose_eq, Nat.multichoose_eq,
    show N + 1 + (M + 1) - 1 = N + M + 1 by rw [← Nat.add_assoc, Nat.add_sub_cancel, Nat.add_right_comm],
    show N + 1 + M - 1 = N + M by rw [Nat.add_right_comm, Nat.add_sub_cancel]]
  exact planck_step N M

/-- Two forms of one equation, by algebra: `boxes + rides − 1 = w · rides` exactly when
`boxes − 1 = (w − 1) · rides`. -/
theorem step_eq_spacing_iff (boxes rides w : ℤ) :
    (boxes + rides - 1 = w * rides) ↔ (boxes - 1 = (w - 1) * rides) := by
  rw [sub_mul, one_mul, eq_sub_iff_add_eq, show boxes + rides - 1 = boxes - 1 + rides by ring]

/-! ## The join -/

/-- THE THERMAL JOIN, the algebra `ThermalTick.thermal_join_record` instantiates at a budget of
one hop. On any board `L` and any `B`, with its quanta named the rides `M + 1` of a mode and its
modes (`B · units − quanta`) named the boxes less one, `N`:
(1) the board's sum is the string of boxes and units: `B · units = N + M + 1`;
(2) the loading rule with spacing `w` is one equation in two forms: `modes = (w − 1) · quanta`
    exactly when `B · units = w · quanta`;
(3) Planck's step multiplies the count by `B · units` over the quanta:
    `C(N + M + 1, M + 1) · quanta = C(N + M, M) · (B · units)`;
(4) the same board's covariance of quanta with modes is minus its spread. -/
theorem thermal_join (B w : ℤ) (L : List (ℤ × ℤ)) (N M : ℕ)
    (rides : quanta L = (M : ℤ) + 1) (boxes : modes B L = (N : ℤ)) :
    B * units L = (N : ℤ) + M + 1
      ∧ (modes B L = (w - 1) * quanta L ↔ B * units L = w * quanta L)
      ∧ ((N + M + 1).choose (M + 1) : ℤ) * quanta L = ((N + M).choose M : ℤ) * (B * units L)
      ∧ units L * quantaModes B L - quanta L * modes B L
          = -(units L * quantaSq L - quanta L * quanta L) := by
  have budget : B * units L = (N : ℤ) + M + 1 := by
    rw [← conservation B L, rides, boxes]; ring
  refine ⟨budget, ?_, ?_, covariance_is_minus_variance B L⟩
  · have h := step_eq_spacing_iff (modes B L + 1) (quanta L) w
    rw [show modes B L + 1 + quanta L - 1 = B * units L by rw [← conservation B L]; ring,
      show modes B L + 1 - 1 = modes B L by ring] at h
    exact h.symm
  · rw [rides, budget]; exact_mod_cast planck_step N M

end ThermalJoin
end Physics
end InformationTheory
