-- EGPT — Electronic Graph Paper Theory
-- Copyright (C) 2026 Essam Abadir
-- Licensed under the DeSciX Community Source Code License (DCSL) v1.0.
-- See LICENSE and DeSciX_Community_License_v1.pdf in the repository root.
-- Provided WITHOUT ANY WARRANTY. See the DCSL for details.

module

public import LongWay.Fluid.FluidLaw

/-!
# The local balance: the same balances read cell by cell

The population is a list of placed units (`Stress.Placed`): each has a cell and a hop. One tick
(`Stress.advance`) moves every unit by its own hop. A TEST READING `φ` gives every cell a value;
added over the population after the tick it is the reading taken at each unit's cell moved by its
hop (`test_tick`), so the change of `Σ φ` through a tick is `Σ_p [φ(x + e_h) − φ(x)]`, the
reading's difference across the face each unit's hop crosses (`test_change`). With a weight `ψ`
of the hop beside it the same holds for the drift (`test_change_weighted`).

A sum over the population is the sum over the six hops of the sums over the units carrying each
hop (`sum_by_hop`): the population taken as its six hop classes.

The FIELDS AT A CELL `x` are the test readings `φ = "is at x"` (`cellInd`, tested componentwise
on the three axes): the density `ρ(x)`, the density `ρ_h(x)` of the units at `x` carrying hop
`h`, the momentum density `g_b(x)` and the momentum flux `Π_ab(x)`. They satisfy, through one
tick, on every population,

  `ρ'(x) − ρ(x) = Σ_h [ρ_h(x − e_h) − ρ_h(x)]`,
  `g_b'(x) − g_b(x) = Σ_h [comp b h · ρ_h(x − e_h) − comp b h · ρ_h(x)]`,

(`density_balance`, `momentum_balance`), and the flux at a cell parts as
`ρ(x) · Π_ab(x) = g_a(x) · g_b(x) + stress a b (the hops at x)` (`flux_cell`). The trace of the
stress is `N² − |D|²` over a population (`trace_eq`) and `ρ(x)² − |g(x)|²` at a cell
(`trace_cell`). Nothing is divided and no limit is taken.
No statement here uses `Classical.choice`.

## Main statements
* `LocalBalance.test_tick`, `test_change`, `test_change_weighted` — the test-reading identities.
* `LocalBalance.sum_by_hop` — the six-hop split of a sum.
* `LocalBalance.density_by_hop`, `momentum_by_hop` — `ρ = Σ_h ρ_h`, `g_b = Σ_h comp b h · ρ_h`.
* `LocalBalance.density_tick`, `momentum_tick` — the fields after a tick.
* `LocalBalance.density_balance`, `momentum_balance` — the two cell identities.
* `LocalBalance.density_cell`, `momentum_cell`, `flux_cell` — the fields are the readings of the
  units at the cell, and the flux splits there as drift × drift + stress.
* `LocalBalance.trace_eq`, `trace_cell` — the trace of the stress is the count squared less the
  drift squared, over a population and at a cell.
-/

@[expose] public section

namespace InformationTheory
namespace Physics
namespace LocalBalance

open TwoReadings MassShell Stress

/-! ## The test reading through a tick -/

section Test
variable {R : Type} [CommRing R]

/-- the cell a unit stands in after its hop: `x + e_h` -/
def moved (p : Placed) : Fin 3 → ℤ := fun i => p.1 i + comp i p.2

theorem advance_eq (s : List Placed) : advance s = s.map fun p => (moved p, p.2) := rfl

/-- THE TEST READING THROUGH A TICK. For every reading `φ` of a cell, added over the population
after the tick, it is the reading at each unit's cell moved by its hop. -/
theorem test_tick (φ : (Fin 3 → ℤ) → R) (s : List Placed) :
    TwoReadings.sum (fun p : Placed => φ p.1) (advance s)
      = TwoReadings.sum (fun p : Placed => φ (moved p)) s := by
  rw [advance_eq, sum_map]

