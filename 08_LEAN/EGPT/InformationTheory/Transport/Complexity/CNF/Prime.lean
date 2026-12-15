-- EGPT — Electronic Graph Paper Theory
-- Copyright (C) 2026 Essam Abadir
-- Licensed under the DeSciX Community Source Code License (DCSL) v1.0.
-- See LICENSE and DeSciX_Community_License_v1.pdf in the repository root.
-- Provided WITHOUT ANY WARRANTY. See the DCSL for details.

module

public import InformationTheory.Complexity.CNF.Prime
public import InformationTheory.Transport.Complexity.CNF

/-!
# Transport of `InformationTheory.Complexity.CNF.Prime`

This file holds the readings of `InformationTheory.Complexity.CNF.Prime` in Mathlib's primes and encodable types: the declarations of that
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

section

-- Declared before `primeDecidableC` in the core file: elaborate them as they were there.
attribute [-instance] primeDecidableC

/--
`primeIndexedAtom n` is a strictly increasing prime sequence.
It starts at `2`, and each successor is chosen as a prime at least `prev + 1`.
-/
noncomputable def primeIndexedAtom : ℕ → ℕ
  | 0 => 2
  | n + 1 => Nat.find (Nat.exists_infinite_primes (primeIndexedAtom n + 1))

/-- Every term in `primeIndexedAtom` is prime. -/
lemma primeIndexedAtom_prime (n : ℕ) : Nat.Prime (primeIndexedAtom n) := by
  induction n with
  | zero =>
      simpa [primeIndexedAtom] using Nat.prime_two
  | succ n _ih =>
      simpa [primeIndexedAtom] using
        (Nat.find_spec
          (Nat.exists_infinite_primes
            (primeIndexedAtom n + 1))).2

/-- `primeIndexedAtom` is strictly increasing. -/
lemma primeIndexedAtom_strictMono : StrictMono primeIndexedAtom := by
  apply strictMono_nat_of_lt_succ
  intro n
  have hbound : primeIndexedAtom n + 1 ≤ primeIndexedAtom (n + 1) := by
    simpa [primeIndexedAtom] using
      (Nat.find_spec
        (Nat.exists_infinite_primes
          (primeIndexedAtom n + 1))).1
  exact lt_of_lt_of_le (Nat.lt_succ_self (primeIndexedAtom n)) hbound

/-- `primeIndexedAtom` is injective. -/
lemma primeIndexedAtom_injective : Function.Injective primeIndexedAtom :=
  primeIndexedAtom_strictMono.injective

/--
Prime-indexed atom for literals.
This is the theorem-bearing encoding path used by SAT common-factor proofs.
-/
noncomputable def literalAtom {k : ℕ} (lit : Literal k) : ℕ :=
  primeIndexedAtom (Encodable.encode lit)

/-- The prime-indexed literal atom is prime. -/
lemma literalAtom_prime {k : ℕ} (lit : Literal k) : Nat.Prime (literalAtom lit) := by
  simpa [literalAtom] using primeIndexedAtom_prime (Encodable.encode lit)

/-- The prime-indexed literal atom map is injective. -/
lemma literalAtom_injective {k : ℕ} : Function.Injective (@literalAtom k) := by
  intro l₁ l₂ h
  apply Encodable.encode_injective
  exact primeIndexedAtom_injective (by simpa [literalAtom] using h)

end

/--
Clause composite using the prime-indexed atom encoding.
This is used for SAT-compatible common-factor predicates.
-/
noncomputable def clauseCompositePrime {k : ℕ} (clause : Clause k) : ClauseComposite :=
  (clause.map literalAtom).prod

/-- CNF number list built from prime-indexed clause composites. -/
noncomputable def CNFToPrimeNumberList {k : ℕ} (cnf : SyntacticCNF k) : List ClauseComposite :=
  cnf.map clauseCompositePrime

end InformationTheory
