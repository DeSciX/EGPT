-- EGPT — Electronic Graph Paper Theory
-- Copyright (C) 2026 Essam Abadir
-- Licensed under the DeSciX Community Source Code License (DCSL) v1.0.
-- See LICENSE and DeSciX_Community_License_v1.pdf in the repository root.
-- Provided WITHOUT ANY WARRANTY. See the DCSL for details.

module

public import LongWay.Fluid.Window

/-!
# The fluid law one level up: a field over all the cells

The population is the channels of the whole grid, `(Fin 3 → ℤ) × Hop`: a cell with a hop. A
STATE of the whole unbounded grid is a `Field := (Fin 3 → ℤ) → Hop → Bool`, which channels are
occupied: one unit to a channel is what a state is. Its readings at a cell `x` on an axis `b` are
the forward and back occupations `ρ₊ = bit (φ x (b, true))`, `ρ₋ = bit (φ x (b, false))`
(`fwdF`, `bwdF`), the drift `g = ρ₊ − ρ₋` (`driftF`), the flux `Π = ρ₊ + ρ₋` (`fluxF`) and the
count `ρ = Π₀ + Π₁ + Π₂` (`countF`).

* (F1) `tick`, `tickEquiv`: the tick carries the occupant of channel `(x, h)` to the cell `x + e_h`,
  so `(tick φ) x h = φ (x − e_h) h` (`LocalBalance.back`); on an axis,
  `(tick φ) x (b, true) = φ (below b x) (b, true)` and `(tick φ) x (b, false) = φ (above b x) (b, false)`
  (`tick_fwd`, `tick_bwd`, by `rfl`). It is a bijection of fields, its inverse the tick with the
  directions exchanged (`untick`).
* (F2) `drift_equation`, `flux_equation`, `count_equation`: at every cell and axis,
  `2·(g′ − g)(x) = [Π(x − e_b) − Π(x + e_b)] + [g(x − e_b) − 2·g(x) + g(x + e_b)]`, the flux's
  equation with `g` and `Π` exchanged, and the count's; `field_channels`, `flux_pairs`: every
  channel equals its own square, so `Π = g² + 2·ρ₊·ρ₋`.
* (F4) `window_drift`, `window_flux`, `two_runs_drift`, `two_runs_flux`: for the run of `n` cells
  along `b` (`Window.run`) the field's drift and flux added over the run change in one tick by the
  two wall terms only; a shared wall enters two neighbouring runs with opposite signs.
* (F3) `placed`, `restrict_hop`, `restrict_out`, `restrict_channels`, `restrict_drift`,
  `restrict_flux`, `restrict_tick_hop`, `tie_momentum`, `tie_flux`: for a list `w` of cells with no
  repeats, `placed φ w` is the list of the placed units of `φ` on `w`; on it the compiled channel
  reading at a cell of `w` is the field's bit (`hopDensity h y (placed φ w) = bit (φ y h)`) and `0`
  off `w`, exclusion by channel holds, and on a cell whose two neighbours along `b` are in `w` the
  compiled `LatticeEquation.momentum_equation` (and `Channels.flux_equation`) on `placed φ w` and
  (F2) are one statement, rewritten one into the other (`tie_momentum`, `tie_flux`;
  `field_law_from_compiled` reads (F2) off the compiled law through the tie).
