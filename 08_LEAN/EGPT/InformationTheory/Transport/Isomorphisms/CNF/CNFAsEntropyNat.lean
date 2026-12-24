-- EGPT — Electronic Graph Paper Theory
-- Copyright (C) 2026 Essam Abadir
-- Licensed under the DeSciX Community Source Code License (DCSL) v1.0.
-- See LICENSE and DeSciX_Community_License_v1.pdf in the repository root.
-- Provided WITHOUT ANY WARRANTY. See the DCSL for details.

module

public import InformationTheory.Isomorphisms.CNF.CNFAsEntropyNat
public import InformationTheory.Complexity.UTM

/-!
# Transport of `InformationTheory.Isomorphisms.CNF.CNFAsEntropyNat`

This file holds the readings of `InformationTheory.Isomorphisms.CNF.CNFAsEntropyNat` in the UTM's entropy walk (stated over Mathlib's reals): the declarations of that
file that depend on `Classical.choice`, moved here unchanged. The core file is free of choice.

## Declarations

* `cnf_sat_iff_walkEntropy_zero` — Prop-level connector:
  the existing `ndmEntropyWalk_determines_sat` decides SAT on
  encoded inputs.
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
set_option linter.style.whitespace false
set_option linter.style.lambdaSyntax false
set_option linter.unusedTactic false
set_option linter.unreachableTactic false
set_option linter.unusedVariables false
set_option linter.unusedFintypeInType false
set_option linter.unusedDecidableInType false

namespace InformationTheory

open InformationTheory

/-! ## §2.4 connector: link the encoded CNF to the existing entropy-walk decider

This is the **only** sanctioned interaction with the noncomputable
`ndmEntropyWalk` / `assignmentCompositePrime` definitions in this file.
The theorem below is purely Prop-level (it cites
`ndmEntropyWalk_determines_sat` whose LHS contains noncomputable
expressions, but the Prop itself typechecks fine). No new decider is
introduced — Translation 2 supplies the bijection on the *input* side;
the existing chain handles the *deciding* side. A *runnable* version
of the entropy walk is a downstream port (out of scope). -/

/-- Once the bijection lands, the existing entropy-walk decider applies
to the encoded CNF. This `theorem` does NOT introduce a new decider —
it is a one-line composition citing `ndmEntropyWalk_determines_sat`. -/
theorem cnf_sat_iff_walkEntropy_zero {k : ℕ}
    (cnf : SyntacticCNF k) (a : Vector Bool k)
    (h_clauses_nonempty : ∀ c ∈ cnf, c ≠ []) :
    (ndmEntropyWalk cnf (assignmentCompositePrime a)).totalEntropy = 0 ↔
      evalCNF cnf a = true := by
  exact ndmEntropyWalk_determines_sat cnf a h_clauses_nonempty

end InformationTheory
