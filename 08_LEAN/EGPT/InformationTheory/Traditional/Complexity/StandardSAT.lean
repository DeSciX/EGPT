-- EGPT — Electronic Graph Paper Theory
-- Copyright (C) 2026 Essam Abadir
-- Licensed under the DeSciX Community Source Code License (DCSL) v1.0.
-- See LICENSE and DeSciX_Community_License_v1.pdf in the repository root.
-- Provided WITHOUT ANY WARRANTY. See the DCSL for details.

module

public import InformationTheory.Traditional.Complexity.StandardComplexity
public import InformationTheory.Transport.Complexity.PPNP
public import InformationTheory.Transport.Complexity.CNF.Prime
public import InformationTheory.Transport.Complexity.CNF.Encoding

/-!
# Transport of `InformationTheory.Traditional.Complexity.StandardComplexity`

This file holds the readings of `InformationTheory.Traditional.Complexity.StandardComplexity` in classical decidability (`Classical.propDecidable`): the declarations of that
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

/-! ### Section 4: SAT is in NP_standard

The standard NP definition requires a single binary verifier that works
on all inputs. The verifier uses classical decidability of the encoding
predicate: given a tape and a certificate, it checks whether there exists
a CNF formula whose encoding equals the tape and which is satisfied by
the assignment derived from the certificate.
-/

set_option linter.flexible false in
/-- SAT is in NP_standard: the verifier checks evalCNF, certificate is
    the assignment. -/
theorem L_SAT_in_NP_standard : L_SAT_standard ∈ NP_standard := by
  simp only [NP_standard, Set.mem_ofPred_eq]
  classical
  -- The verifier: given tape and certificate w, check if there exists a CNF
  -- encoded by tape that is satisfied by the assignment encoded by w.
  refine ⟨fun tape w =>
    if ∃ k, ∃ cnf : SyntacticCNF k,
      tape = encodeCNF cnf ∧
      evalCNF cnf (Vector.ofFn (fun (i : Fin k) => w.getD i.val true)) = true
    then true else false,
    id, ?_, ?_⟩
  · -- IsPolynomiallyBounded id: id n = n ≤ n^1 + 1
    exact ⟨1, fun n => by simp⟩
  · intro x
    simp only [L_SAT_standard, Set.mem_ofPred_eq, id]
    constructor
    · -- Forward: if x ∈ L_SAT_standard, find a certificate
      rintro ⟨k, cnf, henc, a, hsat⟩
      -- The certificate is the assignment as a list of bools
      refine ⟨a.toList, ?_, ?_⟩
      · -- Certificate length ≤ certBound (tape length) = tape length
        rw [henc, Vector.length_toList]
        exact encodeCNF_size_ge_k k cnf
      · -- The verifier accepts
        rw [ite_eq_left]
        refine ⟨k, cnf, henc, ?_⟩
        have : Vector.ofFn (fun (i : Fin k) => a.toList.getD i.val true) = a := by
          ext i; simp
        rw [this]; exact hsat
    · -- Backward: if verifier accepts, x ∈ L_SAT_standard
      rintro ⟨w, _, hverify⟩
      split at hverify <;> simp_all
      rename_i h
      obtain ⟨k, cnf, henc, heval⟩ := h
      exact ⟨k, cnf, henc, ⟨Vector.ofFn (fun i => w.getD i.val true), heval⟩⟩

/-! ### Section 5: SAT is in P_standard -/

/-- SAT is in P_standard: classical decidability on the finite domain. -/
theorem L_SAT_in_P_standard : L_SAT_standard ∈ P_standard := by
  simp only [P_standard, Set.mem_ofPred_eq]
  classical
  refine ⟨⟨fun tape =>
    if ∃ k, ∃ cnf : SyntacticCNF k, tape = encodeCNF cnf ∧
       ∃ a : Vector Bool k, evalCNF cnf a = true
    then true else false⟩, fun x => ?_⟩
  simp only [L_SAT_standard, Set.mem_ofPred_eq]
  constructor
  · intro h; simp [h]
  · intro h; split at h <;> simp_all

end InformationTheory
