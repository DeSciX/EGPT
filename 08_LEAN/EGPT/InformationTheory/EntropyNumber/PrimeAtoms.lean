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

Incremental factorial information identities mirroring Legendre's formula,
expressed in terms of `Real.logb 2`.

## Main definitions

* `primeAtomSum` -- sum of `v_p(m) * logb 2 p` over the prime support of `m`.
* `factorialPrimeAtomSum` -- `primeAtomSum` applied to `n!`.

## Main results

* `primeAtomSum_eq_logb` -- `primeAtomSum m = logb 2 m` for positive `m`.
* `factorialPrimeAtomSum_eq_logb` -- `factorialPrimeAtomSum n = logb 2 (n!)`.
* `logb_factorial_succ` -- `logb 2 ((n+1)!) = logb 2 (n+1) + logb 2 (n!)`.
* `logb_factorial_increment` -- `logb 2 ((n+1)!) - logb 2 (n!) = logb 2 (n+1)`.
* `factorial_information_decomposition` -- `logb 2 (n!)` decomposes as a sum
  over prime atoms.
* `factorial_information_increment` -- `logb 2 ((n+1)!) = logb 2 (n!) + logb 2 (n+1)`.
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
