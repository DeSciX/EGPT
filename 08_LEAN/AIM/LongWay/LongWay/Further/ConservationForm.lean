-- EGPT — Electronic Graph Paper Theory
-- Copyright (C) 2026 Essam Abadir
-- Licensed under the DeSciX Community Source Code License (DCSL) v1.0.
-- See LICENSE and DeSciX_Community_License_v1.pdf in the repository root.
-- Provided WITHOUT ANY WARRANTY. See the DCSL for details.

module

public import LongWay.Fluid.LatticeEquation

/-!
# The grid's law in the textbook's conservation form, with the whole flux tensor

The textbook writes the momentum law as: the change of the drift on axis `b` is minus the sum over
ALL three axes `a` of the difference of the flux `Π_ab` across the cell, plus the viscous term, with
`Π_ab = g_a·g_b/ρ + stress_ab`. Here the compiled law of the grid
(`LatticeEquation.momentum_equation`) is read in exactly that form, term for term, over the units
of one cell (a list of placed units `s`, every population), and the stress law is read on the
cubic sample of depth `t` (`CubicSample`), taken whole.

* (Y1) `off_diagonal_zero`: a hop names one axis, so `comp a h · comp b h = 0` for `a ≠ b`
  (`Stress.comp_mul_comp`) and the off-diagonal flux is zero at every cell for every population
  (`LatticeEquation.flux_off_axis`).
* (Y2) `conservation_form`: `2·(g_b′ − g_b)(x) = Σ_a [Π_ab(x − e_a) − Π_ab(x + e_a)] +
  [g_b(x − e_b) − 2·g_b(x) + g_b(x + e_b)]`, the sum over the three axes written out; the two
  terms with `a ≠ b` are zero by (Y1) and the one with `a = b` is the compiled law's.
* (Y3) `cross_term_balanced`, `diagonal_flux`, `diagonal_stress_trace`: at a cell, `ρ·Π_ab =
  g_a·g_b + stress_ab` (`LocalBalance.flux_cell`); for `a ≠ b` the cell's shear stress is exactly
  `−g_a·g_b` (`Stress.one_cell_shear`), so `ρ·Π_ab = g_a·g_b + (−g_a·g_b) = 0`: the advective cross
  term is present and the cell's own shear is its exact negative. On the diagonal
  `ρ·Π_bb = g_b² + stress_bb`, and the three diagonal stresses add to the rest part
  `N² − |D|²` of the cell's hops (`Stress.stress_trace`, `FluidLaw.pressure_rest_energy`).
* (Y4) `stress_law`: on the sample of depth `t` the response of the stress to a push `A` is
  `cubicForm η ζ κ A a b = η·(A_ab + A_ba) + δ_ab·(ζ·tr A + κ·A_aa)` (by definition, `rfl`), the
  textbook's Newtonian stress (the first two terms) and one further term. The drift push
  (`PushResponse.first_order_after`) reads `(η, ζ, κ) = (12·N², 0, 0)` with `N = 6^t`; the
  reweighting push (`CubicSample.response_cubic`) reads `(S22, S22, S2)`, with
  `3·S2 = t·6^t`, `9·S22 = t·(t − 1)·6^t` and `(t − 1)·S2 = 3·S22` (`CubicSample.rate`), and it
  is of Newtonian form exactly when `S2 = 0` (`ViscousResponse.newtonian_iff`).

SHOWN: the conservation form with the whole flux tensor, the advective cross term present and
exactly balanced by the cell's shear, the stress law with its exact coefficients at depth `t`.
NOT claimed: that the stress law is the Newtonian one at every depth (it is Newtonian plus the
stated term `δ_ab·κ·A_aa`, with `κ = S2` for the reweighting push), or anything about real fields.

Every statement is an identity in `ℤ`. No inequality, limit or real number is used, and no
statement here uses `Classical.choice`.

## Main statements
* `ConservationForm.off_diagonal_zero` — (Y1).
* `ConservationForm.conservation_form` — (Y2).
* `ConservationForm.cross_term_balanced`, `diagonal_flux`, `diagonal_stress_trace` — (Y3).
* `ConservationForm.stress_law` — (Y4).
-/

