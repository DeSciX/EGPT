-- EGPT — Electronic Graph Paper Theory
-- Copyright (C) 2026 Essam Abadir
-- Licensed under the DeSciX Community Source Code License (DCSL) v1.0.
-- See LICENSE and DeSciX_Community_License_v1.pdf in the repository root.
-- Provided WITHOUT ANY WARRANTY. See the DCSL for details.

module

public import LongWay.Fluid.PushResponse

/-!
# The fluid law on the grid: which lines are held as identities

The population is a list of placed units (`Stress.Placed`): each has a cell and a hop. Every
statement here is an identity on that population, at every level; nothing is a limit, and no
equation of a continuum is stated.

## Held as identities on the grid
* MASS. The count is kept through a tick (`count_tick`); the centre moves by the drift
  (`centre_tick`); at a join counts add (`TwoReadings.cnt_append`).
* MOMENTUM. The drift is kept through a tick (`drift_tick`); at a join drifts add
  (`MassShell.drift_append`).
* THE MOMENTUM FLUX. `N × Σ hop_a·hop_b = drift_a × drift_b + stress` (`Stress.flux_split`),
  and the trace of the stress is the rest energy (`pressure_rest_energy`,
  `pressure_mass_shell`): the pressure is the same object as the part within of the mass shell.
* THE BALANCE OF SECOND MOMENTS through a tick (`second_moments_tick`): the virial grows by the
  stress, the position table by the virial, its transpose and the stress, the stress is kept.
* THE VISCOUS PART. The response of the stress to a push that changes the drift by
  `Σ_c A c b · x_c`, on every population (`PushResponse.push_stress`): stress + the virial table
  contracted + the position table contracted twice, the last carried. On the cubic sample after
  its tick its first-order part is `cubicForm v 0 0` with `v = 12·N²`, the coefficients read
  `(v, 0, 0)` uniquely (`PushResponse.push_coefficients`). No push draws no response
  (`no_push`); a rigid rotation draws no first-order response on the sample
  (`rotation_no_first_order`), and its second-order part is carried
  (`PushResponse.second_order_after`).
* THE LEVELS. Every line above at a join of bodies: `Stress.stress_append`,
  `stress_flatten_equal`, `virial_append`, `virial_flatten_equal`, `position_flatten_equal`,
  `MassShell.within_flatten`, `PushResponse.push_between`, `push_virial_level`, and the station's
  exchange `PushResponse.push_on_station`.

## The library's reading of the fluid law
* THE VELOCITY GRADIENT is the push that changes the drift in proportion to position
  (`PushResponse`). The reweighting of units (`CubicSample.tilt`) is a different experiment and
  is named as such.
* THE FLUID LAW is the exact difference equation of the grid, cell by cell
  (`LatticeEquation.momentum_equation`, `count_equation`). No differential equation, limit or
  continuum is stated.
* THE GRID'S RULE is one occupant to a channel (`Channels`): a state is one flip per channel, the
  tick is a bijection of fields, and streaming is the whole law. There is no collision step; a
  collision is a coincidence, and it is counted (`HeadOnCount`, `InverseSquare`, `CellBoard`).
* THE SECOND DIFFERENCE in the drift and flux equations is the second difference of the
  streaming: what the tick alone does. It is not called the viscosity.
* THE THERMAL JOIN is made on the tick itself: rides and boxes are the forward and back hops of
  `TickBudget.tick_conservation`, and Planck's count is the count of records with that many
  forward hops (`ThermalTick`).

## Held in the modules that follow this one
* THE FIELDS AT A CELL (`LocalBalance`). Density, hop-class density, momentum density and flux at
  a cell are the test readings "is at x"; through a tick
  `ρ'(x) − ρ(x) = Σ_h [ρ_h(x − e_h) − ρ_h(x)]` and the same with `comp b h` for the drift
  (`LocalBalance.density_balance`, `momentum_balance`), and `ρ(x)·Π_ab(x) = g_a(x)·g_b(x) +
  stress` at each cell (`LocalBalance.flux_cell`). The velocity `u = g/ρ` is kept cleared.
* THE LATTICE EQUATION (`LatticeEquation`). With `g_b = ρ₊ − ρ₋`, `Π_bb = ρ₊ + ρ₋`,
  `ρ = Σ_b Π_bb` and `Π_ab = 0` off the diagonal (a hop is on one axis):
  `2·(g_b′ − g_b)(x) = [Π_bb(x − e_b) − Π_bb(x + e_b)] + [g_b(x − e_b) − 2·g_b(x) + g_b(x + e_b)]`
  (`momentum_equation`), the count's equation (`count_equation`), the deviation form with the
  pressure a third of the count and `dev_b = 3·Π_bb − ρ` carried (`momentum_equation_dev`), and
  the flux split into advection and stress through `flux_cell` (`momentum_equation_stress`). The
  second difference of the drift along its own axis is the second difference of the streaming,
  with a fixed whole-number coefficient; it is not called the viscosity.
