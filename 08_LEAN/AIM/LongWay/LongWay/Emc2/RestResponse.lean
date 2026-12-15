-- EGPT — Electronic Graph Paper Theory
-- Copyright (C) 2026 Essam Abadir
-- Licensed under the DeSciX Community Source Code License (DCSL) v1.0.
-- See LICENSE and DeSciX_Community_License_v1.pdf in the repository root.
-- Provided WITHOUT ANY WARRANTY. See the DCSL for details.

module

public import LongWay.Emc2.MassShell

/-!
# The mass is read from a push of the tick's hops

A body's tick is a record `t : List Hop`: one hop to an occupant. A push is a second record `t'`
of the same body with the same number of hops (the budget of the tick) and its own drifts. Every
reading is computed from the two records: the hops `N = t.length`, `N' = t'.length`, the drift
`drift a t` on axis `a`, the momentum `momentum μ a t = μ × drift`, the energy
`energy μ C t = μ × C × N`, and the part within, `within t`. The only other data are the ring's
units `μ` (momentum per hop of drift) and `C` (the speed).

A velocity is a ratio, `C × drift / hops`, so the response `I × (v' − v) = P' − P` is stated
cleared by `N × N'`:

  `I × (C·D'·N − C·D·N') = N × N' × (P' − P)`.

On two records of equal length this holds with `I × C = μ × N`, nothing assumed
(`response_holds`); a coefficient that fits it on an axis where the drift changes is forced to
`I × C = μ × N` (`coefficient_forced`); so the energy counted from the hops is `C² × I`
(`rest_energy`); in motion, `(E² − C²·|P|²) × N² = I² × within × C⁴` (`moving_mass`), the mass
squared being `I² × within / N²`, stated cleared (no square root is taken); and two pushes of one
body fit one coefficient (`probe_independent`).

On the grid the only thing that turns a hop is the wall, so the push that measures a mass is the
wall's: `WallPush.wall_mass` reads these statements on the hops of a field's walled window before
and after one walled step, and `WallPush.rest_fixture`, `moving_fixture` compute them on two such
steps.

Everything is cross-multiplied, so nothing is divided. The ring is any commutative ring in which
a nonzero factor cancels (`IsCancelMulZero`): the whole numbers, or any field.
No statement here uses `Classical.choice`.

## Main statements
* `RestResponse.response_holds` — the response holds on any push, with `I × C = μ × N`.
* `RestResponse.coefficient_forced` — a coefficient that fits the computed response is that one.
* `RestResponse.rest_energy` — at rest, `E = C² ×` the fitted coefficient.
* `RestResponse.moving_mass` — `(E² − C²·|P|²) × N² = I² × within × C⁴`, `I` the fitted coefficient.
* `RestResponse.probe_independent` — two pushes of one body fit one coefficient.
-/

@[expose] public section

namespace InformationTheory
namespace Physics
namespace RestResponse

open MassShell

variable {R : Type} [CommRing R]

/-! ## The response, on the readings of two records -/

/-- THE RESPONSE HOLDS. For a record `t` and a push `t'` with the same number of hops, on every
axis `a`, the response cleared by `N × N'` and by `C` holds with the coefficient read as
`I × C = μ × N`:
`(μ·N) × (C·D'·N − C·D·N') = C × (N·N' × (P' − P))`, with `N`, `N'`, `D`, `D'`, `P`, `P'` computed
from `t` and `t'`. -/
theorem response_holds (μ C : R) (a : Fin 3) (t t' : List Hop) (hlen : t'.length = t.length) :
    (μ * (t.length : R))
        * (C * ((drift a t' : ℤ) : R) * (t.length : R) - C * ((drift a t : ℤ) : R) * (t'.length : R))
      = C * ((t.length : R) * (t'.length : R) * (momentum μ a t' - momentum μ a t)) := by
  rw [hlen]
  simp only [momentum]
  ring

variable [IsCancelMulZero R]

/-- THE COEFFICIENT IS FORCED. For a record `t` and a push `t'` with the same number of hops, on
an axis `a` where the drift changes, any `I` that fits the response computed from the two records
satisfies `I × C = μ × N`. -/
theorem coefficient_forced (μ C I : R) (a : Fin 3) (t t' : List Hop)
    (hlen : t'.length = t.length) (hN : (t.length : R) ≠ 0)
    (hD : ((drift a t' : ℤ) : R) ≠ ((drift a t : ℤ) : R))
    (fit : I * (C * ((drift a t' : ℤ) : R) * (t.length : R)
        - C * ((drift a t : ℤ) : R) * (t'.length : R))
      = (t.length : R) * (t'.length : R) * (momentum μ a t' - momentum μ a t)) :
    I * C = μ * (t.length : R) := by
  rw [hlen] at fit
  have e : ((I * C) * (t.length : R)) * (((drift a t' : ℤ) : R) - ((drift a t : ℤ) : R))
      = ((μ * (t.length : R)) * (t.length : R)) * (((drift a t' : ℤ) : R) - ((drift a t : ℤ) : R)) := by
    calc ((I * C) * (t.length : R)) * (((drift a t' : ℤ) : R) - ((drift a t : ℤ) : R))
        = I * (C * ((drift a t' : ℤ) : R) * (t.length : R)
            - C * ((drift a t : ℤ) : R) * (t.length : R)) := by ring
      _ = (t.length : R) * (t.length : R) * (momentum μ a t' - momentum μ a t) := fit
      _ = ((μ * (t.length : R)) * (t.length : R))
            * (((drift a t' : ℤ) : R) - ((drift a t : ℤ) : R)) := by simp only [momentum]; ring
  exact mul_right_cancel₀ hN (mul_right_cancel₀ (sub_ne_zero.mpr hD) e)

/-- REST ENERGY. A record `t` at rest (its drift is zero on every axis), pushed to `t'` with the
same number of hops and a drift on axis `a`: the energy counted from the hops of `t` is `C²` times
the coefficient that fits the computed response. -/
theorem rest_energy (μ C I : R) (a : Fin 3) (t t' : List Hop)
    (hlen : t'.length = t.length) (hN : (t.length : R) ≠ 0)
    (rest : ∀ b : Fin 3, drift b t = 0) (hD : ((drift a t' : ℤ) : R) ≠ 0)
    (fit : I * (C * ((drift a t' : ℤ) : R) * (t.length : R)
        - C * ((drift a t : ℤ) : R) * (t'.length : R))
      = (t.length : R) * (t'.length : R) * (momentum μ a t' - momentum μ a t)) :
    energy μ C t = C * C * I := by
  have hD' : ((drift a t' : ℤ) : R) ≠ ((drift a t : ℤ) : R) := by
    rw [rest a, Int.cast_zero]; exact hD
  have h := coefficient_forced μ C I a t t' hlen hN hD' fit
  calc energy μ C t = C * (μ * (t.length : R)) := by simp only [energy]; ring
    _ = C * (I * C) := by rw [h]
    _ = C * C * I := by ring

/-- IN MOTION. For any record `t`, pushed to `t'` with the same number of hops and a different
drift on axis `a`, and `I` the coefficient that fits the computed response:
`(E² − C²·|P|²) × N² = I² × within t × C⁴`. The mass squared is `I² × within t / N²`; it is stated
cleared, and no square root is taken. The left side is `μ²·C²·within t × N²` by
`MassShell.mass_shell`. -/
theorem moving_mass (μ C I : R) (a : Fin 3) (t t' : List Hop)
    (hlen : t'.length = t.length) (hN : (t.length : R) ≠ 0)
    (hD : ((drift a t' : ℤ) : R) ≠ ((drift a t : ℤ) : R))
    (fit : I * (C * ((drift a t' : ℤ) : R) * (t.length : R)
        - C * ((drift a t : ℤ) : R) * (t'.length : R))
      = (t.length : R) * (t'.length : R) * (momentum μ a t' - momentum μ a t)) :
    (energy μ C t * energy μ C t
        - C * C * (momentum μ 0 t * momentum μ 0 t + momentum μ 1 t * momentum μ 1 t
            + momentum μ 2 t * momentum μ 2 t)) * ((t.length : R) * (t.length : R))
      = I * I * ((within t : ℤ) : R) * (C * C * (C * C)) := by
  have h := coefficient_forced μ C I a t t' hlen hN hD fit
  rw [mass_shell]
  calc μ * μ * (C * C) * ((within t : ℤ) : R) * ((t.length : R) * (t.length : R))
      = (μ * (t.length : R)) * (μ * (t.length : R)) * (C * C) * ((within t : ℤ) : R) := by ring
    _ = (I * C) * (I * C) * (C * C) * ((within t : ℤ) : R) := by rw [h]
    _ = I * I * ((within t : ℤ) : R) * (C * C * (C * C)) := by ring

/-- EVERY PROBE MEASURES THE SAME MASS. Two pushes `t'` (on axis `a`) and `t''` (on axis `b`) of
one record `t`, each with the same number of hops and a changed drift: the coefficients that fit
the two computed responses are one. -/
theorem probe_independent (μ C I J : R) (a b : Fin 3) (t t' t'' : List Hop) (hC : C ≠ 0)
    (hN : (t.length : R) ≠ 0)
    (hlen' : t'.length = t.length) (hD' : ((drift a t' : ℤ) : R) ≠ ((drift a t : ℤ) : R))
    (fit' : I * (C * ((drift a t' : ℤ) : R) * (t.length : R)
        - C * ((drift a t : ℤ) : R) * (t'.length : R))
      = (t.length : R) * (t'.length : R) * (momentum μ a t' - momentum μ a t))
    (hlen'' : t''.length = t.length) (hD'' : ((drift b t'' : ℤ) : R) ≠ ((drift b t : ℤ) : R))
    (fit'' : J * (C * ((drift b t'' : ℤ) : R) * (t.length : R)
        - C * ((drift b t : ℤ) : R) * (t''.length : R))
      = (t.length : R) * (t''.length : R) * (momentum μ b t'' - momentum μ b t)) :
    I = J :=
  mul_right_cancel₀ hC ((coefficient_forced μ C I a t t' hlen' hN hD' fit').trans
    (coefficient_forced μ C J b t t'' hlen'' hN hD'' fit'').symm)

end RestResponse
end Physics
end InformationTheory
