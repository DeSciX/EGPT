-- EGPT — Electronic Graph Paper Theory
-- Copyright (C) 2026 Essam Abadir
-- Licensed under the DeSciX Community Source Code License (DCSL) v1.0.
-- See LICENSE and DeSciX_Community_License_v1.pdf in the repository root.
-- Provided WITHOUT ANY WARRANTY. See the DCSL for details.


module

public import InformationTheory.Complexity.Tableau
public import InformationTheory.Complexity.UTM
public import InformationTheory.Complexity.Decomposition
public import InformationTheory.Transport.Entropy.Program



/-!
# Information Theory Bridge

This file bridges the complexity side (CNF walks, circuit evaluation)
with the information side (entropy). It holds the **Three-Layer
Equivalence**: Boolean evaluation, NDM circuit evaluation, and entropy
walk all determine SAT equivalently.

The full integration theorem `three_layer_meets_proof_chain`
(which additionally connects to the P = NP infrastructure, Rota
axioms, and RECT/IRECT bridge) lives in `PPNP.lean` where it
has access to the information content and complexity class defs.

## Main results

* `three_layer_equivalence` -- Boolean evaluation, NDM circuit
  evaluation, and entropy walk determine SAT equivalently.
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

open InformationTheory InformationTheory.EntropyNat

/-!
## Three-Layer Equivalence

The NDM circuit evaluation (`ndmCircuitEval`), the address-space
walk (`ndmAddressWalk`), and the entropy walk (`ndmEntropyWalk`)
all determine SAT equivalently, all in polynomial cost.
-/

/--
**Three-Layer Equivalence: Boolean ↔ Circuit ↔ Entropy.**

The NDM circuit IS `evalCNF`, circuit acceptance equals zero
entropy walk, circuit SAT equals standard SAT, and all costs
are polynomial. This is the formal statement that three
independent computational layers agree on satisfiability.
-/
theorem three_layer_equivalence {k : ℕ}
    (cnf : SyntacticCNF k)
    (h_clause_bound : ∀ c ∈ cnf, c.length ≤ k)
    (h_clauses_nonempty : ∀ c ∈ cnf, c ≠ []) :
    -- 1. Circuit = Boolean: the NDM circuit IS evalCNF
    (∀ a : Vector Bool k,
      ndmCircuitEval cnf a = evalCNF cnf a) ∧
    -- 2. Circuit ↔ Entropy zero
    (∀ a : Vector Bool k,
      ndmCircuitEval cnf a = true ↔
        (ndmEntropyWalk cnf
          (assignmentCompositePrime a)).totalEntropy = 0) ∧
    -- 3. SAT equivalence: circuit SAT = standard SAT
    ((∃ a : Vector Bool k, ndmCircuitEval cnf a = true) ↔
      (∃ a : Vector Bool k, evalCNF cnf a = true)) ∧
    -- 4. Circuit cost is polynomial: O(|cnf| × k)
    (cnf.map (fun c => c.length)).sum ≤ cnf.length * k ∧
    -- 5. Address walk cost is polynomial
    ndmWalkComplexity cnf ≤ cnf.length * (k * (2 * k)) := by
  exact ⟨ndmCircuitEval_eq_evalCNF cnf,
         fun a => ndmCircuit_entropy_bridge cnf a
           h_clauses_nonempty,
         ndmCircuit_sat_iff cnf,
         ndmCircuit_cost_polynomial cnf h_clause_bound,
         ndmWalkComplexity_polynomial cnf h_clause_bound⟩

end InformationTheory
