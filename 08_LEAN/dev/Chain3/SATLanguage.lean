-- EGPT — Electronic Graph Paper Theory
-- Copyright (C) 2026 Essam Abadir
-- Licensed under the DeSciX Community Source Code License (DCSL) v1.0.
-- See LICENSE and DeSciX_Community_License_v1.pdf in the repository root.
-- Provided WITHOUT ANY WARRANTY. See the DCSL for details.

module

public import InformationTheory.Complexity.PPNP

/-!
# The SAT language in P and NP (staged, chain 3)

Moved from `Lean/EGPT/InformationTheory/Complexity/PPNP.lean`: the language of satisfiable
canonical CNFs and its membership in chain 2's classes `P` and `NP`. No capstone of the core uses
them; chain 3's `StandardComplexity.lean` does.

## Main definitions

* `L_SAT_Info` -- the language of satisfiable canonical CNFs (information-theoretic form).

## Main results

* `L_SAT_Info_in_NP`, `L_SAT_Info_in_P` -- the SAT language is in `NP` and in `P`.
-/

@[expose] public section

namespace InformationTheory

open InformationTheory InformationTheory.EntropyNat

/-- The language of satisfiable canonical CNFs with `k` variables. -/
def L_SAT_Info (k : ℕ) : Set (CanonicalCNF k) :=
  { ccnf |
    (AllSatisfyingAssignments ccnf.val).Nonempty }

/-- The SAT language belongs to the complexity class NP. -/
theorem L_SAT_Info_in_NP :
    (L_SAT_Info : Π k, Set (CanonicalCNF k)) ∈ NP := by
  intro k input_ccnf
  simp only [L_SAT_Info, Set.mem_ofPred_eq]
  constructor
  · rintro ⟨assignment, h_valid⟩
    exact ⟨walkCNFPaths input_ccnf.val
        ⟨assignment, h_valid⟩, rfl,
      walk_bounded_by_information_content input_ccnf.val
        ⟨assignment, h_valid⟩,
      information_content_le_nSquared input_ccnf.val⟩
  · rintro ⟨tableau, h_cnf, _, _⟩
    exact ⟨tableau.assignment,
      by rw [← h_cnf]; exact tableau.h_valid⟩

/-- The SAT language belongs to the complexity class P. -/
theorem L_SAT_Info_in_P :
    (L_SAT_Info : Π k, Set (CanonicalCNF k)) ∈ P := by
  -- PPNP's private choice-free bounds are not visible from this module:
  -- membership in P is membership in NP across P_eq_NP_info.
  rw [P_eq_NP_info]
  exact L_SAT_Info_in_NP

end InformationTheory