* THE FLUX CLOSED (`Channels`). A tick carries each hop class along its hop
  (`Channels.hopDensity_tick`), so the flux has its own equation,
  `2·(Π′ − Π)(x) = [g(x − e_b) − g(x + e_b)] + [Π(x − e_b) − 2·Π(x) + Π(x + e_b)]`
  (`Channels.flux_equation`), and the pair `(g, Π)` on each axis is carried as a closed system
  (`Channels.closure`); the count's equation is the sum of the three flux equations
  (`Channels.count_is_flux_sum`).
* ONE OCCUPANT TO A CHANNEL (`Channels`). It holds on the restriction of a field to a window
  (`FieldLevel.restrict_channels`) and is kept by every tick (`Channels.channels_tick`); there
  `Π_bb = g_b·g_b + 2·ρ₊·ρ₋` (`FieldLevel.flux_pairs`), the stress at a cell is
  `(ρ − 1)·g_b² + 2·ρ·ρ₊·ρ₋` (`Channels.stress_channels`), and after the tick the count squared is
  the count plus twice the pairs of units moving to one cell (`Channels.next_sq`).
* EVERY TICK (`AllTime`). The tick is a bijection of fields (`FieldLevel.tickEquiv`), and the drift,
  flux and count laws and the run's wall laws hold at every tick and added over `n` ticks
  (`AllTime.drift_total`, `flux_total`, `count_total`, `window_drift_total`, `window_flux_total`).
* THE BOARD OF ONE CELL (`CellBoard`). The 64 states of one cell sorted by count and drift: in a
  box the head-on pairs and the trace of the stress are fixed, the box holds `C(j, p)` states, and
  the head-on turn (`Π_aa − 2`, `Π_bb + 2`, the stress on the diagonal `∓2·ρ`) is a relabelling of
  two states inside one box (`CellBoard.head_on_turn`).
* WHERE THE ORGANIZED MOTION GOES (`Dissipation`). Two cuts of one population into equal
  bodies, coarse and fine or before and after a tick, read one number:
  `r₁ × Σ within₁ + between₁ = r₂ × Σ within₂ + between₂` (`level_two_cuts`,
  `stress_two_cuts_tick`); what the motion between bodies loses, the motion within them gains.
  For bodies of ANY counts the flux `Σ f·g` added over the bodies is one number for every cut,
  before and after a tick, each body split by its own count, `n × Π = F × G + cov`
  (`FluxCuts.flux_two_cuts`, `flux_two_cuts_tick`).
* THE PUSH A POPULATION CARRIES (`MeasuredPush`). It is read as the coefficient that fits
  `virial = position · A`, unique where the position table's determinant cancels
  (`MeasuredPush.fit_unique`); the tick moves it by `MeasuredPush.fits_advance`; the cubic sample
  carries `t·v·A = 0` before its tick and `(t + 1)·A = identity` after it
  (`MeasuredPush.fits_placed`, `fits_after`); the stress splits into what the push carries and
  the spread of the residual (`MeasuredPush.lagrange_split`).
* THE THERMAL JOIN (`ThermalJoin`, `ThermalTick`). `3·stress a a = trace = within = N²` on the
  sample (`ThermalJoin.radiation_eos`); the pressure is minus the covariance of quantum and mode
  (`ThermalJoin.pressure_is_minus_covariance`). The records of `N` hops with `f` forward number
  `C(N, f)`, the board's box (`Records.records_choose`, `ThermalTick.board_weights`), which is Planck's
  count with rides = forward and boxes − 1 = back (`records_planck`); Planck's step is the
  passage from `f` to `f + 1` forward hops (`planck_step_records`); the join holds on the tick
  with its hypotheses discharged (`ThermalTick.thermal_join_record`, `thermal_join_on_tick`), and
  with the record of no forward hop it covers every record
  (`ThermalRecord.thermal_join_zero`, `thermal_join_every_record`).

## Not held
* A DIFFERENTIAL EQUATION OR CONTINUUM STATEMENT. None is made, by decision; the fluid law is the
  lattice equation, and the second-order term and the row's quantization are carried as objects.
* THE ISOTROPIC LAW AT LARGE SCALE. Not stated.
No statement here uses `Classical.choice`.
-/

@[expose] public section

namespace InformationTheory
namespace Physics
namespace FluidLaw

open TwoReadings MassShell Stress ViscousResponse PushResponse

/-! ## Mass -/

