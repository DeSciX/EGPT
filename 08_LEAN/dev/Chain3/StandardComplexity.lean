-- EGPT — Electronic Graph Paper Theory
-- Copyright (C) 2026 Essam Abadir
-- Licensed under the DeSciX Community Source Code License (DCSL) v1.0.
-- See LICENSE and DeSciX_Community_License_v1.pdf in the repository root.
-- Provided WITHOUT ANY WARRANTY. See the DCSL for details.

module

public import InformationTheory.Complexity.PPNP
public import InformationTheory.Complexity.CNF.Prime
public import InformationTheory.Complexity.CNF.Encoding
public import SATLanguage



/-!
# Standard Complexity Theory Interface

Chain 3: chain 2's classes `P` and `NP` (PPNP.lean) read on binary strings. A CNF-family
language is sent to the `Language` of the encodings of its members (`languageFromCNFFamily`), and
the images of `P` and `NP` are equal.

## Main definitions

* `Language` — a set of binary strings.
* `languageFromCNFFamily` — the binary encodings of a CNF-family language's members.

## Main results

* `P_eq_NP_info_standard` — the images of `P` and `NP` under `languageFromCNFFamily` are equal.
* `L_SAT_Info_standard_eq`, `L_SAT_standard_in_P_via_EGPT`, `L_SAT_standard_in_NP_via_EGPT` —
  the SAT family's image, and that it lies in both images.
-/

@[expose] public section

-- Cosmetic linters disabled for this initial drop of the InformationTheory
-- subtree. These do not affect correctness; reviewers may request a per-call
-- cleanup as a follow-up PR.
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

/-! ### Languages on binary strings -/

/-- A Language is a set of binary strings (standard complexity definition). -/
abbrev Language := Set (List Bool)

/-- Convert a CNF-family language to a standard Language via binary encoding. -/
def languageFromCNFFamily (L_family : ∀ k, Set (CanonicalCNF k)) : Language :=
  { tape | ∃ k, ∃ ccnf : CanonicalCNF k, ccnf ∈ L_family k ∧ tape = encodeCNF ccnf.val }

/-! ### The EGPT P = NP restated for Language

The existing `P_eq_NP_info` proves that the EGPT complexity classes P and NP
(defined over `Set (Π k, Set (CanonicalCNF k))`) are equal. Here we
restate this in terms of the standard `Language` type via
`languageFromCNFFamily`.

The key insight: since P = NP as sets of CNF-family languages (PPNP.lean),
any CNF-family language that is in P (resp. NP) maps to the same
standard Language. Therefore the images under `languageFromCNFFamily`
are equal.
-/

/-- Any CNF-family language in the EGPT P class maps to the same standard
    Language as its image in the EGPT NP class. This is immediate from
    P_eq_NP_info. -/
theorem P_eq_NP_info_standard :
    (fun L => languageFromCNFFamily L) '' (P : Set (∀ k, Set (CanonicalCNF k))) =
    (fun L => languageFromCNFFamily L) '' (NP : Set (∀ k, Set (CanonicalCNF k))) := by
  rw [P_eq_NP_info]

/-- The EGPT SAT language, when mapped to standard Language, equals
    the set of binary-encoded satisfiable canonical CNFs. -/
theorem L_SAT_Info_standard_eq :
    languageFromCNFFamily L_SAT_Info =
      { tape | ∃ k, ∃ ccnf : CanonicalCNF k,
        tape = encodeCNF ccnf.val ∧
        (AllSatisfyingAssignments ccnf.val).Nonempty } := by
  ext tape
  simp only [languageFromCNFFamily, L_SAT_Info, Set.mem_ofPred_eq]
  constructor
  · rintro ⟨k, ccnf, hsat, htape⟩
    exact ⟨k, ccnf, htape, hsat⟩
  · rintro ⟨k, ccnf, htape, hsat⟩
    exact ⟨k, ccnf, hsat, htape⟩

/-- L_SAT_Info is in the EGPT P class, therefore the corresponding
    standard Language is "P-decidable" in the EGPT sense. -/
theorem L_SAT_standard_in_P_via_EGPT :
    languageFromCNFFamily L_SAT_Info ∈
      (fun L => languageFromCNFFamily L) '' P := by
  exact ⟨L_SAT_Info, L_SAT_Info_in_P, rfl⟩

/-- L_SAT_Info is in the EGPT NP class, therefore the corresponding
    standard Language is "NP-decidable" in the EGPT sense. -/
theorem L_SAT_standard_in_NP_via_EGPT :
    languageFromCNFFamily L_SAT_Info ∈
      (fun L => languageFromCNFFamily L) '' NP := by
  exact ⟨L_SAT_Info, L_SAT_Info_in_NP, rfl⟩

end InformationTheory
