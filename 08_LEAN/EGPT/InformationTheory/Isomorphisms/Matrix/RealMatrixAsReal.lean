-- EGPT — Electronic Graph Paper Theory
-- Copyright (C) 2026 Essam Abadir
-- Licensed under the DeSciX Community Source Code License (DCSL) v1.0.
-- See LICENSE and DeSciX_Community_License_v1.pdf in the repository root.
-- Provided WITHOUT ANY WARRANTY. See the DCSL for details.

/- RealMatrixAsReal — every real-coefficient matrix (`List DensePolyReal`) *is* an
`EntropyReal` under the canonical address-bit encoding, mirroring
`PolynomialMatrixAsNat.lean`'s landing of `List DensePolyRat ≃ EntropyNat`.

Composes `RealPolynomialSystemAsReal` (system-level list encoder) with the
matrix-as-row-list identification from Translation 6.

Closure target: `{propext, Quot.sound}`. -/

module

public import InformationTheory.Isomorphisms.Polynomial.RealPolynomialSystemAsReal
public import Mathlib.Logic.Equiv.Defs

@[expose] public section

set_option linter.unusedSimpArgs false
set_option linter.unnecessarySimpa false
set_option linter.unnecessarySeqFocus false
set_option linter.style.emptyLine false
set_option linter.style.header false
set_option linter.style.longLine false
set_option linter.style.longFile 0
set_option linter.style.show false
set_option linter.style.lambdaSyntax false
set_option linter.unusedTactic false
set_option linter.unreachableTactic false
set_option linter.unusedVariables false


namespace InformationTheory

namespace Translation6RealMatrix

/-- A matrix with `EntropyReal` coefficient rows. -/
abbrev RealMatrix : Type := List DensePolyReal

/-- A real-coefficient matrix as an `EntropyReal`. -/
def realMatrixToEntropyReal (M : RealMatrix) : EntropyReal :=
  densePolyRealListToEntropyReal M

def realMatrixEncFuel (M : RealMatrix) : ℕ :=
  densePolyRealListEncFuel M

def realMatrixFromEntropyRealFuel (fuel : ℕ) (r : EntropyReal) : RealMatrix :=
  densePolyRealListFromEntropyRealFuel fuel r

def realMatrixFromEntropyReal (r : EntropyReal) : RealMatrix :=
  densePolyRealListFromEntropyReal r

private theorem canonicalizeList_idem (P : List DensePolyReal) :
    canonicalizeList (canonicalizeList P) = canonicalizeList P := by
  unfold canonicalizeList
  simp [List.map_map, DensePolyReal.canonicalize_canonicalize]

def IsCanonical (M : RealMatrix) : Prop :=
  canonicalizeList M = M

theorem isCanonical_canonicalizeList (M : RealMatrix) :
    IsCanonical (canonicalizeList M) := by
  unfold IsCanonical
  exact canonicalizeList_idem M

end Translation6RealMatrix

end InformationTheory
