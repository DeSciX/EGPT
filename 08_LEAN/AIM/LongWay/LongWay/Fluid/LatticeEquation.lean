-- EGPT — Electronic Graph Paper Theory
-- Copyright (C) 2026 Essam Abadir
-- Licensed under the DeSciX Community Source Code License (DCSL) v1.0.
-- See LICENSE and DeSciX_Community_License_v1.pdf in the repository root.
-- Provided WITHOUT ANY WARRANTY. See the DCSL for details.

module

public import LongWay.Fluid.LocalBalance

/-!
# The lattice equation: the fluid law of the grid, cell by cell, exactly

The population is a list of placed units (`Stress.Placed`); the fields at a cell are the readings
of `LocalBalance` (`density`, `hopDensity`, `momentumDensity`, `fluxDensity`). One unit step a
tick means a hop lies on one axis, forward or back. At a cell `x`, on axis `b`, write `ρ₊` and
`ρ₋` for the units hopping forward and back on `b` (`fwd`, `bwd`). Then

  `g_b = ρ₊ − ρ₋` (`momentum_axis`), `Π_bb = ρ₊ + ρ₋` (`flux_axis`), `ρ = Σ_b Π_bb`
  (`density_is_trace`), and `Π_ab = 0` for `a ≠ b` (`flux_off_axis`): a hop is on one axis.

After the tick `g_b′(x) = ρ₊(x − e_b) − ρ₋(x + e_b)` (`momentum_tick_axis`): in one tick the
drift on `b` is carried only along `b`. Hence, exactly, with nothing divided:

  MOMENTUM (`momentum_equation`):
  `2·(g_b′(x) − g_b(x)) = [Π_bb(x − e_b) − Π_bb(x + e_b)] + [g_b(x − e_b) − 2·g_b(x) + g_b(x + e_b)]`;
  COUNT (`count_equation`):
  `2·(ρ′(x) − ρ(x)) = Σ_b {[g_b(x − e_b) − g_b(x + e_b)] + [Π_bb(x − e_b) − 2·Π_bb(x) + Π_bb(x + e_b)]}`.

The first bracket is the difference of the flux across the cell (pressure and advection); the
second is the second difference of the streaming: the second difference of the drift along its
own axis, with a fixed whole-number coefficient. It is not called the viscosity: it is what the
tick does, and the tick is the whole law (streaming; one occupant to a channel, `Channels`). The
flux is carried by its own equation (`Channels.flux_equation`), and its pair part `2·ρ₊·ρ₋` counts
the head-on pairs, coincidences of two flips (`FieldLevel.flux_pairs`, `CellBoard`). With the deviation
`dev_b = 3·Π_bb − ρ` carried as an object, the
pressure is a third of the count (`momentum_equation_dev`):

  `6·(g_b′ − g_b)(x) = [ρ(x − e_b) − ρ(x + e_b)] + [dev_b(x − e_b) − dev_b(x + e_b)]
     + 3·[g_b(x − e_b) − 2·g_b(x) + g_b(x + e_b)]`.

With `LocalBalance.flux_cell` (`ρ·Π_ab = g_a·g_b + stress` at a cell) the flux splits into
advection and stress (`momentum_equation_stress`), and off the diagonal the stress at a cell is
minus the product of the drifts (`cell_shear`). No differential equation, limit or continuum is
stated. No statement here uses `Classical.choice`.

## Main statements
* `LatticeEquation.momentum_equation`, `count_equation` — identity E.
* `LatticeEquation.momentum_equation_dev` — the deviation form.
* `LatticeEquation.momentum_equation_stress` — the tie to `flux_cell`.
* `LatticeEquation.flux_off_axis`, `cell_shear` — the grid's signature.
* `LatticeEquation.momentum_tick_axis`, `density_tick_axes` — the fields after a tick, by axis.
-/

@[expose] public section

namespace InformationTheory
namespace Physics
namespace LatticeEquation

open TwoReadings MassShell Stress LocalBalance

/-! ## The six hops, by axis -/

/-- the cell one step back on axis `b`, `x − e_b`: where a forward hop on `b` comes from -/
def below (b : Fin 3) (x : Fin 3 → ℤ) : Fin 3 → ℤ := back (b, true) x

/-- the cell one step on along axis `b`, `x + e_b`: where a back hop on `b` comes from -/
def above (b : Fin 3) (x : Fin 3 → ℤ) : Fin 3 → ℤ := back (b, false) x

/-- `ρ₊`: the units at `x` hopping forward on `b` -/
def fwd (b : Fin 3) (x : Fin 3 → ℤ) (s : List Placed) : ℤ := hopDensity (b, true) x s

/-- `ρ₋`: the units at `x` hopping back on `b` -/
def bwd (b : Fin 3) (x : Fin 3 → ℤ) (s : List Placed) : ℤ := hopDensity (b, false) x s

/-- a sum over the six hops, written out axis by axis -/
theorem sum_hops (F : Hop → ℤ) :
    TwoReadings.sum F CubicSample.hops
      = (F ((0 : Fin 3), true) + F ((0 : Fin 3), false)) + (F ((1 : Fin 3), true) + F ((1 : Fin 3), false))
        + (F ((2 : Fin 3), true) + F ((2 : Fin 3), false)) := by
  simp only [CubicSample.hops, TwoReadings.sum]; ring