@[expose] public section

namespace InformationTheory
namespace Physics
namespace ConservationForm

open TwoReadings MassShell Stress LocalBalance LatticeEquation ViscousResponse PushResponse

/-! ## (Y1) The off-diagonal flux is zero at every cell -/

/-- (Y1) A HOP NAMES ONE AXIS: off the diagonal its two readings multiply to zero, and the flux
`Π_ab` is zero at every cell, for every population. -/
theorem off_diagonal_zero (a b : Fin 3) (hab : a ≠ b) :
    (∀ h : Hop, comp a h * comp b h = 0)
      ∧ ∀ (x : Fin 3 → ℤ) (s : List Placed), fluxDensity a b x s = 0 :=
  ⟨comp_mul_comp a b hab, flux_off_axis a b hab⟩

/-! ## (Y2) The conservation form with the whole tensor -/

/-- (Y2) THE CONSERVATION FORM WITH THE WHOLE FLUX TENSOR:
`2·(g_b′ − g_b)(x) = Σ_a [Π_ab(x − e_a) − Π_ab(x + e_a)] + [g_b(x − e_b) − 2·g_b(x) + g_b(x + e_b)]`,
the sum over the three axes `a` written out. -/
theorem conservation_form (b : Fin 3) (x : Fin 3 → ℤ) (s : List Placed) :
    2 * (momentumDensity b x (advance s) - momentumDensity b x s)
      = ((fluxDensity 0 b (below 0 x) s - fluxDensity 0 b (above 0 x) s)
          + (fluxDensity 1 b (below 1 x) s - fluxDensity 1 b (above 1 x) s)
          + (fluxDensity 2 b (below 2 x) s - fluxDensity 2 b (above 2 x) s))
        + (momentumDensity b (below b x) s - 2 * momentumDensity b x s
            + momentumDensity b (above b x) s) := by
  have e := momentum_equation b x s
  revert b
  apply CubicSample.fin3_cases
  · intro e
    rw [flux_off_axis 1 0 (by decide) _ s, flux_off_axis 1 0 (by decide) _ s,
      flux_off_axis 2 0 (by decide) _ s, flux_off_axis 2 0 (by decide) _ s, e]
    ring
  · intro e
    rw [flux_off_axis 0 1 (by decide) _ s, flux_off_axis 0 1 (by decide) _ s,
      flux_off_axis 2 1 (by decide) _ s, flux_off_axis 2 1 (by decide) _ s, e]
    ring
  · intro e
    rw [flux_off_axis 0 2 (by decide) _ s, flux_off_axis 0 2 (by decide) _ s,
      flux_off_axis 1 2 (by decide) _ s, flux_off_axis 1 2 (by decide) _ s, e]
    ring

/-! ## (Y3) The advection term, present and balanced -/

/-- (Y3) OFF THE DIAGONAL, at a cell: `ρ·Π_ab = g_a·g_b + stress_ab`, the cell's shear stress is
exactly `−g_a·g_b`, so `ρ·Π_ab = g_a·g_b + (−g_a·g_b) = 0`. -/
theorem cross_term_balanced (a b : Fin 3) (hab : a ≠ b) (x : Fin 3 → ℤ) (s : List Placed) :
    stress a b (Stress.hops (cellUnits x s)) = -(momentumDensity a x s * momentumDensity b x s)
      ∧ density x s * fluxDensity a b x s
        = momentumDensity a x s * momentumDensity b x s
          + -(momentumDensity a x s * momentumDensity b x s)
      ∧ density x s * fluxDensity a b x s = 0 := by
  have shear : stress a b (Stress.hops (cellUnits x s))
      = -(momentumDensity a x s * momentumDensity b x s) := by
    rw [one_cell_shear a b hab, momentum_cell, momentum_cell]
  refine ⟨shear, ?_, ?_⟩
  · rw [flux_cell, shear]
  · rw [flux_off_axis a b hab, mul_zero]

