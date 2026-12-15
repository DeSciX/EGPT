-- EGPT — Electronic Graph Paper Theory
-- Copyright (C) 2026 Essam Abadir
-- Licensed under the DeSciX Community Source Code License (DCSL) v1.0.
-- See LICENSE and DeSciX_Community_License_v1.pdf in the repository root.
-- Provided WITHOUT ANY WARRANTY. See the DCSL for details.

module

public import LongWay.Further.FieldConstructible
public import InformationTheory.Transport.EntropyNumber.Real

/-!
# Traditional: the law of the grid for a state that is a real number

What is stated, exactly: a state of the whole grid (`FieldLevel.Field`) is a real number across one
Equiv, `fieldEquivReal : Field ≃ ℝ`, the choice-free `FieldConstructible.fieldEquivLevelOne`
(`Field ≃ Nat_L 1`, and `Nat_L 1` is `EntropyReal` by definition) followed by the library's
`entropyRealEquivReal : EntropyReal ≃ ℝ`. That last Equiv is built from an equality of cardinals by
`Classical.choice`, so every statement here prints `Classical.choice`; this file is in the standard dress
(`Traditional/`), outside the core.

* (C4a) `fieldEquivReal`.
* (C4b) `tickReal : ℝ ≃ ℝ`, the tick conjugated by `fieldEquivReal`: a bijection of the reals with
  `tickReal (fieldEquivReal φ) = fieldEquivReal (tick φ)` (`tickReal_conj`).
* (C4c) the readings of a real state `r` are the readings of the field `fieldEquivReal.symm r`
  (`driftR`, `fluxR`, `countR`, `windowDriftR`, `wallDriftR`), and the drift, flux and count laws
  and the run's law hold for `r` with `tickReal` in place of `tick`, exactly, each the field's
  statement rewritten by `Equiv.symm_apply_apply`.

No derivative, limit, filter or estimate is used; nothing here is a differential equation in
Mathlib's sense. It is the exact difference law of the grid, read on a real number through the Equiv.
-/

@[expose] public section

namespace InformationTheory
namespace Physics
namespace FieldReal

open MassShell LatticeEquation Window FieldLevel FieldConstructible

/-- (C4a) THE STATE IS A REAL NUMBER -/
noncomputable def fieldEquivReal : Field ≃ ℝ :=
  (fieldEquivLevelOne : Field ≃ EntropyReal).trans entropyRealEquivReal

/-- (C4b) THE TICK ON THE REALS -/
noncomputable def tickReal : ℝ ≃ ℝ :=
  fieldEquivReal.symm.trans (tickEquiv.trans fieldEquivReal)

theorem tickReal_conj (φ : Field) : tickReal (fieldEquivReal φ) = fieldEquivReal (tick φ) := by
  show fieldEquivReal (tickEquiv (fieldEquivReal.symm (fieldEquivReal φ))) = fieldEquivReal (tick φ)
  rw [Equiv.symm_apply_apply]
  rfl

theorem tickReal_read (r : ℝ) : fieldEquivReal.symm (tickReal r) = tick (fieldEquivReal.symm r) := by
  show fieldEquivReal.symm (fieldEquivReal (tickEquiv (fieldEquivReal.symm r))) = _
  rw [Equiv.symm_apply_apply]
  rfl

/-! ## (C4c) The law on the reals -/

/-- the drift of a real state -/
noncomputable def driftR (r : ℝ) (b : Fin 3) (x : Fin 3 → ℤ) : ℤ := driftF (fieldEquivReal.symm r) b x
/-- the flux of a real state -/
noncomputable def fluxR (r : ℝ) (b : Fin 3) (x : Fin 3 → ℤ) : ℤ := fluxF (fieldEquivReal.symm r) b x
/-- the count of a real state -/
noncomputable def countR (r : ℝ) (x : Fin 3 → ℤ) : ℤ := countF (fieldEquivReal.symm r) x
/-- the drift of a real state added over a list of cells -/
noncomputable def windowDriftR (r : ℝ) (b : Fin 3) (w : List (Fin 3 → ℤ)) : ℤ :=
  windowDriftF (fieldEquivReal.symm r) b w
/-- the wall term of a real state -/
noncomputable def wallDriftR (r : ℝ) (b : Fin 3) (y : Fin 3 → ℤ) : ℤ :=
  wallDriftF (fieldEquivReal.symm r) b y

theorem drift_equation_real (r : ℝ) (b : Fin 3) (x : Fin 3 → ℤ) :
    2 * (driftR (tickReal r) b x - driftR r b x)
      = (fluxR r b (below b x) - fluxR r b (above b x))
        + (driftR r b (below b x) - 2 * driftR r b x + driftR r b (above b x)) := by
  unfold driftR fluxR; rw [tickReal_read]; exact drift_equation _ b x

theorem flux_equation_real (r : ℝ) (b : Fin 3) (x : Fin 3 → ℤ) :
    2 * (fluxR (tickReal r) b x - fluxR r b x)
      = (driftR r b (below b x) - driftR r b (above b x))
        + (fluxR r b (below b x) - 2 * fluxR r b x + fluxR r b (above b x)) := by
  unfold driftR fluxR; rw [tickReal_read]; exact flux_equation _ b x

theorem count_equation_real (r : ℝ) (x : Fin 3 → ℤ) :
    2 * (countR (tickReal r) x - countR r x)
      = ((driftR r 0 (below 0 x) - driftR r 0 (above 0 x))
          + (fluxR r 0 (below 0 x) - 2 * fluxR r 0 x + fluxR r 0 (above 0 x)))
        + ((driftR r 1 (below 1 x) - driftR r 1 (above 1 x))
          + (fluxR r 1 (below 1 x) - 2 * fluxR r 1 x + fluxR r 1 (above 1 x)))
        + ((driftR r 2 (below 2 x) - driftR r 2 (above 2 x))
          + (fluxR r 2 (below 2 x) - 2 * fluxR r 2 x + fluxR r 2 (above 2 x))) := by
  unfold countR driftR fluxR; rw [tickReal_read]; exact count_equation _ x

theorem window_drift_real (r : ℝ) (b : Fin 3) (n : ℕ) (x : Fin 3 → ℤ) :
    windowDriftR (tickReal r) b (run b n x) - windowDriftR r b (run b n x)
      = wallDriftR r b x - wallDriftR r b (walk b n x) := by
  unfold windowDriftR wallDriftR; rw [tickReal_read]; exact window_drift _ b n x

end FieldReal
end Physics
end InformationTheory
