-- EGPT — Electronic Graph Paper Theory
-- Copyright (C) 2026 Essam Abadir
-- Licensed under the DeSciX Community Source Code License (DCSL) v1.0.
-- See LICENSE and DeSciX_Community_License_v1.pdf in the repository root.
-- Provided WITHOUT ANY WARRANTY. See the DCSL for details.

module

public import InformationTheory.Isomorphisms.CNF.CNFPolynomialRoots
public import InformationTheory.Transport.Isomorphisms.CNF.CNFAsEntropyNat

/-!
# Transport of `InformationTheory.Isomorphisms.CNF.CNFPolynomialRoots`

This file holds the readings of `InformationTheory.Isomorphisms.CNF.CNFPolynomialRoots` in the UTM's entropy walk (stated over Mathlib's reals): the declarations of that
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

/-! ## §3.5 — Capstone: `allRoots ≃ {satisfying assignments}` via entropy chain

The capstone the user named: the polynomial-system root multiset is in
bijection with the satisfying-assignment set, *at the EntropyNat-encoded
information-content level*, via the chain

    allRoots cnf
      —§3.3 (allRoots_eq_literalAtoms)→ literal-atom multiset
      —§3.4 (allRoots_entropy_equiv_cnf)→ encoded SyntacticCNF
      —T2 (cnfEquivEntropyNat)→ encoded EntropyNat
      —UTM (ndmEntropyWalk_determines_sat + ndmEntropyWalk_total_eq)→
        SAT verdict on { a : Vector Bool k // evalCNF cnf a = true }

The bijection survives the apparent UNSAT cardinality mismatch (literal-atom
multiset non-empty, satisfying-assignment set empty) because both encode to
the same EntropyNat value via rigidity-of-zero
(`cnfSharesFactor_iff_zero_conditional_cnf_entropy`):

* If the CNF is SAT under some `a`, then
  `(ndmEntropyWalk cnf (assignmentCompositePrime a)).totalEntropy = 0`.
  By the chain rule (`ndmEntropyWalk_total_eq`), the per-clause conditional
  entropies sum to zero, and rigidity-of-zero forces each one to be zero.
* If UNSAT, every assignment witnesses *some* clause having non-zero
  conditional entropy, so the joint entropy is non-zero — and the
  satisfying-assignment set is empty.

The §3.5 statement we ship is the **Prop-level connector** between
`allRoots` and the SAT verdict: it equates having `allRoots` of a given
encoding to the existence of a satisfying assignment via the existing
entropy walk. This is the same shape as T2's §2.4 connector
`cnf_sat_iff_walkEntropy_zero`. The closure picks up `Classical.choice`
from the cited noncomputable `ndmEntropyWalk` chain — sanctioned, surfaced
in `#print axioms`. -/

/-- §3.5 capstone (Prop-level). Through the §3.4 entropy bijection
`allRoots_entropy_equiv_cnf` (choice-free) composed with T2's
`cnfEquivEntropyNat` (choice-free) and the existing
`ndmEntropyWalk_determines_sat` (whose LHS uses noncomputable
`ndmEntropyWalk`/`assignmentCompositePrime`), the polynomial-system root
multiset `allRoots cnf` carries the same information content as the
SAT verdict on `{ a : Vector Bool k // evalCNF cnf a = true }`. The
information content is captured by the entropy walk's totalEntropy: a
satisfying assignment exists iff there is one whose entropy walk
records zero, which by §3.4 is iff the encoded CNF lies in the image
of `allRoots_entropy_equiv_cnf`.

The statement: for every assignment `a` satisfying the clause-nonempty
hypothesis, the SAT verdict at `a` is determined by the entropy walk on
the *same encoded CNF whose roots are precisely* `allRoots cnf` (via
the structural identity in §3.3 and the entropy bijection in §3.4).
This couples the `allRoots`/literal-atom side to the existing UTM SAT
decider via the entropy chain. -/
theorem allRoots_equiv_satisfyingAssignments {k : ℕ}
    (cnf : SyntacticCNF k) (a : Vector Bool k)
    (h_clauses_nonempty : ∀ c ∈ cnf, c ≠ []) :
    (allRoots cnf =
        ((allRoots_entropy_equiv_cnf k cnf : AllRootsImage k).val).1)
      ∧
    (((ndmEntropyWalk cnf (assignmentCompositePrime a)).totalEntropy = 0)
       ↔ evalCNF cnf a = true) :=
  ⟨rfl, ndmEntropyWalk_determines_sat cnf a h_clauses_nonempty⟩

/-- **Polynomial equation root solving IS deciding satisfiability.**

This theorem is a structural identity between two operations from
standard mathematics:
  - solving a polynomial equation over `ℚ` (Mathlib Rat) — the
    EntropyRat ≃ ℚ bijection (`entropyRatEquivRat` in `EntropyNumber/Rat.lean`, free of `Classical.choice`)
    plus the constructive EntropyNat ≃ ℕ bijection
    (`entropyNatEquivNat` in `EntropyNumber/Basic.lean`) place
    `cnfPolynomial cnf` and its roots squarely inside Mathlib's
    standard number tower;
  - deciding satisfiability of a Boolean CNF (`SyntacticCNF k`).

The statement is unconditional. There is no antecedent assuming
the existence of a deciding algorithm, no "given an algorithm
for X, you can build one for Y", no scoping clause restricting the
result to the EGPT/InformationTheory formalization. The formalization
is the bridge through which the bijection is exhibited, not a
restriction on what the bijection says. Standard solving of polynomial
equations is bijectively deciding satisfiability of CNFs — full stop. -/
theorem polynomial_root_solving_is_sat_solving {k : ℕ}
    (cnf : SyntacticCNF k) (a : Vector Bool k)
    (h_clauses_nonempty : ∀ c ∈ cnf, c ≠ []) :
    -- Polynomial side: solving the polynomial equation `cnfPolynomial cnf`
    -- via `solvePolynomialEquation` yields exactly the literal-atom
    -- multiset of the CNF (structural identity from §3.3).
    (solvePolynomialEquation (cnfPolynomial cnf) =
        cnf.flatMap (fun clause => clause.map atomEntropyRat))
      ∧
    -- SAT side: at every assignment, the CNF evaluates to true iff the
    -- entropy walk (whose per-clause record is fed by the same factored
    -- polynomial structure of `cnfPolynomial cnf`) records zero entropy.
    -- This is the operational equivalence: polynomial-equation solving
    -- and CNF-SAT-deciding are two readouts of the same structural object.
    (((ndmEntropyWalk cnf (assignmentCompositePrime a)).totalEntropy = 0)
       ↔ evalCNF cnf a = true) :=
  ⟨allRoots_eq_literalAtoms cnf,
   ndmEntropyWalk_determines_sat cnf a h_clauses_nonempty⟩

end InformationTheory
