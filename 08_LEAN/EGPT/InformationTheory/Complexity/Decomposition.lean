-- EGPT — Electronic Graph Paper Theory
-- Copyright (C) 2026 Essam Abadir
-- Licensed under the DeSciX Community Source Code License (DCSL) v1.0.
-- See LICENSE and DeSciX_Community_License_v1.pdf in the repository root.
-- Provided WITHOUT ANY WARRANTY. See the DCSL for details.


module

public import InformationTheory.Complexity.Tableau
public import InformationTheory.Complexity.CNF.Prime
public import InformationTheory.EntropyNumber.LFTA
public import InformationTheory.EntropyNumber.Basic
public import Mathlib.Data.List.Prime
public import Mathlib.Analysis.SpecialFunctions.Log.Basic



/-!
# Constructive Decomposition

This module isolates an assignment-free SAT criterion for experimentation,
without changing the load-bearing proof chain in the tableau files. It is
aligned to the explicit CNF-derived semantic layer.

The criterion is grounded in a 2D walk view:
- Clause rows must all be covered by selected gates (literals).
- Global polarity must remain consistent (`x_i` and `¬x_i` cannot both
  be selected).

## Main definitions

* `ConstructiveDecomposition` -- a decomposition record for a CNF.
* `negateLiteral` -- literal negation at the same variable address.
* `WalkSelector` -- a selector function for gate-selection decisions.
* `ClauseCoveredBy` / `CoversAllClauses` / `PolarityConsistent` --
  predicates for the assignment-free criterion.
* `AssignmentFreeSAT` -- the criterion itself.
* `assignmentFromSelector` / `selectorFromAssignment` -- conversions between
  selectors and assignments.

## Main results

* `assignmentFree_sound` -- any assignment-free selector yields a
  satisfying assignment.
* `assignmentFree_complete` -- a satisfying assignment induces an
  assignment-free selector.
* `assignmentFree_iff_sat` -- SAT is equivalent to the criterion.

### Prime-indexed common-factor layer

* `chosenLiteral` / `assignmentCompositePrime` -- prime encoding of
  assignments.
* `evalLiteral_true_iff_literalSharesFactor` -- literal-level bridge.
* `evalClause_true_iff_clauseSharesFactor` -- clause-level bridge.
* `evalCNF_true_iff_cnfSharesFactor` -- CNF-level bridge.

### Conditional entropy layer

* `conditionalLiteralEntropy` / `conditionalClauseEntropy` /
  `conditionalCNFEntropy` -- information-theoretic formulations.
* `literalSharesFactor_iff_zero_conditional_entropy` -- the key bridge.
* `cnfSharesFactor_iff_zero_conditional_cnf_entropy` -- CNF-level
  entropy bridge.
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

/-!
## Constructive Decomposition Record
-/

/--
A decomposition record for a CNF.
`factors` are atom codes derived from all clause literals.
-/
structure ConstructiveDecomposition (k : ℕ) where
  /-- The CNF whose decomposition is recorded. -/
  cnf : SyntacticCNF k
  /-- The atom codes derived from the literals occurring in `cnf`. -/
  factors : List ℕ

/--
The concrete walk-cost model used in this experimental file:
walk each clause row against all `k` variable columns.
-/
def ConstructiveDecomposition.complexity {k : ℕ}
    (d : ConstructiveDecomposition k) : ℕ :=
  d.cnf.length * k

/--
Literal negation at the same variable address.
-/
def negateLiteral {k : ℕ} (l : Literal k) : Literal k :=
  { l with polarity := !l.polarity }

/--
A selector function for gate-selection decisions.
`true` means "selected in the walk".
-/
abbrev WalkSelector (k : ℕ) := Literal k → Bool

/-- A clause is covered if one of its literals is selected. -/
def ClauseCoveredBy {k : ℕ} (w : WalkSelector k)
    (clause : Clause k) : Prop :=
  ∃ lit, lit ∈ clause ∧ w lit = true

/-- Every clause row is covered by the selected gates. -/
def CoversAllClauses {k : ℕ} (cnf : SyntacticCNF k)
    (w : WalkSelector k) : Prop :=
  ∀ clause ∈ cnf, ClauseCoveredBy w clause

