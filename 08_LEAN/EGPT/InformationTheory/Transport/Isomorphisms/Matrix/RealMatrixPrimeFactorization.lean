-- EGPT — Electronic Graph Paper Theory
-- Copyright (C) 2026 Essam Abadir
-- Licensed under the DeSciX Community Source Code License (DCSL) v1.0.
-- See LICENSE and DeSciX_Community_License_v1.pdf in the repository root.
-- Provided WITHOUT ANY WARRANTY. See the DCSL for details.

module

public import InformationTheory.Isomorphisms.Matrix.RealMatrixPrimeFactorization
public import InformationTheory.Transport.Complexity.CNF.Prime
public import InformationTheory.Transport.EntropyNumber.PrimeAtoms
public import InformationTheory.Transport.EntropyNumber.Hierarchy

/-!
# Transport of `InformationTheory.Isomorphisms.Matrix.RealMatrixPrimeFactorization`

This file holds the readings of `InformationTheory.Isomorphisms.Matrix.RealMatrixPrimeFactorization` in Mathlib's cardinals: the declarations of that
file that depend on `Classical.choice`, moved here unchanged. The core file is free of choice.
-/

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

namespace Translation6

/-- Citation re-export: the cardinality theorem for the Nat_L
hierarchy, available for matrix-side downstream consumers. -/
abbrev hierarchy_cardinal_theorem (n : ℕ) :=
  cardinal_of_level n

end Translation6

end InformationTheory