* (F5) THE LEVEL. `Field` is, by currying, `(Fin 3 → ℤ) × Hop → Bool`: a Bool-valued reading on
  the channels, the `powerset` step of `TypeTheoryConstructible` (in `EGPTNumberSystem`) over the
  channels, as `Nat_L (n + 1) = Nat_L n → Bool` is over `Nat_L n`. The statement
  `TypeTheoryConstructible Field` is not made here: `EGPTNumberSystem` is not a module and imports
  `Mathlib.Analysis.Real.Cardinality` (Mathlib's reals), so it cannot be imported by this module
  or, under the no-reals rule, by a transport file; and no Equiv between the channels and
  `EntropyNat` is on the books (one needs `ℤ ≃ ℕ` and a pairing of `ℕ` with itself, carried to
  `(Fin 3 → ℤ) × Hop`).

No limit, real number or derivative is used. No statement here uses `Classical.choice`.

## Main statements
* `FieldLevel.tickEquiv` — (F1).
* `FieldLevel.drift_equation`, `flux_equation`, `count_equation`, `flux_pairs` — (F2).
* `FieldLevel.window_drift`, `window_flux`, `two_runs_drift`, `two_runs_flux` — (F4).
* `FieldLevel.restrict_hop`, `restrict_channels`, `restrict_drift`, `restrict_flux`,
  `tie_momentum`, `tie_flux`, `field_law_from_compiled` — (F3).
-/

@[expose] public section

namespace InformationTheory
namespace Physics
namespace FieldLevel

open TwoReadings MassShell Stress LocalBalance LatticeEquation Channels Window InverseSquare

/-! ## (F1) The tick on a field -/

/-- the tick: the occupant of channel `(x − e_h, h)` stands in channel `(x, h)` after it -/
def tick (φ : Field) : Field := fun x h => φ (back h x) h

/-- the tick with the directions exchanged -/
def untick (φ : Field) : Field := fun x h => φ (back (h.1, !h.2) x) h

theorem tick_fwd (φ : Field) (b : Fin 3) (x : Fin 3 → ℤ) :
    tick φ x (b, true) = φ (below b x) (b, true) := rfl

theorem tick_bwd (φ : Field) (b : Fin 3) (x : Fin 3 → ℤ) :
    tick φ x (b, false) = φ (above b x) (b, false) := rfl

/-- the hop with its direction exchanged reads the opposite step on every axis -/
theorem comp_flip : ∀ (b i : Fin 3) (d : Bool), comp i (b, !d) = - comp i (b, d) := by
  decide

theorem back_flip_back (h : Hop) (x : Fin 3 → ℤ) : back (h.1, !h.2) (back h x) = x := by
  obtain ⟨b, d⟩ := h
  funext i
  show x i - comp i (b, d) - comp i (b, !d) = x i
  rw [comp_flip]; ring

theorem back_back_flip (h : Hop) (x : Fin 3 → ℤ) : back h (back (h.1, !h.2) x) = x := by
  obtain ⟨b, d⟩ := h
  funext i
  show x i - comp i (b, !d) - comp i (b, d) = x i
  rw [comp_flip]; ring

/-- (F1) THE TICK IS A BIJECTION OF FIELDS; its inverse is the tick with the directions
exchanged. -/
def tickEquiv : Field ≃ Field where
  toFun := tick
  invFun := untick
  left_inv φ := funext fun x => funext fun h => by
    show φ (back h (back (h.1, !h.2) x)) h = φ x h
    rw [back_back_flip]
  right_inv φ := funext fun x => funext fun h => by
    show φ (back (h.1, !h.2) (back h x)) h = φ x h
    rw [back_flip_back]

/-! ## (F2) The law at the field's level -/

/-- `ρ₊(x)`: the forward channel on `b` at `x` -/
def fwdF (φ : Field) (b : Fin 3) (x : Fin 3 → ℤ) : ℤ := bit (φ x (b, true))

/-- `ρ₋(x)`: the back channel on `b` at `x` -/
def bwdF (φ : Field) (b : Fin 3) (x : Fin 3 → ℤ) : ℤ := bit (φ x (b, false))

/-- `g_b(x) = ρ₊ − ρ₋` -/
def driftF (φ : Field) (b : Fin 3) (x : Fin 3 → ℤ) : ℤ := fwdF φ b x - bwdF φ b x

/-- `Π_bb(x) = ρ₊ + ρ₋` -/
def fluxF (φ : Field) (b : Fin 3) (x : Fin 3 → ℤ) : ℤ := fwdF φ b x + bwdF φ b x

/-- `ρ(x) = Π₀₀ + Π₁₁ + Π₂₂` -/
def countF (φ : Field) (x : Fin 3 → ℤ) : ℤ := fluxF φ 0 x + fluxF φ 1 x + fluxF φ 2 x

theorem fwdF_tick (φ : Field) (b : Fin 3) (x : Fin 3 → ℤ) :
    fwdF (tick φ) b x = fwdF φ b (below b x) := rfl

theorem bwdF_tick (φ : Field) (b : Fin 3) (x : Fin 3 → ℤ) :
    bwdF (tick φ) b x = bwdF φ b (above b x) := rfl

/-- (F2) THE DRIFT'S LAW AT THE FIELD'S LEVEL:
`2·(g′ − g)(x) = [Π(x − e_b) − Π(x + e_b)] + [g(x − e_b) − 2·g(x) + g(x + e_b)]`. -/
theorem drift_equation (φ : Field) (b : Fin 3) (x : Fin 3 → ℤ) :
    2 * (driftF (tick φ) b x - driftF φ b x)
      = (fluxF φ b (below b x) - fluxF φ b (above b x))
        + (driftF φ b (below b x) - 2 * driftF φ b x + driftF φ b (above b x)) := by
  simp only [driftF, fluxF, fwdF_tick, bwdF_tick]
  ring

/-- (F2) THE FLUX'S LAW AT THE FIELD'S LEVEL:
`2·(Π′ − Π)(x) = [g(x − e_b) − g(x + e_b)] + [Π(x − e_b) − 2·Π(x) + Π(x + e_b)]`. -/
theorem flux_equation (φ : Field) (b : Fin 3) (x : Fin 3 → ℤ) :
    2 * (fluxF (tick φ) b x - fluxF φ b x)
      = (driftF φ b (below b x) - driftF φ b (above b x))
        + (fluxF φ b (below b x) - 2 * fluxF φ b x + fluxF φ b (above b x)) := by
  simp only [driftF, fluxF, fwdF_tick, bwdF_tick]
  ring

/-- (F2) THE COUNT'S LAW AT THE FIELD'S LEVEL:
`2·(ρ′ − ρ)(x) = Σ_b {[g_b(x − e_b) − g_b(x + e_b)] + [Π_bb(x − e_b) − 2·Π_bb(x) + Π_bb(x + e_b)]}`. -/
theorem count_equation (φ : Field) (x : Fin 3 → ℤ) :
    2 * (countF (tick φ) x - countF φ x)
      = ((driftF φ 0 (below 0 x) - driftF φ 0 (above 0 x))
          + (fluxF φ 0 (below 0 x) - 2 * fluxF φ 0 x + fluxF φ 0 (above 0 x)))
        + ((driftF φ 1 (below 1 x) - driftF φ 1 (above 1 x))
          + (fluxF φ 1 (below 1 x) - 2 * fluxF φ 1 x + fluxF φ 1 (above 1 x)))
        + ((driftF φ 2 (below 2 x) - driftF φ 2 (above 2 x))
          + (fluxF φ 2 (below 2 x) - 2 * fluxF φ 2 x + fluxF φ 2 (above 2 x))) := by
  simp only [countF, driftF, fluxF, fwdF_tick, bwdF_tick]
  ring

/-- one unit to a channel: every channel reading of a field equals its own square -/
theorem field_channels (φ : Field) (h : Hop) (x : Fin 3 → ℤ) :
    bit (φ x h) * bit (φ x h) = bit (φ x h) := bit_sq (φ x h)

/-- the flux is the drift squared plus twice the head-on pairs: `Π = g² + 2·ρ₊·ρ₋` -/
theorem flux_pairs (φ : Field) (b : Fin 3) (x : Fin 3 → ℤ) :
    fluxF φ b x = driftF φ b x * driftF φ b x + 2 * (fwdF φ b x * bwdF φ b x) := by
  rw [driftF, fluxF,
    show (fwdF φ b x - bwdF φ b x) * (fwdF φ b x - bwdF φ b x) + 2 * (fwdF φ b x * bwdF φ b x)
      = fwdF φ b x * fwdF φ b x + bwdF φ b x * bwdF φ b x by ring]
  rw [fwdF, bwdF, bit_sq, bit_sq]

/-! ## (F4) The window law at the field's level -/

/-- the field's drift on `b` added over a window -/
def windowDriftF (φ : Field) (b : Fin 3) (w : List (Fin 3 → ℤ)) : ℤ :=
  TwoReadings.sum (fun y => driftF φ b y) w

/-- the field's flux on `b` added over a window -/
def windowFluxF (φ : Field) (b : Fin 3) (w : List (Fin 3 → ℤ)) : ℤ :=
  TwoReadings.sum (fun y => fluxF φ b y) w

/-- the drift carried across the wall before `y`: `ρ₊(y − e_b) + ρ₋(y)` -/
def wallDriftF (φ : Field) (b : Fin 3) (y : Fin 3 → ℤ) : ℤ := fwdF φ b (below b y) + bwdF φ b y

/-- the count carried across the wall before `y`: `ρ₊(y − e_b) − ρ₋(y)` -/
def wallFluxF (φ : Field) (b : Fin 3) (y : Fin 3 → ℤ) : ℤ := fwdF φ b (below b y) - bwdF φ b y

/-- (F4) THE RUN'S DRIFT AT THE FIELD'S LEVEL: over one tick the drift on `b` of the run of `n`
cells from `x` changes by its two wall terms only. -/
theorem window_drift (φ : Field) (b : Fin 3) : ∀ (n : ℕ) (x : Fin 3 → ℤ),
    windowDriftF (tick φ) b (run b n x) - windowDriftF φ b (run b n x)
      = wallDriftF φ b x - wallDriftF φ b (walk b n x)
  | 0, x => by
      show (0 : ℤ) - 0 = wallDriftF φ b x - wallDriftF φ b x; ring
  | n + 1, x => by
      have ih := window_drift φ b n (above b x)
      show (driftF (tick φ) b x + windowDriftF (tick φ) b (run b n (above b x)))
          - (driftF φ b x + windowDriftF φ b (run b n (above b x)))
        = wallDriftF φ b x - wallDriftF φ b (walk b n (above b x))
      rw [show (driftF (tick φ) b x + windowDriftF (tick φ) b (run b n (above b x)))
          - (driftF φ b x + windowDriftF φ b (run b n (above b x)))
          = (driftF (tick φ) b x - driftF φ b x)
            + (windowDriftF (tick φ) b (run b n (above b x)) - windowDriftF φ b (run b n (above b x)))
          by ring, ih]
      simp only [wallDriftF, driftF, fwdF_tick, bwdF_tick, below_above]
      ring

/-- (F4) THE RUN'S FLUX AT THE FIELD'S LEVEL: over one tick the flux on `b` of the run of `n`
cells from `x` changes by its two wall terms only. -/
theorem window_flux (φ : Field) (b : Fin 3) : ∀ (n : ℕ) (x : Fin 3 → ℤ),
    windowFluxF (tick φ) b (run b n x) - windowFluxF φ b (run b n x)
      = wallFluxF φ b x - wallFluxF φ b (walk b n x)
  | 0, x => by
      show (0 : ℤ) - 0 = wallFluxF φ b x - wallFluxF φ b x; ring
  | n + 1, x => by
      have ih := window_flux φ b n (above b x)
      show (fluxF (tick φ) b x + windowFluxF (tick φ) b (run b n (above b x)))
          - (fluxF φ b x + windowFluxF φ b (run b n (above b x)))
        = wallFluxF φ b x - wallFluxF φ b (walk b n (above b x))
      rw [show (fluxF (tick φ) b x + windowFluxF (tick φ) b (run b n (above b x)))
          - (fluxF φ b x + windowFluxF φ b (run b n (above b x)))
          = (fluxF (tick φ) b x - fluxF φ b x)
            + (windowFluxF (tick φ) b (run b n (above b x)) - windowFluxF φ b (run b n (above b x)))
          by ring, ih]
      simp only [wallFluxF, fluxF, fwdF_tick, bwdF_tick, below_above]
      ring

/-- (F4) A SHARED WALL. The run of `m` cells from `x` and the run of `n` cells after it share the
wall before `x_m`, which enters the first run's law as `− wallDriftF(x_m)` and the second's as
`+ wallDriftF(x_m)`; their changes add to the change of the run of `m + n` cells, which has only
the two outer walls. -/
theorem two_runs_drift (φ : Field) (b : Fin 3) (m n : ℕ) (x : Fin 3 → ℤ) :
    (windowDriftF (tick φ) b (run b m x) - windowDriftF φ b (run b m x))
        + (windowDriftF (tick φ) b (run b n (walk b m x)) - windowDriftF φ b (run b n (walk b m x)))
      = windowDriftF (tick φ) b (run b (m + n) x) - windowDriftF φ b (run b (m + n) x)
    ∧ windowDriftF (tick φ) b (run b (m + n) x) - windowDriftF φ b (run b (m + n) x)
      = wallDriftF φ b x - wallDriftF φ b (walk b (m + n) x) := by
  refine ⟨?_, window_drift φ b (m + n) x⟩
  rw [window_drift, window_drift, window_drift, walk_add]; ring

/-- (F4) the same for the flux -/
theorem two_runs_flux (φ : Field) (b : Fin 3) (m n : ℕ) (x : Fin 3 → ℤ) :
    (windowFluxF (tick φ) b (run b m x) - windowFluxF φ b (run b m x))
        + (windowFluxF (tick φ) b (run b n (walk b m x)) - windowFluxF φ b (run b n (walk b m x)))
      = windowFluxF (tick φ) b (run b (m + n) x) - windowFluxF φ b (run b (m + n) x)
    ∧ windowFluxF (tick φ) b (run b (m + n) x) - windowFluxF φ b (run b (m + n) x)
      = wallFluxF φ b x - wallFluxF φ b (walk b (m + n) x) := by
  refine ⟨?_, window_flux φ b (m + n) x⟩
  rw [window_flux, window_flux, window_flux, walk_add]; ring

/-! ## (F3) Restriction to a finite list of cells is the compiled law

`Field`, `placed`, `placed_hop`, `restrict_hop`, `restrict_out` and `restrict_channels` are
declared in `Channels.lean` (namespace `FieldLevel`), where the channel and window laws take the
restriction of a field as their data. -/

/-- (F3) the compiled drift at a cell of the window is the field's drift -/
theorem restrict_drift (φ : Field) (w : List (Fin 3 → ℤ)) (hw : w.Nodup) (b : Fin 3)
    (y : Fin 3 → ℤ) (hy : y ∈ w) : momentumDensity b y (placed φ w) = driftF φ b y := by
  rw [momentum_axis, fwd, bwd, restrict_hop φ w hw _ y hy, restrict_hop φ w hw _ y hy]; rfl

/-- (F3) the compiled flux at a cell of the window is the field's flux -/
theorem restrict_flux (φ : Field) (w : List (Fin 3 → ℤ)) (hw : w.Nodup) (b : Fin 3)
    (y : Fin 3 → ℤ) (hy : y ∈ w) : fluxDensity b b y (placed φ w) = fluxF φ b y := by
  rw [flux_axis, fwd, bwd, restrict_hop φ w hw _ y hy, restrict_hop φ w hw _ y hy]; rfl

/-- (F3) THE TICK COMMUTES WITH RESTRICTION: at a cell whose source `x − e_h` is in the window,
the compiled channel after the tick is the bit of the ticked field. -/
theorem restrict_tick_hop (φ : Field) (w : List (Fin 3 → ℤ)) (hw : w.Nodup) (h : Hop)
    (x : Fin 3 → ℤ) (hx : back h x ∈ w) :
    hopDensity h x (advance (placed φ w)) = bit (tick φ x h) := by
  rw [Channels.hopDensity_tick]; exact restrict_hop φ w hw h (back h x) hx

/-- (F3) the compiled drift after the tick, at a cell whose two neighbours along `b` are in the
window, is the ticked field's drift -/
theorem restrict_drift_tick (φ : Field) (w : List (Fin 3 → ℤ)) (hw : w.Nodup) (b : Fin 3)
    (x : Fin 3 → ℤ) (hlo : below b x ∈ w) (hhi : above b x ∈ w) :
    momentumDensity b x (advance (placed φ w)) = driftF (tick φ) b x := by
  rw [momentum_tick_axis, fwd, bwd, restrict_hop φ w hw _ _ hlo, restrict_hop φ w hw _ _ hhi]; rfl

/-- (F3) the same for the flux -/
theorem restrict_flux_tick (φ : Field) (w : List (Fin 3 → ℤ)) (hw : w.Nodup) (b : Fin 3)
    (x : Fin 3 → ℤ) (hlo : below b x ∈ w) (hhi : above b x ∈ w) :
    fluxDensity b b x (advance (placed φ w)) = fluxF (tick φ) b x := by
  rw [Channels.flux_tick_axis, fwd, bwd, restrict_hop φ w hw _ _ hlo, restrict_hop φ w hw _ _ hhi]; rfl

/-- (F3) THE TIE. On a cell `x` of a window `w` with no repeats whose two neighbours along `b` are
in `w`, the compiled `LatticeEquation.momentum_equation` on the restriction `placed φ w` and the
field's drift law (F2) are one statement: each side rewrites into the other. -/
theorem tie_momentum (φ : Field) (w : List (Fin 3 → ℤ)) (hw : w.Nodup) (b : Fin 3)
    (x : Fin 3 → ℤ) (hx : x ∈ w) (hlo : below b x ∈ w) (hhi : above b x ∈ w) :
    (2 * (momentumDensity b x (advance (placed φ w)) - momentumDensity b x (placed φ w))
        = (fluxDensity b b (below b x) (placed φ w) - fluxDensity b b (above b x) (placed φ w))
          + (momentumDensity b (below b x) (placed φ w) - 2 * momentumDensity b x (placed φ w)
              + momentumDensity b (above b x) (placed φ w)))
      ↔ (2 * (driftF (tick φ) b x - driftF φ b x)
        = (fluxF φ b (below b x) - fluxF φ b (above b x))
          + (driftF φ b (below b x) - 2 * driftF φ b x + driftF φ b (above b x))) := by
  rw [restrict_drift_tick φ w hw b x hlo hhi, restrict_drift φ w hw b x hx,
    restrict_drift φ w hw b _ hlo, restrict_drift φ w hw b _ hhi,
    restrict_flux φ w hw b _ hlo, restrict_flux φ w hw b _ hhi]

/-- (F3) the tie for the flux: `Channels.flux_equation` on the restriction is the field's flux
law -/
theorem tie_flux (φ : Field) (w : List (Fin 3 → ℤ)) (hw : w.Nodup) (b : Fin 3)
    (x : Fin 3 → ℤ) (hx : x ∈ w) (hlo : below b x ∈ w) (hhi : above b x ∈ w) :
    (2 * (fluxDensity b b x (advance (placed φ w)) - fluxDensity b b x (placed φ w))
        = (momentumDensity b (below b x) (placed φ w) - momentumDensity b (above b x) (placed φ w))
          + (fluxDensity b b (below b x) (placed φ w) - 2 * fluxDensity b b x (placed φ w)
              + fluxDensity b b (above b x) (placed φ w)))
      ↔ (2 * (fluxF (tick φ) b x - fluxF φ b x)
        = (driftF φ b (below b x) - driftF φ b (above b x))
          + (fluxF φ b (below b x) - 2 * fluxF φ b x + fluxF φ b (above b x))) := by
  rw [restrict_flux_tick φ w hw b x hlo hhi, restrict_flux φ w hw b x hx,
    restrict_flux φ w hw b _ hlo, restrict_flux φ w hw b _ hhi,
    restrict_drift φ w hw b _ hlo, restrict_drift φ w hw b _ hhi]

/-- (F3) the field's drift law read off the compiled law through the tie, at a cell of the window
whose two neighbours along `b` are in it -/
theorem field_law_from_compiled (φ : Field) (w : List (Fin 3 → ℤ)) (hw : w.Nodup) (b : Fin 3)
    (x : Fin 3 → ℤ) (hx : x ∈ w) (hlo : below b x ∈ w) (hhi : above b x ∈ w) :
    2 * (driftF (tick φ) b x - driftF φ b x)
      = (fluxF φ b (below b x) - fluxF φ b (above b x))
        + (driftF φ b (below b x) - 2 * driftF φ b x + driftF φ b (above b x)) :=
  (tie_momentum φ w hw b x hx hlo hhi).mp (momentum_equation b x (placed φ w))

end FieldLevel
end Physics
end InformationTheory