/-- The change of `Σ φ` through a tick is `Σ_p [φ(x + e_h) − φ(x)]`: the reading's difference
across the face each unit's hop crosses. -/
theorem test_change (φ : (Fin 3 → ℤ) → R) (s : List Placed) :
    TwoReadings.sum (fun p : Placed => φ p.1) (advance s) - TwoReadings.sum (fun p : Placed => φ p.1) s
      = TwoReadings.sum (fun p : Placed => φ (moved p) - φ p.1) s := by
  rw [test_tick, sum_sub]

/-- The same with a weight `ψ` of the hop beside the reading (the drift on an axis is
`ψ = comp b`): the change of `Σ ψ(h)·φ(x)` is `Σ_p ψ(h)·[φ(x + e_h) − φ(x)]`. -/
theorem test_change_weighted (ψ : Hop → R) (φ : (Fin 3 → ℤ) → R) (s : List Placed) :
    TwoReadings.sum (fun p : Placed => ψ p.2 * φ p.1) (advance s)
        - TwoReadings.sum (fun p : Placed => ψ p.2 * φ p.1) s
      = TwoReadings.sum (fun p : Placed => ψ p.2 * (φ (moved p) - φ p.1)) s := by
  rw [advance_eq, sum_map, ← sum_sub]
  exact sum_ext (fun p => by ring) s

/-! ## The six hop classes -/

/-- one when the unit carries the hop `h` -/
def atHop (h : Hop) (p : Placed) : R := if p.2 = h then 1 else 0

/-- One unit: a reading that depends on the unit's hop is its six hop classes added. -/
theorem unit_by_hop (F : Hop → Placed → R) (p : Placed) :
    F p.2 p = TwoReadings.sum (fun h => atHop h p * F h p) CubicSample.hops := by
  obtain ⟨y, a, b⟩ := p
  cases b <;> revert a <;> apply CubicSample.fin3_cases <;>
    simp [CubicSample.hops, TwoReadings.sum, atHop]

/-- THE SIX-HOP SPLIT. A sum over the population is the sum over the six hops of the sums over
the units carrying each hop. -/
theorem sum_by_hop (F : Hop → Placed → R) (s : List Placed) :
    TwoReadings.sum (fun p : Placed => F p.2 p) s
      = TwoReadings.sum (fun h => TwoReadings.sum (fun p => atHop h p * F h p) s) CubicSample.hops := by
  rw [TwoReadings.sum_comm (fun h p => atHop h p * F h p) s CubicSample.hops]
  exact sum_ext (fun p => unit_by_hop F p) s

end Test

/-! ## The fields at a cell -/

/-- the cell test, componentwise on the three axes: `y` is the cell `x` -/
def onCell (x y : Fin 3 → ℤ) : Bool := decide (y 0 = x 0 ∧ y 1 = x 1 ∧ y 2 = x 2)

/-- the test reading "is at `x`" -/
def cellInd (x y : Fin 3 → ℤ) : ℤ := if onCell x y then 1 else 0

theorem onCell_self (y : Fin 3 → ℤ) : onCell y y = true := decide_eq_true ⟨rfl, rfl, rfl⟩

theorem cellInd_self (y : Fin 3 → ℤ) : cellInd y y = 1 := by
  rw [cellInd, onCell_self]; rfl

/-- the cell `x − e_h` the unit at `x` with hop `h` came from -/
def back (h : Hop) (x : Fin 3 → ℤ) : Fin 3 → ℤ := fun i => x i - comp i h

/-- `ρ(x)`: the units at `x` -/
def density (x : Fin 3 → ℤ) (s : List Placed) : ℤ :=
  TwoReadings.sum (fun p : Placed => cellInd x p.1) s

/-- `ρ_h(x)`: the units at `x` carrying hop `h` -/
def hopDensity (h : Hop) (x : Fin 3 → ℤ) (s : List Placed) : ℤ :=
  TwoReadings.sum (fun p : Placed => atHop h p * cellInd x p.1) s

/-- `g_b(x)`: the drift on axis `b` of the units at `x` -/
def momentumDensity (b : Fin 3) (x : Fin 3 → ℤ) (s : List Placed) : ℤ :=
  TwoReadings.sum (fun p : Placed => comp b p.2 * cellInd x p.1) s

