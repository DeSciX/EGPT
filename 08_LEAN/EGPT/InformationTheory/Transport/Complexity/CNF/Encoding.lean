-- EGPT — Electronic Graph Paper Theory
-- Copyright (C) 2026 Essam Abadir
-- Licensed under the DeSciX Community Source Code License (DCSL) v1.0.
-- See LICENSE and DeSciX_Community_License_v1.pdf in the repository root.
-- Provided WITHOUT ANY WARRANTY. See the DCSL for details.

module

public import InformationTheory.Complexity.CNF.Encoding
public import InformationTheory.Transport.Complexity.CNF
public import InformationTheory.Transport.EntropyNumber.Rat

/-!
# Transport of `InformationTheory.Complexity.CNF.Encoding`

This file holds the readings of `InformationTheory.Complexity.CNF.Encoding` in Mathlib's encodable and denumerable types and rationals: the declarations of that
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
set_option linter.style.whitespace false
set_option linter.style.lambdaSyntax false
set_option linter.unusedTactic false
set_option linter.unreachableTactic false
set_option linter.unusedVariables false
set_option linter.unusedFintypeInType false
set_option linter.unusedDecidableInType false

namespace InformationTheory

open InformationTheory

open Function

-- === Encodability and Equivalence to EntropyNat ===

/-- `Clause k` is an instance of `Encodable`. -/
instance Clause.encodable {k : ℕ} : Encodable (Clause k) :=
    inferInstance

/-- `SyntacticCNF k` is an instance of `Encodable`. -/
instance SyntacticCNF.encodable {k : ℕ} : Encodable (SyntacticCNF k) :=
    inferInstance

/-- Lists of literals are infinite whenever `k ≠ 0`. -/
instance Clause.infinite {k : ℕ} [Fact (0 < k)] :
    Infinite (Clause k) := by
  let lit : Literal k := default
  have inj : Injective (fun n : ℕ ↦ List.replicate n lit) := by
    intro m n hmn
    have h_len := congrArg List.length hmn
    simp only [List.length_replicate] at h_len
    exact h_len
  exact Infinite.of_injective _ inj

/-- `Clause` is denumerable (countably infinite) as soon as it is infinite. -/
instance Clause.denumerable {k : ℕ} [Fact (0 < k)] :
    Denumerable (Clause k) :=
  Denumerable.ofEncodableOfInfinite (Clause k)

/-- `SyntacticCNF` inherits `Infinite` and `Denumerable` in the same way. -/
instance SyntacticCNF.infinite {k : ℕ} : -- Removed [Fact (0 < k)]
    Infinite (SyntacticCNF k) :=
  -- SyntacticCNF k is List (Clause k).
  -- Clause k is List (Literal k).
  -- List (Literal k) is Nonempty (it contains []). (via List.instNonempty)
  -- Therefore, by instInfiniteListOfNonempty, List (Clause k) is Infinite.
  -- This should be found by typeclass inference.
  inferInstance

/-- `SyntacticCNF k` is an instance of `Denumerable`. -/
instance SyntacticCNF.denumerable {k : ℕ} : -- Removed [Fact (0 < k)]
    Denumerable (SyntacticCNF k) :=
  Denumerable.ofEncodableOfInfinite (SyntacticCNF k)

/--
**The New Equivalence (Un-Axiomatized):**
There exists a computable bijection between the syntactic representation of a
CNF formula and the `EntropyNat` type. We state its existence via `Encodable`.
-/
noncomputable def equivSyntacticCNF_to_EntropyNat {k : ℕ} :
    SyntacticCNF k ≃ InformationTheory.EntropyNat :=
  -- We use the power of Lean's typeclass synthesis for Denumerable types.
  -- `List`, `Fin k`, and `Bool` are all denumerable, so their product and list
  -- combinations are also denumerable. `EntropyNat` is denumerable via its equiv to `ℕ`.
  (Denumerable.eqv (SyntacticCNF k)).trans (InformationTheory.entropyNatEquivNat.symm)

/-- Encode a full CNF (with its variable count) into an `EntropyRat`. -/
noncomputable def cnfToEntropyRat
    (full_cnf : Σ k, SyntacticCNF k) :
    InformationTheory.EntropyRat :=
  -- 1. Encode the entire CNF structure (including k) into a single natural number.
  let n := Encodable.encode full_cnf

  -- 2. Convert the natural number to a rational using a simple construction
  -- We can use the fact that every natural number corresponds to a rational
  let q : ℚ := n

  -- 3. Convert this rational number into its canonical EntropyRat representation.
  InformationTheory.EntropyRat.ofRat q

/-- Decode an `EntropyRat` back into a full CNF (inverse of `cnfToEntropyRat`). -/
noncomputable def EntropyRatToCnf (pmf : InformationTheory.EntropyRat) : Σ k, SyntacticCNF k :=
  -- 1. Convert the EntropyRat into its mathlib rational value.
  let q := InformationTheory.EntropyRat.toRat pmf

  -- 2. Convert the rational back to a natural number (inverse of the injection we used)
  -- Since we used simple coercion ℕ → ℚ, we can extract the numerator if denominator is 1
  let n := q.num.natAbs -- This works for rationals that came from naturals

  -- 3. Decode this natural number back into the full CNF structure.
  -- The output is an Option; we can get the value because the encoding is total.
  match Encodable.decode n with
  | some cnf => cnf
  | none => ⟨0, []⟩ -- Default empty CNF in case of decode failure

/-- `UniversalCNF` is an instance of `Encodable`. -/
instance : Encodable UniversalCNF := by infer_instance

/-- `UniversalCNF` is an instance of `Denumerable`. -/
instance : Denumerable UniversalCNF := by infer_instance

/--
**The New Provable Equivalence.**
This defines a computable bijection from the space of all possible CNF formulas
(over any number of variables) to the natural numbers, and thus to `EntropyNat`.
-/
noncomputable def equivUniversalCNF_to_EntropyNat : UniversalCNF ≃ EntropyNat :=
  (Denumerable.eqv UniversalCNF).trans entropyNatEquivNat.symm

end InformationTheory