/-- the six hops read on `b`: forward less back -/
theorem sum_hops_comp (b : Fin 3) (F : Hop → ℤ) :
    TwoReadings.sum (fun h => comp b h * F h) CubicSample.hops = F (b, true) - F (b, false) := by
  rw [sum_hops]; revert b; apply CubicSample.fin3_cases <;> simp [comp] <;> ring

/-- the six hops read twice on `b`: forward plus back -/
theorem sum_hops_comp_sq (b : Fin 3) (F : Hop → ℤ) :
    TwoReadings.sum (fun h => comp b h * comp b h * F h) CubicSample.hops = F (b, true) + F (b, false) := by
  rw [sum_hops]; revert b; apply CubicSample.fin3_cases <;> simp [comp]

/-! ## The fields at a cell, by axis -/

/-- `Π_ab = Σ_h comp a h · comp b h · ρ_h`. -/
theorem flux_by_hop (a b : Fin 3) (x : Fin 3 → ℤ) (s : List Placed) :
    fluxDensity a b x s
      = TwoReadings.sum (fun h => comp a h * comp b h * hopDensity h x s) CubicSample.hops := by
  rw [fluxDensity, sum_by_hop (fun h p => comp a h * comp b h * cellInd x p.1) s]
  refine sum_ext (fun h => ?_) _
  rw [hopDensity, ← TwoReadings.sum_mul_left]
  exact sum_ext (fun p => by ring) s

/-- `g_b = ρ₊ − ρ₋`. -/
theorem momentum_axis (b : Fin 3) (x : Fin 3 → ℤ) (s : List Placed) :
    momentumDensity b x s = fwd b x s - bwd b x s := by
  rw [momentum_by_hop]; exact sum_hops_comp b (fun h => hopDensity h x s)

/-- `Π_bb = ρ₊ + ρ₋`. -/
theorem flux_axis (b : Fin 3) (x : Fin 3 → ℤ) (s : List Placed) :
    fluxDensity b b x s = fwd b x s + bwd b x s := by
  rw [flux_by_hop]; exact sum_hops_comp_sq b (fun h => hopDensity h x s)

/-- THE GRID'S SIGNATURE. A hop is on one axis, so off the diagonal the flux is zero at every
cell: `Π_ab(x) = 0` for `a ≠ b`. -/
theorem flux_off_axis (a b : Fin 3) (hab : a ≠ b) (x : Fin 3 → ℤ) (s : List Placed) :
    fluxDensity a b x s = 0 := by
  rw [fluxDensity, sum_ext (g := fun _ => (0 : ℤ))
    (fun p => by rw [comp_mul_comp a b hab, zero_mul]) s]
  exact TwoReadings.sum_zero s

/-- `ρ = Π_00 + Π_11 + Π_22`: one unit step a tick, cell by cell. -/
theorem density_is_trace (x : Fin 3 → ℤ) (s : List Placed) :
    density x s = fluxDensity 0 0 x s + fluxDensity 1 1 x s + fluxDensity 2 2 x s := by
  have unit : ∀ p : Placed, cellInd x p.1
      = (comp 0 p.2 * comp 0 p.2 * cellInd x p.1 + comp 1 p.2 * comp 1 p.2 * cellInd x p.1)
        + comp 2 p.2 * comp 2 p.2 * cellInd x p.1 := fun p => by
    rw [← add_mul, ← add_mul, comp_sq_sum, one_mul]
  rw [density, sum_ext unit s, sum_add, sum_add]
  rfl

/-- Off the diagonal the stress at a cell is minus the product of the drifts there. -/
theorem cell_shear (a b : Fin 3) (hab : a ≠ b) (x : Fin 3 → ℤ) (s : List Placed) :
    momentumDensity a x s * momentumDensity b x s + stress a b (Stress.hops (cellUnits x s)) = 0 := by
  rw [← flux_cell, flux_off_axis a b hab, mul_zero]

/-! ## The fields after a tick, by axis -/

/-- `g_b′(x) = ρ₊(x − e_b) − ρ₋(x + e_b)`: in one tick the drift on `b` is carried only along
`b`. -/
theorem momentum_tick_axis (b : Fin 3) (x : Fin 3 → ℤ) (s : List Placed) :
    momentumDensity b x (advance s) = fwd b (below b x) s - bwd b (above b x) s := by
  rw [momentum_tick]; exact sum_hops_comp b (fun h => hopDensity h (back h x) s)

/-- `ρ′(x) = Σ_b [ρ₊(x − e_b) + ρ₋(x + e_b)]`. -/
theorem density_tick_axes (x : Fin 3 → ℤ) (s : List Placed) :
    density x (advance s)
      = (fwd 0 (below 0 x) s + bwd 0 (above 0 x) s) + (fwd 1 (below 1 x) s + bwd 1 (above 1 x) s)
        + (fwd 2 (below 2 x) s + bwd 2 (above 2 x) s) := by
  rw [density_tick]; exact sum_hops (fun h => hopDensity h (back h x) s)

