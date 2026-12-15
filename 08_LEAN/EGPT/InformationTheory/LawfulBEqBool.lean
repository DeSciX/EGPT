-- EGPT — Electronic Graph Paper Theory
-- Copyright (C) 2026 Essam Abadir
-- Licensed under the DeSciX Community Source Code License (DCSL) v1.0.
-- See LICENSE and DeSciX_Community_License_v1.pdf in the repository root.
-- Provided WITHOUT ANY WARRANTY. See the DCSL for details.


module

/-!
# An axiom-free `LawfulBEq Bool`

Lean ≥ 4.36 core has no dedicated `LawfulBEq Bool` instance, so `simp` on
`Bool` equalities resolves it through `Std.LawfulBEqOrd.lawfulBEq` at
`Bool.linearOrder`, whose Mathlib `Std.LawfulBCmp compare` instance is proved
classically. This high-priority instance is proved by case analysis and
carries no axioms; it is imported by the tree's two import roots
(`InformationTheory.Basic` and `InformationTheory.Complexity.CNF`).
-/

@[expose] public section

namespace InformationTheory

/-- Tree-local, axiom-free `LawfulBEq Bool`. -/
instance (priority := high) instLawfulBEqBoolC : LawfulBEq Bool where
  eq_of_beq {a b} h := by
    cases a <;> cases b
    · rfl
    · exact absurd h Bool.false_ne_true
    · exact absurd h Bool.false_ne_true
    · rfl
  rfl {a} := by cases a <;> rfl

end InformationTheory