/-- Global polarity consistency: never select both `xᵢ` and
`¬xᵢ`. -/
def PolarityConsistent {k : ℕ} (w : WalkSelector k) : Prop :=
  ∀ lit, w lit = true → w (negateLiteral lit) = false

/--
Assignment-free SAT criterion:
there exists a clause-covering, polarity-consistent walk selector.
-/
def AssignmentFreeSAT {k : ℕ} (cnf : SyntacticCNF k) : Prop :=
  ∃ w : WalkSelector k,
    CoversAllClauses cnf w ∧ PolarityConsistent w

/-- Build a concrete assignment from a walk selector. -/
def assignmentFromSelector {k : ℕ} (w : WalkSelector k) :
    Vector Bool k :=
  Vector.ofFn (fun i =>
    w { particle_idx := i, polarity := true })

/-- Entry `k` of `Array.ofFn.go f acc i h` is `f k`, when `acc` already holds `f` on its
indices and `acc.size + i = n` (the loop pushes `f (n - i - 1)` and recurses on `i`). -/
private theorem ofFn_go_getElem {α : Type _} {n : ℕ} (f : Fin n → α) :
    ∀ (i : ℕ) (acc : Array α) (h : i ≤ n), acc.size + i = n →
      (∀ (k : ℕ) (hk : k < n) (hk' : k < acc.size), acc[k] = f ⟨k, hk⟩) →
      ∀ (k : ℕ) (hk : k < n) (hk' : k < (Array.ofFn.go f acc i h).size),
        (Array.ofFn.go f acc i h)[k] = f ⟨k, hk⟩
  | 0, acc, _, _, hacc, k, hk, hk' => hacc k hk hk'
  | i + 1, acc, h, hsz, hacc, k, hk, hk' => by
      have hsz' : (acc.push (f ⟨n - i - 1, by omega⟩)).size + i = n := by
        rw [Array.size_push]
        omega
      refine ofFn_go_getElem f i (acc.push (f ⟨n - i - 1, by omega⟩)) (Nat.le_of_succ_le h)
        hsz' ?_ k hk hk'
      intro k' hk1 hk2
      rw [Array.getElem_push]
      by_cases hlt : k' < acc.size
      · rw [dite_eq_left hlt]
        exact hacc k' hk1 hlt
      · rw [dite_eq_right hlt]
        -- the pushed index: `k' = acc.size = n - i - 1`
        rw [Array.size_push] at hk2
        exact congrArg f (Fin.ext (show n - i - 1 = k' by omega))

/--
If a literal is selected by a polarity-consistent selector, it
evaluates to `true` under the assignment induced by that selector.
-/
lemma selector_true_implies_eval_true {k : ℕ}
    (w : WalkSelector k) (h_cons : PolarityConsistent w)
    (lit : Literal k) (h_w : w lit = true) :
    evalLiteral lit (assignmentFromSelector w) = true := by
  cases lit with
  | mk idx pol =>
    cases h_pol : pol
    · -- negative literal selected
      have h_neg :
          w { particle_idx := idx, polarity := true }
            = false := by
        simpa [negateLiteral, h_pol] using
          (h_cons { particle_idx := idx, polarity := false }
            (by simpa [h_pol] using h_w))
      have h_get :
          (assignmentFromSelector w).get idx =
            w { particle_idx := idx, polarity := true } := by
        exact ofFn_go_getElem (fun i : Fin k => w { particle_idx := i, polarity := true }) k
          (Array.emptyWithCapacity k) (Nat.le_refl k) (Nat.zero_add k)
          (fun _ _ h => absurd h (Nat.not_lt_zero _)) idx.val idx.isLt _
      simp [evalLiteral, h_pol, h_get, h_neg]
    · -- positive literal selected
      have h_pos :
          w { particle_idx := idx, polarity := true }
            = true := by
        simpa [h_pol] using h_w
      have h_get :
          (assignmentFromSelector w).get idx =
            w { particle_idx := idx, polarity := true } := by
        exact ofFn_go_getElem (fun i : Fin k => w { particle_idx := i, polarity := true }) k
          (Array.emptyWithCapacity k) (Nat.le_refl k) (Nat.zero_add k)
          (fun _ _ h => absurd h (Nat.not_lt_zero _)) idx.val idx.isLt _
      simp [evalLiteral, h_pol, h_get, h_pos]

/--
Soundness: any assignment-free selector yields a satisfying
assignment.
-/
theorem assignmentFree_sound {k : ℕ}
    (cnf : SyntacticCNF k) :
    AssignmentFreeSAT cnf →
      ∃ assignment : Vector Bool k,
        evalCNF cnf assignment = true := by
  intro h_sat
  rcases h_sat with ⟨w, h_cover, h_cons⟩
  refine ⟨assignmentFromSelector w, ?_⟩
  unfold evalCNF
  rw [List.all_eq_true]
  intro clause h_clause_mem
  rcases h_cover clause h_clause_mem with
    ⟨lit, h_lit_mem, h_lit_selected⟩
  unfold evalClause
  rw [List.any_eq_true]
  refine ⟨lit, h_lit_mem, ?_⟩
  exact selector_true_implies_eval_true w h_cons lit
    h_lit_selected

/-- The canonical selector extracted from a concrete assignment. -/
def selectorFromAssignment {k : ℕ}
    (assignment : Vector Bool k) : WalkSelector k :=
  fun lit => evalLiteral lit assignment

/-- Coverage of every clause by the selector induced from a
satisfying assignment. -/
lemma selectorFromAssignment_covers {k : ℕ}
    (cnf : SyntacticCNF k) (assignment : Vector Bool k)
    (h_sat : evalCNF cnf assignment = true) :
    CoversAllClauses cnf
      (selectorFromAssignment assignment) := by
  intro clause h_clause_mem
  have h_clause_true :
      evalClause clause assignment = true := by
    unfold evalCNF at h_sat
    rw [List.all_eq_true] at h_sat
    exact h_sat clause h_clause_mem
  unfold evalClause at h_clause_true
  rw [List.any_eq_true] at h_clause_true
  rcases h_clause_true with ⟨lit, h_lit_mem, h_lit_true⟩
  refine ⟨lit, h_lit_mem, ?_⟩
  simpa [selectorFromAssignment] using h_lit_true

/-- Polarity consistency of the selector induced from any
assignment. -/
lemma selectorFromAssignment_consistent {k : ℕ}
    (assignment : Vector Bool k) :
    PolarityConsistent
      (selectorFromAssignment assignment) := by
  intro lit h_lit_true
  cases h_val : assignment.get lit.particle_idx <;>
    cases h_pol : lit.polarity <;>
    simp [selectorFromAssignment, evalLiteral,
      negateLiteral, h_val, h_pol] at h_lit_true ⊢

/--
Completeness: a satisfying assignment induces an assignment-free
walk selector.
-/
theorem assignmentFree_complete {k : ℕ}
    (cnf : SyntacticCNF k) :
    (∃ assignment : Vector Bool k,
        evalCNF cnf assignment = true) →
      AssignmentFreeSAT cnf := by
  rintro ⟨assignment, h_sat⟩
  refine ⟨selectorFromAssignment assignment, ?_, ?_⟩
  · exact selectorFromAssignment_covers cnf assignment
      h_sat
  · exact selectorFromAssignment_consistent assignment

/-- SAT is equivalent to the assignment-free clause-coverage +
polarity criterion. -/
theorem assignmentFree_iff_sat {k : ℕ}
    (cnf : SyntacticCNF k) :
    AssignmentFreeSAT cnf ↔
      ∃ assignment : Vector Bool k,
        evalCNF cnf assignment = true := by
  constructor
  · exact assignmentFree_sound cnf
  · exact assignmentFree_complete cnf

/-!
### SAT-Compatible Common-Factor Predicate (Prime-Indexed)

This section defines an arithmetic SAT criterion where each literal
is mapped to a prime-indexed atom (`literalAtom`), assignments are
encoded as products of the selected literal atoms, and clause/CNF
satisfaction is characterized by shared prime factors.
-/

/-- The literal selected by assignment `a` at variable index
`i`. -/
def chosenLiteral {k : ℕ} (a : Vector Bool k) (i : Fin k) :
    Literal k :=
  { particle_idx := i, polarity := a.get i }

/--
Prime-indexed assignment composite:
product of one selected literal atom per variable index.
-/
noncomputable def assignmentCompositePrime {k : ℕ}
    (a : Vector Bool k) : ℕ :=
  ((List.finRange k).map
    (fun i => literalAtom (chosenLiteral a i))).prod

/-- A literal shares a factor with assignment composite iff its
atom divides it. -/
def literalSharesFactor {k : ℕ} (a : Vector Bool k)
    (lit : Literal k) : Prop :=
  literalAtom lit ∣ assignmentCompositePrime a

/-- A clause shares a factor with assignment composite if some
member literal does. -/
def clauseSharesFactor {k : ℕ} (a : Vector Bool k)
    (clause : Clause k) : Prop :=
  ∃ lit, lit ∈ clause ∧ literalSharesFactor a lit

/-- A CNF shares factors with assignment composite when all
clauses do. -/
def cnfSharesFactor {k : ℕ} (a : Vector Bool k)
    (cnf : SyntacticCNF k) : Prop :=
  ∀ clause ∈ cnf, clauseSharesFactor a clause

/-- CNF-level common-factor satisfiability (assignment-free
existential form). -/
def CNFSharesFactor {k : ℕ} (cnf : SyntacticCNF k) : Prop :=
  ∃ a : Vector Bool k, cnfSharesFactor a cnf

/-- Any assignment-selected literal evaluates to `true` by
definition. -/
lemma evalLiteral_chosenLiteral_true {k : ℕ}
    (a : Vector Bool k) (i : Fin k) :
    evalLiteral (chosenLiteral a i) a = true := by
  cases hval : a.get i <;>
    simp [chosenLiteral, evalLiteral, hval]

/-- `evalLiteral` in equality form: literal polarity must match
assignment bit. -/
lemma evalLiteral_eq_true_iff_polarity_eq {k : ℕ}
    (lit : Literal k) (a : Vector Bool k) :
    evalLiteral lit a = true ↔
      lit.polarity = a.get lit.particle_idx := by
  cases hval : a.get lit.particle_idx <;>
    cases hpol : lit.polarity <;>
    simp [evalLiteral, hval, hpol]

set_option linter.flexible false in
/--
Literal-level SAT/common-factor equivalence:
`evalLiteral = true` iff literal atom divides assignment
composite.
-/
lemma evalLiteral_true_iff_literalSharesFactor {k : ℕ}
    (a : Vector Bool k) (lit : Literal k) :
    evalLiteral lit a = true ↔
      literalSharesFactor a lit := by
  constructor
  · intro h_eval
    have h_pol : lit.polarity = a.get lit.particle_idx :=
      (evalLiteral_eq_true_iff_polarity_eq lit a).1 h_eval
    have h_lit_eq :
        lit = chosenLiteral a lit.particle_idx := by
      cases lit with
      | mk idx pol =>
          simp [chosenLiteral] at h_pol ⊢
          cases h_pol
          rfl
    have h_mem_list :
        literalAtom (chosenLiteral a lit.particle_idx) ∈
          (List.finRange k).map
            (fun i =>
              literalAtom (chosenLiteral a i)) :=
      List.mem_map.2 ⟨lit.particle_idx, List.mem_finRange _, rfl⟩
    unfold literalSharesFactor assignmentCompositePrime
    rw [h_lit_eq]
    exact List.dvd_prod h_mem_list
  · intro h_dvd
    have h_prime_nat :
        Nat.Prime (literalAtom lit) :=
      literalAtom_prime lit
    -- Euclid's lemma on the list, choice-free (`prime_dvd_prod_C`)
    obtain ⟨atom, h_atom_mem, h_dvd_i⟩ :=
      prime_dvd_prod_C h_prime_nat _ h_dvd
    rw [List.mem_map] at h_atom_mem
    rcases h_atom_mem with ⟨i, _, h_atom_eq⟩
    have h_prime_i :
        Nat.Prime (literalAtom (chosenLiteral a i)) :=
      literalAtom_prime (chosenLiteral a i)
    have h_dvd_i' :
        literalAtom lit ∣
          literalAtom (chosenLiteral a i) := h_atom_eq ▸ h_dvd_i
    have h_atom_eq_rev :
        literalAtom (chosenLiteral a i) =
          literalAtom lit :=
      ((Nat.Prime.eq_one_or_self_of_dvd h_prime_i _ h_dvd_i').resolve_left
        h_prime_nat.ne_one).symm
    have h_lit_eq : lit = chosenLiteral a i :=
      literalAtom_injective h_atom_eq_rev.symm
    rw [h_lit_eq]
    exact evalLiteral_chosenLiteral_true a i

/--
Clause-level SAT/common-factor equivalence:
`evalClause = true` iff clause shares a factor with assignment
composite.
-/
lemma evalClause_true_iff_clauseSharesFactor {k : ℕ}
    (a : Vector Bool k) (clause : Clause k) :
    evalClause clause a = true ↔
      clauseSharesFactor a clause := by
  constructor
  · intro h_clause
    unfold evalClause at h_clause
    rw [List.any_eq_true] at h_clause
    rcases h_clause with ⟨lit, h_mem, h_eval_lit⟩
    exact ⟨lit, h_mem,
      (evalLiteral_true_iff_literalSharesFactor a lit).1
        h_eval_lit⟩
  · rintro ⟨lit, h_mem, h_share⟩
    unfold evalClause
    rw [List.any_eq_true]
    exact ⟨lit, h_mem,
      (evalLiteral_true_iff_literalSharesFactor a lit).2
        h_share⟩

/--
CNF-level SAT/common-factor equivalence:
`evalCNF = true` iff every clause shares a factor with assignment
composite.
-/
theorem evalCNF_true_iff_cnfSharesFactor {k : ℕ}
    (a : Vector Bool k) (cnf : SyntacticCNF k) :
    evalCNF cnf a = true ↔ cnfSharesFactor a cnf := by
  constructor
  · intro h_cnf clause h_clause_mem
    have h_all :
        ∀ c ∈ cnf, evalClause c a = true := by
      simpa [evalCNF, List.all_eq_true] using h_cnf
    exact (evalClause_true_iff_clauseSharesFactor a
      clause).1 (h_all clause h_clause_mem)
  · intro h_share
    rw [evalCNF, List.all_eq_true]
    intro clause h_clause_mem
    exact (evalClause_true_iff_clauseSharesFactor a
      clause).2 (h_share clause h_clause_mem)

/-- Constructor-facing bridge: common-factor success yields a
satisfying assignment. -/
theorem exists_assignment_of_cnfSharesFactor {k : ℕ}
    (cnf : SyntacticCNF k) :
    CNFSharesFactor cnf →
      ∃ assignment : Vector Bool k,
        evalCNF cnf assignment = true := by
  rintro ⟨a, h_share⟩
  exact ⟨a,
    (evalCNF_true_iff_cnfSharesFactor a cnf).2 h_share⟩

/-- Constructor-facing bridge: satisfying assignment yields
common-factor success. -/
theorem cnfSharesFactor_of_exists_assignment {k : ℕ}
    (cnf : SyntacticCNF k) :
    (∃ assignment : Vector Bool k,
        evalCNF cnf assignment = true) →
      CNFSharesFactor cnf := by
  rintro ⟨a, ha⟩
  exact ⟨a,
    (evalCNF_true_iff_cnfSharesFactor a cnf).1 ha⟩

/-! ## Examples and tests

These definitions demonstrate the assignment-free SAT criterion on
concrete CNF instances. They are not part of the proof chain.
-/

/-!
### Representative Lean Validation Cases
-/

private def lit0Pos : Literal 1 :=
  { particle_idx := ⟨0, by decide⟩, polarity := true }

private def lit0Neg : Literal 1 :=
  { particle_idx := ⟨0, by decide⟩, polarity := false }

private def satUnitCNF : SyntacticCNF 1 := [[lit0Pos]]
private def unsatUnitCNF : SyntacticCNF 1 :=
  [[lit0Pos], [lit0Neg]]

private def aTrue1 : Vector Bool 1 :=
  ⟨#[true], by decide⟩
private def aFalse1 : Vector Bool 1 :=
  ⟨#[false], by decide⟩

private lemma aTrue1_get0 : aTrue1.get 0 = true := by
  rfl

private lemma aFalse1_get0 : aFalse1.get 0 = false := by
  rfl

example : evalCNF satUnitCNF aTrue1 = true := by
  simp [satUnitCNF, lit0Pos, evalCNF, evalClause,
    evalLiteral, aTrue1_get0]

example :
    cnfSharesFactor aTrue1 satUnitCNF := by
  exact (evalCNF_true_iff_cnfSharesFactor aTrue1
    satUnitCNF).1 (by
    simp [satUnitCNF, lit0Pos, evalCNF, evalClause,
      evalLiteral, aTrue1_get0])

example : evalCNF satUnitCNF aFalse1 = false := by
  simp [satUnitCNF, lit0Pos, evalCNF, evalClause,
    evalLiteral, aFalse1_get0]

example : ¬ CNFSharesFactor unsatUnitCNF := by
  intro h
  rcases exists_assignment_of_cnfSharesFactor
    (cnf := unsatUnitCNF) h with ⟨a, h_eval⟩
  have h_cases :
      a.get ⟨0, by decide⟩ = true ∨
        a.get ⟨0, by decide⟩ = false := by
    cases hbit : a.get ⟨0, by decide⟩ <;> simp [hbit]
  cases h_cases with
  | inl h_true =>
      have : evalCNF unsatUnitCNF a = false := by
        simp [unsatUnitCNF, lit0Pos, lit0Neg, evalCNF,
          evalClause, evalLiteral, h_true]
      rw [this] at h_eval
      contradiction
  | inr h_false =>
      have : evalCNF unsatUnitCNF a = false := by
        simp [unsatUnitCNF, lit0Pos, lit0Neg, evalCNF,
          evalClause, evalLiteral, h_false]
      rw [this] at h_eval
      contradiction

/-!
### Conditional Entropy Formulation: H(k|p) ↔ GCD

The information-theoretic characterization of
`literalSharesFactor`. Conditional entropy of a literal given an
assignment composite is zero iff the literal's prime divides the
composite — the GCD analog of Euclidean reduction in information
space.

By the LFTA (`log(n) = Σ v_p(n) · log(p)`), information
decomposes additively under prime factorization. The conditional
entropy of a literal given a composite measures how much NEW
information the literal provides:
- Zero when the literal's prime already divides the composite
  (GCD captures it)
- `log(p)` when the literal's prime is absent (full new
  information)

This is the bijective analog of GCD: just as `gcd(n, p) = p` iff
`p | n`, `H(literal | composite) = 0` iff
`literalSharesFactor`.
-/

/--
Conditional entropy of a literal given a composite number.
`H(literal | composite) = 0` when the literal's prime divides the
composite (the literal's information is already present — zero new
information), and `H(literal | composite) =
Real.log(literalAtom lit)` when it does not (the literal provides
full new information of `log(p)` nats).

This is the information-theoretic formulation of prime
divisibility: checking a literal is measuring its conditional
entropy.
-/
noncomputable def conditionalLiteralEntropy {k : ℕ}
    (composite : ℕ) (lit : Literal k) : ℝ :=
  if literalAtom lit ∣ composite then 0
  else Real.log (literalAtom lit)

/--
Conditional entropy of a clause given a composite: zero iff at
least one literal in the clause has zero conditional entropy
(shares a factor). A clause is satisfied iff some literal
contributes no new information.
-/
noncomputable def conditionalClauseEntropy {k : ℕ}
    (composite : ℕ) (clause : Clause k) : ℝ :=
  if ∃ lit ∈ clause,
      conditionalLiteralEntropy composite lit = 0
  then 0
  else (clause.map
    (conditionalLiteralEntropy composite)).sum

/--
Conditional entropy of a CNF given a composite: the sum of
clause-level conditional entropies. Zero iff every clause has zero
conditional entropy.
-/
noncomputable def conditionalCNFEntropy {k : ℕ}
    (composite : ℕ) (cnf : SyntacticCNF k) : ℝ :=
  (cnf.map (conditionalClauseEntropy composite)).sum

/-- Literal conditional entropy is non-negative. -/
theorem conditionalLiteralEntropy_nonneg {k : ℕ}
    (composite : ℕ) (lit : Literal k) :
    0 ≤ conditionalLiteralEntropy composite lit := by
  unfold conditionalLiteralEntropy
  split
  · exact le_refl 0
  · exact le_of_lt (Real.log_pos
      (by exact_mod_cast
        (literalAtom_prime lit).one_lt))

/--
The key bridge: `literalSharesFactor ↔ zero conditional entropy`.
A literal shares a factor with the assignment composite iff its
conditional entropy is zero — the information-theoretic
reformulation of prime divisibility.
-/
theorem literalSharesFactor_iff_zero_conditional_entropy
    {k : ℕ} (a : Vector Bool k) (lit : Literal k) :
    literalSharesFactor a lit ↔
      conditionalLiteralEntropy
        (assignmentCompositePrime a) lit = 0 := by
  unfold literalSharesFactor conditionalLiteralEntropy
  constructor
  · intro h; simp [h]
  · intro h
    split at h
    · assumption
    · exact absurd h (ne_of_gt (Real.log_pos
        (by exact_mod_cast
          (literalAtom_prime lit).one_lt)))

/-- Clause-level conditional entropy is non-negative. -/
theorem conditionalClauseEntropy_nonneg {k : ℕ}
    (composite : ℕ) (clause : Clause k) :
    0 ≤ conditionalClauseEntropy composite clause := by
  unfold conditionalClauseEntropy
  split
  · exact le_refl 0
  · exact List.sum_nonneg (fun x hx => by
      rw [List.mem_map] at hx
      rcases hx with ⟨lit, _, rfl⟩
      exact conditionalLiteralEntropy_nonneg composite
        lit)

/--
Clause-level bridge:
`clauseSharesFactor ↔ zero conditional clause entropy` for
nonempty clauses. The nonempty hypothesis is needed because an
empty clause has zero entropy (empty sum) but
`clauseSharesFactor` is vacuously false.
-/
theorem
    clauseSharesFactor_iff_zero_conditional_clause_entropy
    {k : ℕ} (a : Vector Bool k) (clause : Clause k)
    (h_nonempty : clause ≠ []) :
    clauseSharesFactor a clause ↔
      conditionalClauseEntropy
        (assignmentCompositePrime a) clause = 0 := by
  unfold clauseSharesFactor conditionalClauseEntropy
  constructor
  · rintro ⟨lit, h_mem, h_share⟩
    have h_zero :=
      (literalSharesFactor_iff_zero_conditional_entropy
        a lit).mp h_share
    simp [show ∃ lit ∈ clause,
        conditionalLiteralEntropy
          (assignmentCompositePrime a) lit = 0 from
      ⟨lit, h_mem, h_zero⟩]
  · intro h
    split at h
    · next h_exists =>
      rcases h_exists with ⟨lit, h_mem, h_zero⟩
      exact ⟨lit, h_mem,
        (literalSharesFactor_iff_zero_conditional_entropy
          a lit).mpr h_zero⟩
    · next h_not_exists =>
      push Not at h_not_exists
      exfalso
      have h_all_pos :
          ∀ lit ∈ clause,
            0 < conditionalLiteralEntropy
              (assignmentCompositePrime a) lit := by
        intro lit h_mem
        exact lt_of_le_of_ne
          (conditionalLiteralEntropy_nonneg _ lit)
          (Ne.symm (h_not_exists lit h_mem))
      obtain ⟨wit, h_wit_mem⟩ :
          ∃ w, w ∈ clause := by
        cases clause with
        | nil => exact absurd rfl h_nonempty
        | cons hd _ => exact ⟨hd, .head _⟩
      have h_wit_pos := h_all_pos wit h_wit_mem
      have h_sum_pos :
          0 < (clause.map
            (conditionalLiteralEntropy
              (assignmentCompositePrime a))).sum := by
        obtain ⟨pre, post, h_eq⟩ :=
          List.append_of_mem h_wit_mem
        rw [h_eq, List.map_append, List.map_cons,
          List.sum_append, List.sum_cons]
        have h_pre_nonneg :
            0 ≤ (pre.map
              (conditionalLiteralEntropy
                (assignmentCompositePrime a))).sum :=
          List.sum_nonneg (fun x hx => by
            rw [List.mem_map] at hx
            rcases hx with ⟨lit, _, rfl⟩
            exact conditionalLiteralEntropy_nonneg
              _ lit)
        have h_post_nonneg :
            0 ≤ (post.map
              (conditionalLiteralEntropy
                (assignmentCompositePrime a))).sum :=
          List.sum_nonneg (fun x hx => by
            rw [List.mem_map] at hx
            rcases hx with ⟨lit, _, rfl⟩
            exact conditionalLiteralEntropy_nonneg
              _ lit)
        linarith
      linarith

/-!
### CNF-Level Conditional Entropy Bridge

Extends the clause-level bridge
(`clauseSharesFactor_iff_zero_conditional_clause_entropy`)
to full CNFs:
`cnfSharesFactor a cnf ↔ conditionalCNFEntropy(composite, cnf) =
0`.

The proof: forward, if all clauses share factors then each clause
entropy is zero (by clause-level bridge), so the sum is zero.
Backward, if the sum of non-negative terms is zero, each term is
zero, so each clause shares a factor.
-/

/--
CNF-level bridge:
`cnfSharesFactor ↔ zero conditional CNF entropy`. A CNF shares
factors with the assignment composite iff the total conditional
entropy is zero — every clause's information is already present.

Requires each clause to be nonempty (same condition as
clause-level bridge).
-/
theorem
    cnfSharesFactor_iff_zero_conditional_cnf_entropy
    {k : ℕ} (a : Vector Bool k) (cnf : SyntacticCNF k)
    (h_clauses_nonempty : ∀ c ∈ cnf, c ≠ []) :
    cnfSharesFactor a cnf ↔
      conditionalCNFEntropy
        (assignmentCompositePrime a) cnf = 0 := by
  unfold cnfSharesFactor conditionalCNFEntropy
  constructor
  · intro h_all_share
    apply List.sum_eq_zero
    intro x hx
    rw [List.mem_map] at hx
    rcases hx with ⟨clause, h_mem, rfl⟩
    exact
      (clauseSharesFactor_iff_zero_conditional_clause_entropy
        a clause
        (h_clauses_nonempty clause h_mem)).mp
      (h_all_share clause h_mem)
  · intro h_sum_zero clause h_clause_mem
    have h_nonneg :
        ∀ c ∈ cnf,
          0 ≤ conditionalClauseEntropy
            (assignmentCompositePrime a) c :=
      fun c _ =>
        conditionalClauseEntropy_nonneg
          (assignmentCompositePrime a) c
    have h_clause_zero :
        conditionalClauseEntropy
          (assignmentCompositePrime a) clause = 0 := by
      by_contra h_ne
      have h_pos :
          0 < conditionalClauseEntropy
            (assignmentCompositePrime a) clause :=
        lt_of_le_of_ne
          (h_nonneg clause h_clause_mem)
          (Ne.symm h_ne)
      obtain ⟨pre, post, h_eq⟩ :=
        List.append_of_mem h_clause_mem
      rw [h_eq, List.map_append, List.map_cons,
        List.sum_append, List.sum_cons] at h_sum_zero
      have h_pre_nn :
          0 ≤ (pre.map
            (conditionalClauseEntropy
              (assignmentCompositePrime a))).sum :=
        List.sum_nonneg (fun x hx => by
          rw [List.mem_map] at hx
          rcases hx with ⟨c, hc, rfl⟩
          exact conditionalClauseEntropy_nonneg _ c)
      have h_post_nn :
          0 ≤ (post.map
            (conditionalClauseEntropy
              (assignmentCompositePrime a))).sum :=
        List.sum_nonneg (fun x hx => by
          rw [List.mem_map] at hx
          rcases hx with ⟨c, _, rfl⟩
          exact conditionalClauseEntropy_nonneg _ c)
      linarith
    exact
      (clauseSharesFactor_iff_zero_conditional_clause_entropy
        a clause
        (h_clauses_nonempty clause h_clause_mem)).mpr
      h_clause_zero

end InformationTheory
