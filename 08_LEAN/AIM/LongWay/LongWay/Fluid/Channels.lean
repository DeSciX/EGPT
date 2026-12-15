-- EGPT — Electronic Graph Paper Theory
-- Copyright (C) 2026 Essam Abadir
-- Licensed under the DeSciX Community Source Code License (DCSL) v1.0.
-- See LICENSE and DeSciX_Community_License_v1.pdf in the repository root.
-- Provided WITHOUT ANY WARRANTY. See the DCSL for details.

module

public import LongWay.Fluid.LatticeEquation
public import LongWay.Gravity.InverseSquare

/-!
# The channels: the grid's rule, and the flux closed

THE GRID'S RULE IS ONE OCCUPANT TO A CHANNEL, AND THAT IS ALL. A channel is a cell over one tick: a
cell with a hop, this cell now and that cell next, the finest partition of a sample window run
forward. A state of the grid is a field, one flip per channel (`FieldLevel.Field`); the tick carries
each channel to the next cell and is a bijection of fields (`FieldLevel.tickEquiv`), so streaming
is the whole law. There is no collision step: a collision is a coincidence (two flips both true,
as a head-on pair `ρ₊·ρ₋` on an axis of a cell, or two units moving to one cell), and it is
counted.

The population is a list of placed units (`Stress.Placed`). On an axis `b` at a cell `x` the
state is the pair `(ρ₊, ρ₋)` (`LatticeEquation.fwd`, `bwd`): the units hopping forward and back.
The drift and the flux are the same pair in other dress: `g = ρ₊ − ρ₋`, `Π = ρ₊ + ρ₋`.

THE FLUX EQUATION. A tick carries every hop class along its own hop
(`hopDensity_tick`: `ρ_h′(x) = ρ_h(x − e_h)`), so beside `LatticeEquation.momentum_equation`

  `2·(Π′(x) − Π(x)) = [g(x − e_b) − g(x + e_b)] + [Π(x − e_b) − 2·Π(x) + Π(x + e_b)]`

(`flux_equation`), and on each axis the pair `(g, Π)` is carried by the tick as a CLOSED system
(`closure`): `2·g′(x) = Π(below) + g(below) − Π(above) + g(above)` and
`2·Π′(x) = Π(below) + g(below) + Π(above) − g(above)`. The count's equation is the sum of the
three flux equations (`count_is_flux_sum`).

THE STATE. A channel is a cell with a hop. A state of the whole grid is a field
`FieldLevel.Field` (one Bool to a channel); `FieldLevel.placed φ w` is its restriction to a window
`w` of distinct cells, the placed units of `φ` on `w`. On it every channel reading is the field's
bit (`FieldLevel.restrict_hop`), so exclusion by channel, `ρ_h(x) × ρ_h(x) = ρ_h(x)`, is a theorem
of the state (`FieldLevel.restrict_channels`), never a hypothesis.

