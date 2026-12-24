-- EGPT — Electronic Graph Paper Theory
-- Copyright (C) 2026 Essam Abadir
-- Licensed under the DeSciX Community Source Code License (DCSL) v1.0.
-- See LICENSE and DeSciX_Community_License_v1.pdf in the repository root.
-- Provided WITHOUT ANY WARRANTY. See the DCSL for details.

module
public import InformationTheory.EntropyNumber.Real
public import InformationTheory.EntropyNumber.Factorization

/-!
# Prime Information Atoms

The collapse of an `EntropyReal` to a list of primes, by its zero-point evaluation.

## Main definitions

* `evalEntropyRealAsNat` -- an `EntropyReal` as an `EntropyNat`, by its zero-point evaluation.
* `entropyRealCollapse` -- that count's prime list (`factorListC`).

## The transport side

The declarations that read this file in Mathlib's types and depend on `Classical.choice` are in
`InformationTheory.Transport.EntropyNumber.PrimeAtoms`, which lists them. This file is free of choice.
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

/-! ## Semantic Collapse Machinery
The failure of Cantor's diagonalization theorem is that it fails informational semantic uniqueness.
It assumes that flipping a bit creates a new semantic alphabet. In reality, a number is uniquely
coded by its alphabet of prime factors. The following machinery provides the choice-free semantic
collapse from EntropyReal down to unique prime alphabets. `evalEntropyRealZero` lives in
`EntropyNumber/Real.lean`. -/

/-- Encode an `EntropyReal` as an `EntropyNat` via its zero-point evaluation. -/
def evalEntropyRealAsNat (r : EntropyReal) : EntropyNat :=
  EntropyNat.ofNat (if evalEntropyRealZero r then 1 else 0)

/-- The semantic collapse of an EntropyReal to its unique prime alphabet. -/
def entropyRealCollapse (r : EntropyReal) : List ℕ :=
  factorListC (EntropyNat.toNat (evalEntropyRealAsNat r))

end InformationTheory