/-- The count is kept through a tick. -/
theorem count_tick (s : List Placed) : (cnt (advance s) : ℤ) = cnt s := cnt_map _ s

/-- The centre moves by the drift: the positions added over the body, after a tick, are the
positions added plus the hops added. -/
theorem centre_tick (a : Fin 3) (s : List Placed) :
    TwoReadings.sum (fun p : Placed => p.1 a) (advance s)
      = TwoReadings.sum (fun p : Placed => p.1 a) s + TwoReadings.sum (fun p : Placed => comp a p.2) s := by
  simp only [advance, sum_map, sum_add]

/-! ## Momentum -/

/-- The hops added over the body are the drift of its tick. -/
theorem drift_hops (b : Fin 3) (s : List Placed) :
    TwoReadings.sum (fun p : Placed => comp b p.2) s = drift b (Stress.hops s) := by
  rw [← Stress.sum_comp, Stress.hops, sum_map]

/-- The drift is kept through a tick. -/
theorem drift_tick (b : Fin 3) (s : List Placed) :
    drift b (Stress.hops (advance s)) = drift b (Stress.hops s) := by
  rw [hops_advance]

/-! ## The momentum flux and the pressure -/

/-- The trace of the stress is the rest energy: `N² − |D|²`. -/
theorem pressure_rest_energy (t : List Hop) :
    stress 0 0 t + stress 1 1 t + stress 2 2 t = (t.length : ℤ) * t.length - driftSq t := by
  rw [stress_trace, within_eq]

/-- `E² − C²·|P|² = μ²·C² ×` the trace of the stress: the pressure of the flux is the part within
of the mass shell. -/
theorem pressure_mass_shell {R : Type} [CommRing R] (μ C : R) (t : List Hop) :
    energy μ C t * energy μ C t
      - C * C * (momentum μ 0 t * momentum μ 0 t + momentum μ 1 t * momentum μ 1 t
          + momentum μ 2 t * momentum μ 2 t)
      = μ * μ * (C * C) * ((stress 0 0 t + stress 1 1 t + stress 2 2 t : ℤ) : R) := by
  rw [stress_trace]; exact mass_shell μ C t

/-! ## The balance of second moments -/

/-- One tick of free motion: the virial grows by the stress; the position table by the virial,
its transpose and the stress; the stress is kept. -/
theorem second_moments_tick (a b : Fin 3) (s : List Placed) :
    virial a b (advance s) = virial a b s + stress a b (Stress.hops s)
      ∧ position a b (advance s)
          = position a b s + virial a b s + virial b a s + stress a b (Stress.hops s)
      ∧ stress a b (Stress.hops (advance s)) = stress a b (Stress.hops s) :=
  ⟨virial_advance a b s, position_advance a b s, by rw [hops_advance]⟩

/-! ## The viscous part -/

/-- No push, no response: both the first- and the second-order parts are zero. -/
theorem no_push (a b : Fin 3) (s : List Placed) :
    firstOrder (fun _ _ => 0) a b s = 0 ∧ secondOrder (fun _ _ => 0) a b s = 0 := by
  simp [firstOrder, secondOrder]

/-- A rigid rotation (antisymmetric, nothing on the diagonal) draws no first-order response on
the cubic sample after its tick. -/
theorem rotation_no_first_order (t : ℕ) (A : Fin 3 → Fin 3 → ℤ) (anti : ∀ a b, A a b + A b a = 0)
    (diag : ∀ a, A a a = 0) (a b : Fin 3) : firstOrder A a b (placedAfter t) = 0 := by
  rw [first_order_after]; exact rotation_no_stress _ _ _ A anti diag a b

/-! ## The levels -/

/-- The level law for the virial: `r` bodies of equal count. -/
theorem virial_flatten_equal (a b : Fin 3) (m : ℤ) (bodies : List (List Placed))
    (equal : ∀ s ∈ bodies, (cnt s : ℤ) = m) :
    virial a b bodies.flatten
      = cnt bodies * TwoReadings.sum (fun s => virial a b s) bodies
        + cov (total fun p => p.1 a) (total fun p => comp b p.2) bodies :=
  cov_flatten_equal _ _ m bodies equal

/-- The level law for the position table: `r` bodies of equal count. -/
theorem position_flatten_equal (c d : Fin 3) (m : ℤ) (bodies : List (List Placed))
    (equal : ∀ s ∈ bodies, (cnt s : ℤ) = m) :
    position c d bodies.flatten
      = cnt bodies * TwoReadings.sum (fun s => position c d s) bodies
        + cov (total fun p => p.1 c) (total fun p => p.1 d) bodies :=
  cov_flatten_equal _ _ m bodies equal

end FluidLaw
end Physics
end InformationTheory