ONE OCCUPANT TO A CHANNEL, ON THE RESTRICTION. A tick keeps it, by identity (`channels_tick`). The
flux is the drift squared plus twice the head-on pairs, `Π_bb = g_b × g_b + 2 × ρ₊ × ρ₋` (at the
field's level, `FieldLevel.flux_pairs`; over the 64 states of one cell, `CellBoard`), the stress at
the cell is `(ρ − 1)·g_b² + 2·ρ·ρ₊·ρ₋` (`stress_channels`), and after the tick
`ρ′(x)² = ρ′(x) + 2 × (the incoming pairs)` (`next_sq`): with `c_h = ρ_h(x − e_h)` the incoming
counts, the incoming pairs `Σ_{i<j} c_i·c_j` (`conflicts`) count the units that move to one cell.

A whole number equal to its own square is `0` or `1` (`idem_cases`), proved from core facts.
No statement here uses `Classical.choice`.

## Main statements
* `Channels.hopDensity_tick`, `fwd_tick`, `bwd_tick` — the hop classes through a tick.
* `Channels.flux_equation`, `closure`, `count_is_flux_sum` — (L1), the flux closed.
* `FieldLevel.Field`, `placed`, `placed_hop`, `restrict_hop`, `restrict_out`, `restrict_channels`
  — the state.
* `Channels.channels_tick`, `stress_channels`, `next_sq` — (L2), one occupant to a channel.
-/

@[expose] public section

namespace InformationTheory
namespace Physics
namespace FieldLevel

open TwoReadings MassShell Stress LocalBalance LatticeEquation InverseSquare

/-! ## The state: a field over all the cells, restricted to a window -/

/-- a state of the whole grid: which channels (a cell with a hop) are occupied -/
abbrev Field := (Fin 3 → ℤ) → Hop → Bool

/-- the placed units of `φ` at the cell `y`, one for each occupied hop of the list -/
def unitsAt (φ : Field) (y : Fin 3 → ℤ) : List Hop → List Placed
  | [] => []
  | h :: hs => cond (φ y h) ((y, h) :: unitsAt φ y hs) (unitsAt φ y hs)

/-- the placed units of `φ` on the cells of `w`, cell by cell over the six hops -/
def placed (φ : Field) : List (Fin 3 → ℤ) → List Placed
  | [] => []
  | y :: w => unitsAt φ y CubicSample.hops ++ placed φ w

theorem hopDensity_append (k : Hop) (x : Fin 3 → ℤ) (A B : List Placed) :
    hopDensity k x (A ++ B) = hopDensity k x A + hopDensity k x B :=
  TwoReadings.sum_append _ A B

theorem unitsAt_hop (φ : Field) (k : Hop) (x y : Fin 3 → ℤ) : ∀ hs : List Hop,
    hopDensity k x (unitsAt φ y hs)
      = cellInd x y * TwoReadings.sum (fun h => (atHop k (y, h) : ℤ) * bit (φ y h)) hs
  | [] => by show (0 : ℤ) = cellInd x y * 0; ring
  | h :: hs => by
      have ih := unitsAt_hop φ k x y hs
      show hopDensity k x (cond (φ y h) ((y, h) :: unitsAt φ y hs) (unitsAt φ y hs))
        = cellInd x y * ((atHop k (y, h) : ℤ) * bit (φ y h)
            + TwoReadings.sum (fun h => (atHop k (y, h) : ℤ) * bit (φ y h)) hs)
      cases e : φ y h
      · show hopDensity k x (unitsAt φ y hs)
          = cellInd x y * ((atHop k (y, h) : ℤ) * 0
            + TwoReadings.sum (fun h => (atHop k (y, h) : ℤ) * bit (φ y h)) hs)
        rw [ih]; ring
      · show (atHop k (y, h) : ℤ) * cellInd x y + hopDensity k x (unitsAt φ y hs)
          = cellInd x y * ((atHop k (y, h) : ℤ) * 1
            + TwoReadings.sum (fun h => (atHop k (y, h) : ℤ) * bit (φ y h)) hs)
        rw [ih]; ring

/-- over the six hops, the hop class `k` picks out the reading of `k` -/
theorem six_hops_pick (c : Hop → ℤ) (y : Fin 3 → ℤ) (k : Hop) :
    TwoReadings.sum (fun h => (atHop k (y, h) : ℤ) * c h) CubicSample.hops = c k := by
  rw [LatticeEquation.sum_hops]
  obtain ⟨a, d⟩ := k
  cases d <;> revert a <;> apply CubicSample.fin3_cases <;>
    simp [atHop]

/-- the compiled channel reading on the restriction is the field's bit weighed by the cell test -/
theorem placed_hop (φ : Field) (k : Hop) (x : Fin 3 → ℤ) : ∀ w : List (Fin 3 → ℤ),
    hopDensity k x (placed φ w) = TwoReadings.sum (fun z => cellInd x z * bit (φ z k)) w
  | [] => rfl
  | y :: w => by
      show hopDensity k x (unitsAt φ y CubicSample.hops ++ placed φ w)
        = cellInd x y * bit (φ y k) + TwoReadings.sum (fun z => cellInd x z * bit (φ z k)) w
      rw [hopDensity_append, unitsAt_hop, six_hops_pick (fun h => bit (φ y h)) y k,
        placed_hop φ k x w]

/-- every unit of the restriction stands on a cell of the window -/
theorem mem_unitsAt (φ : Field) (y : Fin 3 → ℤ) : ∀ (hs : List Hop) (p : Placed),
    p ∈ unitsAt φ y hs → p.1 = y
  | [], _, hp => by cases hp
  | h :: hs, p, hp => by
      cases e : φ y h
      · rw [unitsAt, e] at hp
        exact mem_unitsAt φ y hs p hp
      · rw [unitsAt, e] at hp
        rcases List.mem_cons.mp hp with q | q
        · rw [q]
        · exact mem_unitsAt φ y hs p q

/-- every unit of `placed φ w` stands on a cell of `w` -/
theorem mem_placed (φ : Field) : ∀ (w : List (Fin 3 → ℤ)) (p : Placed), p ∈ placed φ w → p.1 ∈ w
  | [], _, hp => by cases hp
  | y :: w, p, hp => by
      rcases List.mem_append.mp hp with q | q
      · rw [mem_unitsAt φ y _ p q]; exact List.mem_cons_self
      · exact List.mem_cons_of_mem y (mem_placed φ w p q)

theorem onCell_eq {x z : Fin 3 → ℤ} (h : onCell x z = true) : z = x := by
  obtain ⟨h0, h1, h2⟩ := of_decide_eq_true h
  exact funext (CubicSample.fin3_cases (fun i => z i = x i) h0 h1 h2)

theorem cellInd_ne {y z : Fin 3 → ℤ} (h : z ≠ y) : cellInd y z = 0 := by
  have e : onCell y z = false := decide_eq_false fun ⟨h0, h1, h2⟩ =>
    h (funext (CubicSample.fin3_cases (fun i => z i = y i) h0 h1 h2))
  unfold cellInd; rw [e]; rfl

theorem sum_cell_out (c : (Fin 3 → ℤ) → ℤ) (y : Fin 3 → ℤ) : ∀ w : List (Fin 3 → ℤ), y ∉ w →
    TwoReadings.sum (fun z => cellInd y z * c z) w = 0
  | [], _ => rfl
  | z :: w, hy => by
      have hz : z ≠ y := fun e => hy (List.mem_cons.mpr (Or.inl e.symm))
      have hy' : y ∉ w := fun m => hy (List.mem_cons.mpr (Or.inr m))
      show cellInd y z * c z + TwoReadings.sum (fun z => cellInd y z * c z) w = 0
      rw [cellInd_ne hz, sum_cell_out c y w hy']; ring

theorem sum_cell_in (c : (Fin 3 → ℤ) → ℤ) (y : Fin 3 → ℤ) : ∀ w : List (Fin 3 → ℤ), w.Nodup →
    y ∈ w → TwoReadings.sum (fun z => cellInd y z * c z) w = c y
  | [], _, hy => by cases hy
  | z :: w, hn, hy => by
      obtain ⟨hzw, hn'⟩ := List.nodup_cons.mp hn
      show cellInd y z * c z + TwoReadings.sum (fun z => cellInd y z * c z) w = c y
      rcases List.mem_cons.mp hy with e | e
      · subst e
        rw [cellInd_self, sum_cell_out c y w hzw]; ring
      · have hz : z ≠ y := fun ez => hzw (by rw [ez]; exact e)
        rw [cellInd_ne hz, sum_cell_in c y w hn' e]; ring

theorem sum_cell_idem (c : (Fin 3 → ℤ) → ℤ) (hc : ∀ z, c z * c z = c z) :
    ∀ w : List (Fin 3 → ℤ), w.Nodup → ∀ x : Fin 3 → ℤ,
      TwoReadings.sum (fun z => cellInd x z * c z) w * TwoReadings.sum (fun z => cellInd x z * c z) w
        = TwoReadings.sum (fun z => cellInd x z * c z) w
  | [], _, _ => rfl
  | z :: w, hn, x => by
      obtain ⟨hzw, hn'⟩ := List.nodup_cons.mp hn
      show (cellInd x z * c z + TwoReadings.sum (fun z => cellInd x z * c z) w)
          * (cellInd x z * c z + TwoReadings.sum (fun z => cellInd x z * c z) w)
        = cellInd x z * c z + TwoReadings.sum (fun z => cellInd x z * c z) w
      cases e : onCell x z
      · have zero : cellInd x z = 0 := by unfold cellInd; rw [e]; rfl
        rw [zero, zero_mul, zero_add, sum_cell_idem c hc w hn' x]
      · have ez : z = x := onCell_eq e
        have one : cellInd x z = 1 := by rw [cellInd, e]; rfl
        have hx : x ∉ w := fun m => hzw (by rw [ez]; exact m)
        rw [one, sum_cell_out c x w hx, one_mul, add_zero, hc]

/-- THE RESTRICTION'S CHANNEL AT A CELL OF THE WINDOW IS THE FIELD'S BIT:
for `w` with no repeats and `y ∈ w`, `hopDensity h y (placed φ w) = bit (φ y h)`. -/
theorem restrict_hop (φ : Field) (w : List (Fin 3 → ℤ)) (hw : w.Nodup) (h : Hop)
    (y : Fin 3 → ℤ) (hy : y ∈ w) : hopDensity h y (placed φ w) = bit (φ y h) := by
  rw [placed_hop]; exact sum_cell_in (fun z => bit (φ z h)) y w hw hy

/-- off the window the restriction is empty -/
theorem restrict_out (φ : Field) (w : List (Fin 3 → ℤ)) (h : Hop) (y : Fin 3 → ℤ) (hy : y ∉ w) :
    hopDensity h y (placed φ w) = 0 := by
  rw [placed_hop]; exact sum_cell_out (fun z => bit (φ z h)) y w hy

/-- EXCLUSION BY CHANNEL HOLDS ON THE RESTRICTION, at every cell: a theorem of the state, never a
hypothesis -/
theorem restrict_channels (φ : Field) (w : List (Fin 3 → ℤ)) (hw : w.Nodup) :
    ∀ h y, hopDensity h y (placed φ w) * hopDensity h y (placed φ w) = hopDensity h y (placed φ w) :=
  fun h y => by
    rw [placed_hop]
    exact sum_cell_idem (fun z => bit (φ z h)) (fun z => bit_sq (φ z h)) w hw y

end FieldLevel

namespace Channels

open TwoReadings MassShell Stress LocalBalance LatticeEquation
open FieldLevel (Field placed restrict_channels)

/-! ## Whole numbers equal to their own square -/

/-- A whole number equal to its own square is `0` or `1`. -/
theorem idem_cases {z : ℤ} (h : z * z = z) : z = 0 ∨ z = 1 := by
  rcases Decidable.em (z = 0) with hz | hz
  · exact Or.inl hz
  · refine Or.inr ?_
    have e : z * (z - 1) = z * 0 := by
      rw [show z * (z - 1) = z * z - z by ring, h]; ring
    exact Int.sub_eq_zero.mp (Int.eq_of_mul_eq_mul_left hz e)

/-! ## The hop classes through a tick -/

/-- THE HOP CLASS THROUGH A TICK: the units at `x` carrying hop `h` after the tick are those of
the channel `(x − e_h, h)` before it. -/
theorem hopDensity_tick (h : Hop) (x : Fin 3 → ℤ) (s : List Placed) :
    hopDensity h x (advance s) = hopDensity h (back h x) s := by
  rw [hopDensity, advance_eq, sum_map, hopDensity]
  refine sum_ext (fun p => ?_) s
  show atHop h p * cellInd x (moved p) = atHop h p * cellInd (back h x) p.1
  rw [cellInd_moved]
  rcases Decidable.em (p.2 = h) with hp | hp
  · rw [hp]
  · simp only [atHop, hp, ↓reduceIte, Int.zero_mul]

/-- `ρ₊′(x) = ρ₊(x − e_b)`. -/
theorem fwd_tick (b : Fin 3) (x : Fin 3 → ℤ) (s : List Placed) :
    fwd b x (advance s) = fwd b (below b x) s :=
  hopDensity_tick (b, true) x s

/-- `ρ₋′(x) = ρ₋(x + e_b)`. -/
theorem bwd_tick (b : Fin 3) (x : Fin 3 → ℤ) (s : List Placed) :
    bwd b x (advance s) = bwd b (above b x) s :=
  hopDensity_tick (b, false) x s

/-! ## (L1) The flux equation, and the closure -/

/-- `Π_bb′(x) = ρ₊(x − e_b) + ρ₋(x + e_b)`. -/
theorem flux_tick_axis (b : Fin 3) (x : Fin 3 → ℤ) (s : List Placed) :
    fluxDensity b b x (advance s) = fwd b (below b x) s + bwd b (above b x) s := by
  rw [flux_axis, fwd_tick, bwd_tick]

/-- THE FLUX EQUATION:
`2·(Π′(x) − Π(x)) = [g(x − e_b) − g(x + e_b)] + [Π(x − e_b) − 2·Π(x) + Π(x + e_b)]`. -/
theorem flux_equation (b : Fin 3) (x : Fin 3 → ℤ) (s : List Placed) :
    2 * (fluxDensity b b x (advance s) - fluxDensity b b x s)
      = (momentumDensity b (below b x) s - momentumDensity b (above b x) s)
        + (fluxDensity b b (below b x) s - 2 * fluxDensity b b x s + fluxDensity b b (above b x) s) := by
  rw [flux_tick_axis]
  simp only [momentum_axis, flux_axis]
  ring

/-- THE CLOSURE. On each axis the tick carries the pair `(g, Π)` as a closed system: the new
drift and the new flux at a cell are the old drift and flux at its two neighbours,
`2·g′(x) = Π(below) + g(below) − Π(above) + g(above)`,
`2·Π′(x) = Π(below) + g(below) + Π(above) − g(above)`. -/
theorem closure (b : Fin 3) (x : Fin 3 → ℤ) (s : List Placed) :
    2 * momentumDensity b x (advance s)
        = fluxDensity b b (below b x) s + momentumDensity b (below b x) s
          - fluxDensity b b (above b x) s + momentumDensity b (above b x) s
      ∧ 2 * fluxDensity b b x (advance s)
        = fluxDensity b b (below b x) s + momentumDensity b (below b x) s
          + fluxDensity b b (above b x) s - momentumDensity b (above b x) s := by
  refine ⟨?_, ?_⟩
  · rw [momentum_tick_axis]; simp only [momentum_axis, flux_axis]; ring
  · rw [flux_tick_axis]; simp only [momentum_axis, flux_axis]; ring

/-- The count's equation is the sum of the three flux equations: `2·(ρ′ − ρ) = Σ_b 2·(Π_bb′ − Π_bb)`,
each term given by `flux_equation`. -/
theorem count_is_flux_sum (x : Fin 3 → ℤ) (s : List Placed) :
    2 * (density x (advance s) - density x s)
      = 2 * (fluxDensity 0 0 x (advance s) - fluxDensity 0 0 x s)
        + 2 * (fluxDensity 1 1 x (advance s) - fluxDensity 1 1 x s)
        + 2 * (fluxDensity 2 2 x (advance s) - fluxDensity 2 2 x s) := by
  rw [density_is_trace x (advance s), density_is_trace x s]; ring

/-! ## (L2) Exclusion by channel -/

/-- A TICK KEEPS CHANNEL EXCLUSION: on the restriction of a field `φ` to a window `w` of distinct
cells, every channel after the tick is its own square; the units in channel `(x, h)` after the
tick are those of channel `(x − e_h, h)` before it. -/
theorem channels_tick (φ : Field) (w : List (Fin 3 → ℤ)) (hw : w.Nodup) :
    ∀ h y, hopDensity h y (advance (placed φ w)) * hopDensity h y (advance (placed φ w))
      = hopDensity h y (advance (placed φ w)) :=
  fun h y => by rw [hopDensity_tick]; exact restrict_channels φ w hw h (back h y)

/-- the flux is the drift squared plus twice the head-on pairs where the two channels are their own
squares; the field's form is `FieldLevel.flux_pairs` -/
private theorem flux_channels (b : Fin 3) (x : Fin 3 → ℤ) (s : List Placed)
    (hf : fwd b x s * fwd b x s = fwd b x s) (hb : bwd b x s * bwd b x s = bwd b x s) :
    fluxDensity b b x s
      = momentumDensity b x s * momentumDensity b x s + 2 * (fwd b x s * bwd b x s) := by
  rw [flux_axis, momentum_axis,
    show (fwd b x s - bwd b x s) * (fwd b x s - bwd b x s) + 2 * (fwd b x s * bwd b x s)
      = fwd b x s * fwd b x s + bwd b x s * bwd b x s by ring, hf, hb]

/-- THE STRESS AT A CELL ON THE DIAGONAL, on the restriction of a field `φ` to a window `w` of
distinct cells: `stress_bb = (ρ − 1)·g_b² + 2·ρ·ρ₊·ρ₋` (off the diagonal it is `−g_a·g_b`,
`LatticeEquation.cell_shear`). -/
theorem stress_channels (φ : Field) (w : List (Fin 3 → ℤ)) (hw : w.Nodup) (b : Fin 3)
    (x : Fin 3 → ℤ) :
    stress b b (Stress.hops (cellUnits x (placed φ w)))
      = (density x (placed φ w) - 1) * (momentumDensity b x (placed φ w) * momentumDensity b x (placed φ w))
        + 2 * density x (placed φ w) * (fwd b x (placed φ w) * bwd b x (placed φ w)) := by
  have e := flux_cell b b x (placed φ w)
  rw [flux_channels b x (placed φ w) (restrict_channels φ w hw (b, true) x)
    (restrict_channels φ w hw (b, false) x)] at e
  rw [show stress b b (Stress.hops (cellUnits x (placed φ w)))
      = density x (placed φ w) * (momentumDensity b x (placed φ w) * momentumDensity b x (placed φ w)
          + 2 * (fwd b x (placed φ w) * bwd b x (placed φ w)))
        - momentumDensity b x (placed φ w) * momentumDensity b x (placed φ w) by rw [e]; ring]
  ring

/-! ## Two units moving to one cell, counted -/

/-- the pairs among channel counts: `Σ_{i<j} c_i · c_j` over a list of hops -/
def conflicts (c : Hop → ℤ) : List Hop → ℤ
  | [] => 0
  | h :: H => c h * TwoReadings.sum c H + conflicts c H

theorem sum_sq_conflicts (c : Hop → ℤ) : ∀ H : List Hop,
    TwoReadings.sum c H * TwoReadings.sum c H
      = TwoReadings.sum (fun h => c h * c h) H + 2 * conflicts c H
  | [] => by simp only [TwoReadings.sum, conflicts]; ring
  | h :: H => by
      have ih := sum_sq_conflicts c H
      simp only [TwoReadings.sum, conflicts]
      rw [show (c h + TwoReadings.sum c H) * (c h + TwoReadings.sum c H)
          = c h * c h + 2 * (c h * TwoReadings.sum c H)
            + TwoReadings.sum c H * TwoReadings.sum c H by ring, ih]
      ring

/-- the six incoming channels of the cell `x`: `c_h = ρ_h(x − e_h)` -/
def incoming (x : Fin 3 → ℤ) (s : List Placed) : Hop → ℤ := fun h => hopDensity h (back h x) s

/-- the step of `next_sq` where every channel is its own square -/
private theorem next_sq_of (s : List Placed)
    (excl : ∀ h y, hopDensity h y s * hopDensity h y s = hopDensity h y s) (x : Fin 3 → ℤ) :
    density x (advance s) * density x (advance s)
      = density x (advance s) + 2 * conflicts (incoming x s) CubicSample.hops := by
  rw [density_tick]
  show TwoReadings.sum (incoming x s) CubicSample.hops * TwoReadings.sum (incoming x s) CubicSample.hops
    = TwoReadings.sum (incoming x s) CubicSample.hops + 2 * conflicts (incoming x s) CubicSample.hops
  rw [sum_sq_conflicts (incoming x s) CubicSample.hops]
  rw [sum_ext (f := fun h => incoming x s h * incoming x s h) (g := incoming x s)
    (fun h => excl h (back h x)) CubicSample.hops]

/-- THE COUNT AFTER THE TICK, SQUARED. On the restriction of a field `φ` to a window `w` of distinct
cells, `ρ′(x)² = ρ′(x) + 2 × (the incoming pairs)`. -/
theorem next_sq (φ : Field) (w : List (Fin 3 → ℤ)) (hw : w.Nodup) (x : Fin 3 → ℤ) :
    density x (advance (placed φ w)) * density x (advance (placed φ w))
      = density x (advance (placed φ w)) + 2 * conflicts (incoming x (placed φ w)) CubicSample.hops :=
  next_sq_of (placed φ w) (restrict_channels φ w hw) x

end Channels
end Physics
end InformationTheory