/-! ## Identity E -/

/-- THE LATTICE EQUATION FOR THE DRIFT:
`2·(g_b′(x) − g_b(x)) = [Π_bb(x − e_b) − Π_bb(x + e_b)] + [g_b(x − e_b) − 2·g_b(x) + g_b(x + e_b)]`. -/
theorem momentum_equation (b : Fin 3) (x : Fin 3 → ℤ) (s : List Placed) :
    2 * (momentumDensity b x (advance s) - momentumDensity b x s)
      = (fluxDensity b b (below b x) s - fluxDensity b b (above b x) s)
        + (momentumDensity b (below b x) s - 2 * momentumDensity b x s
            + momentumDensity b (above b x) s) := by
  rw [momentum_tick_axis]
  simp only [momentum_axis, flux_axis]
  ring

/-- THE LATTICE EQUATION FOR THE COUNT:
`2·(ρ′(x) − ρ(x)) = Σ_b {[g_b(x − e_b) − g_b(x + e_b)] + [Π_bb(x − e_b) − 2·Π_bb(x) + Π_bb(x + e_b)]}`. -/
theorem count_equation (x : Fin 3 → ℤ) (s : List Placed) :
    2 * (density x (advance s) - density x s)
      = ((momentumDensity 0 (below 0 x) s - momentumDensity 0 (above 0 x) s)
          + (fluxDensity 0 0 (below 0 x) s - 2 * fluxDensity 0 0 x s + fluxDensity 0 0 (above 0 x) s))
        + ((momentumDensity 1 (below 1 x) s - momentumDensity 1 (above 1 x) s)
          + (fluxDensity 1 1 (below 1 x) s - 2 * fluxDensity 1 1 x s + fluxDensity 1 1 (above 1 x) s))
        + ((momentumDensity 2 (below 2 x) s - momentumDensity 2 (above 2 x) s)
          + (fluxDensity 2 2 (below 2 x) s - 2 * fluxDensity 2 2 x s + fluxDensity 2 2 (above 2 x) s)) := by
  rw [density_tick_axes, density_is_trace]
  simp only [momentum_axis, flux_axis]
  ring

/-- the deviation of the flux on axis `b` from a third of the count: `dev_b = 3·Π_bb − ρ` -/
def dev (b : Fin 3) (x : Fin 3 → ℤ) (s : List Placed) : ℤ := 3 * fluxDensity b b x s - density x s

/-- THE DEVIATION FORM. The pressure is a third of the count, and the deviation is carried:
`6·(g_b′ − g_b)(x) = [ρ(x − e_b) − ρ(x + e_b)] + [dev_b(x − e_b) − dev_b(x + e_b)]
  + 3·[g_b(x − e_b) − 2·g_b(x) + g_b(x + e_b)]`. -/
theorem momentum_equation_dev (b : Fin 3) (x : Fin 3 → ℤ) (s : List Placed) :
    6 * (momentumDensity b x (advance s) - momentumDensity b x s)
      = (density (below b x) s - density (above b x) s)
        + (dev b (below b x) s - dev b (above b x) s)
        + 3 * (momentumDensity b (below b x) s - 2 * momentumDensity b x s
            + momentumDensity b (above b x) s) := by
  have e := momentum_equation b x s
  rw [show (6 : ℤ) * (momentumDensity b x (advance s) - momentumDensity b x s)
      = 3 * (2 * (momentumDensity b x (advance s) - momentumDensity b x s)) by ring, e]
  simp only [dev]
  ring

/-- THE TIE TO THE FLUX AT A CELL. With `ρ·Π_bb = g_b·g_b + stress` at the two neighbours
(`LocalBalance.flux_cell`), the lattice equation for the drift, cleared of both neighbours'
counts, splits the flux into advection and stress. -/
theorem momentum_equation_stress (b : Fin 3) (x : Fin 3 → ℤ) (s : List Placed) :
    2 * density (below b x) s * density (above b x) s
        * (momentumDensity b x (advance s) - momentumDensity b x s)
      = density (above b x) s
          * (momentumDensity b (below b x) s * momentumDensity b (below b x) s
              + stress b b (Stress.hops (cellUnits (below b x) s)))
        - density (below b x) s
          * (momentumDensity b (above b x) s * momentumDensity b (above b x) s
              + stress b b (Stress.hops (cellUnits (above b x) s)))
        + density (below b x) s * density (above b x) s
          * (momentumDensity b (below b x) s - 2 * momentumDensity b x s
              + momentumDensity b (above b x) s) := by
  have e := momentum_equation b x s
  rw [← flux_cell b b (below b x) s, ← flux_cell b b (above b x) s]
  rw [show 2 * density (below b x) s * density (above b x) s
        * (momentumDensity b x (advance s) - momentumDensity b x s)
      = density (below b x) s * density (above b x) s
        * (2 * (momentumDensity b x (advance s) - momentumDensity b x s)) by ring, e]
  ring

end LatticeEquation
end Physics
end InformationTheory