/-- (Y3) ON THE DIAGONAL, at a cell: `ρ·Π_bb = g_b² + stress_bb` -/
theorem diagonal_flux (b : Fin 3) (x : Fin 3 → ℤ) (s : List Placed) :
    density x s * fluxDensity b b x s
      = momentumDensity b x s * momentumDensity b x s + stress b b (Stress.hops (cellUnits x s)) :=
  flux_cell b b x s

/-- (Y3) the three diagonal stresses of the cell add to its rest part: `N² − |D|²` of its hops -/
theorem diagonal_stress_trace (x : Fin 3 → ℤ) (s : List Placed) :
    stress 0 0 (Stress.hops (cellUnits x s)) + stress 1 1 (Stress.hops (cellUnits x s))
        + stress 2 2 (Stress.hops (cellUnits x s))
      = within (Stress.hops (cellUnits x s))
    ∧ stress 0 0 (Stress.hops (cellUnits x s)) + stress 1 1 (Stress.hops (cellUnits x s))
        + stress 2 2 (Stress.hops (cellUnits x s))
      = ((Stress.hops (cellUnits x s)).length : ℤ) * (Stress.hops (cellUnits x s)).length
        - driftSq (Stress.hops (cellUnits x s)) :=
  ⟨stress_trace _, FluidLaw.pressure_rest_energy _⟩

/-! ## (Y4) The stress law at every depth -/

/-- (Y4) THE STRESS LAW, EXACT, AT EVERY DEPTH `t`. The response form is the Newtonian stress plus
one term; the drift push reads `(12·N², 0, 0)`, `N = 6^t`; the reweighting push reads
`(S22, S22, S2)` with `3·S2 = t·6^t`, `9·S22 = t·(t − 1)·6^t`, `(t − 1)·S2 = 3·S22`; it is of
Newtonian form exactly when `S2 = 0`. -/
theorem stress_law (t : ℕ) :
    (∀ (η ζ κ : ℤ) (A : Fin 3 → Fin 3 → ℤ) (a b : Fin 3),
      cubicForm η ζ κ A a b = η * (A a b + A b a) + (if a = b then ζ * tr A + κ * A a a else 0))
    ∧ (∀ (A : Fin 3 → Fin 3 → ℤ) a b,
        firstOrder A a b (placedAfter t) = cubicForm (pushCoeff t) 0 0 A a b)
    ∧ pushCoeff t = 12 * (6 ^ t) * (6 ^ t)
    ∧ (∀ (A : Fin 3 → Fin 3 → ℤ) a b,
        CubicSample.response t A a b
          = cubicForm (CubicSample.S22 t) (CubicSample.S22 t) (CubicSample.S2 t) A a b)
    ∧ 3 * CubicSample.S2 t = (t : ℤ) * 6 ^ t
    ∧ 9 * CubicSample.S22 t = (t : ℤ) * ((t : ℤ) - 1) * 6 ^ t
    ∧ ((t : ℤ) - 1) * CubicSample.S2 t = 3 * CubicSample.S22 t
    ∧ ((∀ (A : Fin 3 → Fin 3 → ℤ) a b,
          cubicForm (CubicSample.S22 t) (CubicSample.S22 t) (CubicSample.S2 t) A a b
            = cubicForm (CubicSample.S22 t) (CubicSample.S22 t) 0 A a b)
        ↔ CubicSample.S2 t = 0) := by
  obtain ⟨h1, h2, h3⟩ := two_pushes t
  refine ⟨fun _ _ _ _ _ _ => rfl, h1, ?_, h2, ?_, ?_, h3,
    newtonian_iff (CubicSample.S22 t) (CubicSample.S22 t) (CubicSample.S2 t)⟩
  · rw [pushCoeff, CubicSample.count_eq]
  · rw [← CubicSample.count_eq]; exact CubicSample.three_S2 0 t
  · rw [← CubicSample.count_eq]; exact CubicSample.nine_S22 (a := 0) (b := 1) (by decide) t

end ConservationForm
end Physics
end InformationTheory