/-- `Π_ab(x)`: `Σ hop_a · hop_b` over the units at `x` -/
def fluxDensity (a b : Fin 3) (x : Fin 3 → ℤ) (s : List Placed) : ℤ :=
  TwoReadings.sum (fun p : Placed => comp a p.2 * comp b p.2 * cellInd x p.1) s

/-- A unit is at `x` after its hop exactly when it was at `x − e_h` before. -/
theorem onCell_moved (x : Fin 3 → ℤ) (p : Placed) : onCell x (moved p) = onCell (back p.2 x) p.1 := by
  unfold onCell moved back
  apply decide_eq_decide.mpr
  simp only [eq_sub_iff_add_eq]

theorem cellInd_moved (x : Fin 3 → ℤ) (p : Placed) : cellInd x (moved p) = cellInd (back p.2 x) p.1 := by
  simp only [cellInd, onCell_moved]

/-- `ρ = Σ_h ρ_h`: the density is its six hop classes. -/
theorem density_by_hop (x : Fin 3 → ℤ) (s : List Placed) :
    density x s = TwoReadings.sum (fun h => hopDensity h x s) CubicSample.hops :=
  sum_by_hop (fun _ p => cellInd x p.1) s

/-- `g_b = Σ_h comp b h · ρ_h`. -/
theorem momentum_by_hop (b : Fin 3) (x : Fin 3 → ℤ) (s : List Placed) :
    momentumDensity b x s = TwoReadings.sum (fun h => comp b h * hopDensity h x s) CubicSample.hops := by
  rw [momentumDensity, sum_by_hop (fun h p => comp b h * cellInd x p.1) s]
  refine sum_ext (fun h => ?_) _
  rw [hopDensity, ← TwoReadings.sum_mul_left]
  exact sum_ext (fun p => by ring) s

/-- After a tick the density at `x` is `Σ_h ρ_h(x − e_h)`. -/
theorem density_tick (x : Fin 3 → ℤ) (s : List Placed) :
    density x (advance s) = TwoReadings.sum (fun h => hopDensity h (back h x) s) CubicSample.hops := by
  rw [density, test_tick (fun y => cellInd x y) s]
  rw [sum_ext (fun p => cellInd_moved x p) s]
  exact sum_by_hop (fun h p => cellInd (back h x) p.1) s

/-- After a tick the momentum density at `x` is `Σ_h comp b h · ρ_h(x − e_h)`. -/
theorem momentum_tick (b : Fin 3) (x : Fin 3 → ℤ) (s : List Placed) :
    momentumDensity b x (advance s)
      = TwoReadings.sum (fun h => comp b h * hopDensity h (back h x) s) CubicSample.hops := by
  rw [momentumDensity, advance_eq, sum_map]
  rw [sum_ext (fun p => show comp b p.2 * cellInd x (moved p) = comp b p.2 * cellInd (back p.2 x) p.1 by
    rw [cellInd_moved]) s]
  rw [sum_by_hop (fun h p => comp b h * cellInd (back h x) p.1) s]
  refine sum_ext (fun h => ?_) _
  rw [hopDensity, ← TwoReadings.sum_mul_left]
  exact sum_ext (fun p => by ring) s

/-- THE CELL BALANCE OF THE COUNT: `ρ'(x) − ρ(x) = Σ_h [ρ_h(x − e_h) − ρ_h(x)]`. -/
theorem density_balance (x : Fin 3 → ℤ) (s : List Placed) :
    density x (advance s) - density x s
      = TwoReadings.sum (fun h => hopDensity h (back h x) s - hopDensity h x s) CubicSample.hops := by
  rw [density_tick, density_by_hop, sum_sub]

/-- THE CELL BALANCE OF THE DRIFT:
`g_b'(x) − g_b(x) = Σ_h [comp b h · ρ_h(x − e_h) − comp b h · ρ_h(x)]`. -/
theorem momentum_balance (b : Fin 3) (x : Fin 3 → ℤ) (s : List Placed) :
    momentumDensity b x (advance s) - momentumDensity b x s
      = TwoReadings.sum (fun h => comp b h * hopDensity h (back h x) s - comp b h * hopDensity h x s)
          CubicSample.hops := by
  rw [momentum_tick, momentum_by_hop, sum_sub]

/-! ## The units at a cell, and the flux split there -/

/-- the units at the cell `x` -/
def cellUnits (x : Fin 3 → ℤ) (s : List Placed) : List Placed := s.filter fun p => onCell x p.1

/-- A reading weighed by "is at `x`" and added is the reading added over the units at `x`. -/
theorem sum_cellInd (f : Placed → ℤ) (x : Fin 3 → ℤ) : ∀ s : List Placed,
    TwoReadings.sum (fun p : Placed => f p * cellInd x p.1) s = TwoReadings.sum f (cellUnits x s)
  | [] => rfl
  | p :: s => by
      have ih := sum_cellInd f x s
      have e : TwoReadings.sum (fun p : Placed => f p * cellInd x p.1) (p :: s)
          = f p * cellInd x p.1 + TwoReadings.sum (fun p : Placed => f p * cellInd x p.1) s := rfl
      rw [e, ih]
      unfold cellUnits
      cases h : onCell x p.1 <;> simp [TwoReadings.sum, cellInd, h]

/-- `ρ(x)` is the count of the units at `x`. -/
theorem density_cell (x : Fin 3 → ℤ) (s : List Placed) : density x s = cnt (cellUnits x s) := by
  rw [TwoReadings.cnt_eq_sum, ← sum_cellInd]
  exact sum_ext (fun p => by ring) s

/-- `g_b(x)` is the drift of the hops at `x`. -/
theorem momentum_cell (b : Fin 3) (x : Fin 3 → ℤ) (s : List Placed) :
    momentumDensity b x s = drift b (Stress.hops (cellUnits x s)) := by
  rw [momentumDensity, sum_cellInd (fun p => comp b p.2), FluidLaw.drift_hops]

theorem flux_cell_hops (a b : Fin 3) (x : Fin 3 → ℤ) (s : List Placed) :
    fluxDensity a b x s
      = TwoReadings.sum (fun h => comp a h * comp b h) (Stress.hops (cellUnits x s)) := by
  rw [fluxDensity, sum_cellInd (fun p => comp a p.2 * comp b p.2), Stress.hops, sum_map]

/-- THE FLUX AT A CELL: `ρ(x) · Π_ab(x) = g_a(x) · g_b(x) + stress a b (the hops at x)`, which is
`Stress.flux_split` on the units at `x`: `Π = ρ u ⊗ u + P` cell by cell, cleared. -/
theorem flux_cell (a b : Fin 3) (x : Fin 3 → ℤ) (s : List Placed) :
    density x s * fluxDensity a b x s
      = momentumDensity a x s * momentumDensity b x s + stress a b (Stress.hops (cellUnits x s)) := by
  have h := flux_split a b (Stress.hops (cellUnits x s))
  rw [← cnt_eq_length, Stress.hops, cnt_map, ← Stress.hops] at h
  rw [density_cell, flux_cell_hops, momentum_cell, momentum_cell]
  exact h

/-! ## The trace of the stress -/

/-- The trace of the stress of any population is its count squared less its drift squared. -/
theorem trace_eq (t : List Hop) :
    stress 0 0 t + stress 1 1 t + stress 2 2 t = (t.length : ℤ) * t.length - driftSq t :=
  FluidLaw.pressure_rest_energy t

/-- The trace of the stress at a cell is `ρ(x)² − |g(x)|²`. -/
theorem trace_cell (x : Fin 3 → ℤ) (s : List Placed) :
    stress 0 0 (Stress.hops (cellUnits x s)) + stress 1 1 (Stress.hops (cellUnits x s))
        + stress 2 2 (Stress.hops (cellUnits x s))
      = density x s * density x s
        - (momentumDensity 0 x s * momentumDensity 0 x s + momentumDensity 1 x s * momentumDensity 1 x s
            + momentumDensity 2 x s * momentumDensity 2 x s) := by
  have hl : ((Stress.hops (cellUnits x s)).length : ℤ) = density x s := by
    rw [density_cell, ← cnt_eq_length, Stress.hops, cnt_map]
  rw [trace_eq, hl]
  simp only [driftSq, momentum_cell]

end LocalBalance
end Physics
end InformationTheory
