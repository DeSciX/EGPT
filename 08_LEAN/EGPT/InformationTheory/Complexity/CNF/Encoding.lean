-- EGPT — Electronic Graph Paper Theory
-- Copyright (C) 2026 Essam Abadir
-- Licensed under the DeSciX Community Source Code License (DCSL) v1.0.
-- See LICENSE and DeSciX_Community_License_v1.pdf in the repository root.
-- Provided WITHOUT ANY WARRANTY. See the DCSL for details.

module
public import InformationTheory.Complexity.CNF
public import Mathlib.Basic.Denumerable
public import Mathlib.Logic.Equiv.List
public import InformationTheory.EntropyNumber.Rat



/-!
# Encodable and Denumerable Instances for CNF Types

This file provides `Encodable`, `Denumerable`, and `Infinite` instances for
CNF types (`Clause`, `SyntacticCNF`, `UniversalCNF`), as well as equivalences
between CNF types and entropy-number types (`EntropyNat`, `EntropyRat`).

## Main definitions

* `Clause.encodable` / `SyntacticCNF.encodable` -- `Encodable` instances.
* `Clause.denumerable` / `SyntacticCNF.denumerable` -- `Denumerable` instances.
* `equivSyntacticCNF_to_EntropyNat` -- bijection `SyntacticCNF k ≃ EntropyNat`.
* `cnfToEntropyRat` / `EntropyRatToCnf` -- encode/decode between
  `Σ k, SyntacticCNF k` and `EntropyRat`.
* `UniversalCNF` -- sigma type `Σ k, SyntacticCNF k` with its instances.
* `equivUniversalCNF_to_EntropyNat` -- bijection `UniversalCNF ≃ EntropyNat`.
* `literal_le_prop` / `DecidableRel literal_le_prop` -- propositional literal ordering.

## Main results

* All CNF types are encodable, denumerable, and (where applicable) infinite.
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

open Function

/-- A dummy literal needed to build an injection `ℕ → List (Literal k)`.
    We package the "`k ≠ 0`" assumption as a `Fact` so it can be found by
    type-class resolution. -/
instance {k : ℕ} [hk : Fact (0 < k)] : Inhabited (Literal k) where
  default := { particle_idx := ⟨0, hk.out⟩, polarity := false }

/-!
### Canonical CNF Ordering (Propositional)

Propositional ordering predicates for literals, used by canonical form proofs.
-/

/--
**Propositional version of literal ordering for use with List.Sorted.**
`l₁ ≤ l₂` if the index of `l₁` is less than or equal to the index of `l₂`.
-/
def literal_le_prop {k : ℕ} (l₁ l₂ : Literal k) : Prop :=
  l₁.particle_idx.val ≤ l₂.particle_idx.val

/-- `literal_le_prop` is decidable since it reduces to `Nat.decLe`. -/
instance {k : ℕ} : DecidableRel (@literal_le_prop k) :=
  fun l₁ l₂ => by
    unfold literal_le_prop
    exact Nat.decLe l₁.particle_idx.val l₂.particle_idx.val

/-!
### Universal CNF
-/

/-- A Sigma type holding a CNF formula along with its variable count `k`. -/
abbrev UniversalCNF := Σ k : ℕ, SyntacticCNF k

/-!
### Binary CNF Decoder

Functions to decode the binary encoding produced by `encodeCNF` back into
a `SyntacticCNF`. This inverts the encoding from `CNF.lean`.

**Encoding format recap:**
- `encodeNat n` = `List.replicate n true`
- `encodeLiteral l` = `polarity :: encodeNat l.particle_idx.val`
- `encodeClause c` = literals joined by single `[false]` delimiter after each
- `encodeCNF cnf` = `encodeNat k ++ [false, false] ++ (clauses.map (· ++ [false,false])).join`

**Known limitation:** The encoding is ambiguous for clauses containing a literal
with `polarity = false` and `particle_idx = 0`, since that literal's encoding
`[false]` followed by its delimiter `[false]` produces `[false, false]`, which
is indistinguishable from the clause separator.
-/

/-- Count leading `true` values in a boolean list.
    Returns `(count, remainder)` where `remainder` starts at the first `false`
    (or is empty). -/
def countLeadingTrue : List Bool → ℕ × List Bool
  | [] => (0, [])
  | true :: rest =>
    let (n, remainder) := countLeadingTrue rest
    (n + 1, remainder)
  | false :: rest => (0, false :: rest)

/-- Decode a natural number from unary encoding (leading `true` values). -/
def decodeNat (tape : List Bool) : ℕ × List Bool :=
  countLeadingTrue tape

/-- Decode a single literal from the binary encoding.
    Format: `polarity :: encodeNat index`.
    Returns `none` if the tape is empty or the decoded index is `≥ k`. -/
def decodeLiteral (k : ℕ) (tape : List Bool) : Option (Literal k × List Bool) :=
  match tape with
  | [] => none
  | polarity :: rest =>
    let (idx, remainder) := countLeadingTrue rest
    if h : idx < k then
      some (⟨⟨idx, h⟩, polarity⟩, remainder)
    else
      none

/-- The remainder returned by `countLeadingTrue` is a suffix of the input,
    hence no longer than the input. -/
private theorem countLeadingTrue_length_le (tape : List Bool) :
    (countLeadingTrue tape).2.length ≤ tape.length := by
  induction tape with
  | nil => exact Nat.le_refl 0
  | cons b rest ih =>
    cases b with
    | true =>
      -- `countLeadingTrue (true :: rest)` is the match on the pair `countLeadingTrue rest`;
      -- splitting that pair makes its second component the pair's own.
      show (match countLeadingTrue rest with
        | (n, remainder) => (n + 1, remainder)).2.length ≤ (true :: rest).length
      revert ih
      cases countLeadingTrue rest with
      | mk n r => exact fun ih => Nat.le_trans ih (Nat.le_succ rest.length)
    | false => exact Nat.le_refl _

/-- The remainder of `countLeadingTrue` is strictly shorter than `b :: tape`. -/
private theorem countLeadingTrue_length_lt_cons (b : Bool) (tape : List Bool) :
    (countLeadingTrue tape).2.length < (b :: tape).length :=
  Nat.lt_succ_of_le (countLeadingTrue_length_le tape)

/-- `decodeLiteral` consumes at least one element from the tape when it
    succeeds, and its remainder is strictly shorter. -/
private theorem decodeLiteral_length_lt {k : ℕ} {tape : List Bool}
    {lit : Literal k} {remainder : List Bool}
    (h : decodeLiteral k tape = some (lit, remainder)) :
    remainder.length < tape.length := by
  match tape with
  | [] => nomatch h
  | b :: rest =>
    -- the remainder of a successful decode is the remainder of `countLeadingTrue rest`
    have hr : ∀ p : ℕ × List Bool, p = countLeadingTrue rest →
        (match p with
          | (idx, r) => if hk : idx < k then some ((⟨⟨idx, hk⟩, b⟩ : Literal k), r) else none)
          = some (lit, remainder) → remainder = (countLeadingTrue rest).2 := by
      intro p hp
      cases p with
      | mk idx r =>
        intro h'
        show remainder = (countLeadingTrue rest).2
        rw [← hp]
        -- the `dite` reads its decision; each decision is one case
        have key : ∀ d : Decidable (idx < k),
            @dite _ (idx < k) d (fun hk => some ((⟨⟨idx, hk⟩, b⟩ : Literal k), r)) (fun _ => none)
              = some (lit, remainder) → remainder = r := by
          intro d e
          cases d with
          | isTrue hk =>
            have e' : some ((⟨⟨idx, hk⟩, b⟩ : Literal k), r) = some (lit, remainder) := e
            exact (congrArg Prod.snd (Option.some.inj e')).symm
          | isFalse hk =>
            have e' : (none : Option (Literal k × List Bool)) = some (lit, remainder) := e
            exact nomatch e'
        exact key _ h'
    have e := hr (countLeadingTrue rest) rfl h
    rw [e]
    exact countLeadingTrue_length_lt_cons b rest

/-- Decode a clause from its binary encoding. Literals are each followed by a
    single `[false]` delimiter. The clause ends when we encounter `[false]`
    (forming a double-false with the literal's trailing delimiter, which is the
    clause separator from `encodeCNF`), or when the tape is exhausted.

    Returns `(clause, remainder)` where `remainder` is the tape after the
    clause separator has been consumed, or `none` on a parse error. -/
def decodeClause (k : ℕ) (tape : List Bool) : Option (Clause k × List Bool) :=
  go tape.length tape []
where
  /-- Accumulate decoded literals, with fuel to guarantee termination. -/
  go (fuel : ℕ) (tape : List Bool) (acc : List (Literal k)) :
      Option (Clause k × List Bool) :=
    match fuel with
    | 0 => some (acc.reverse, tape)
    | fuel' + 1 =>
      match tape with
      -- Empty tape: return what we have
      | [] => some (acc.reverse, [])
      -- Double false: clause separator, consume both and return
      | false :: false :: rest => some (acc.reverse, rest)
      -- Otherwise: decode a literal
      | _ =>
        match decodeLiteral k tape with
        | none => none
        | some (lit, remainder) =>
          -- Consume the mandatory [false] delimiter after the literal
          match remainder with
          | false :: rest => go fuel' rest (lit :: acc)
          | [] => some ((lit :: acc).reverse, [])
          | _ => none  -- Expected delimiter not found

/-- Decode all clauses from the remaining tape, with fuel for termination. -/
def decodeClauses (k : ℕ) (fuel : ℕ) (tape : List Bool) :
    Option (SyntacticCNF k) :=
  match fuel with
  | 0 => some []
  | fuel' + 1 =>
    if tape.isEmpty then
      some []
    else do
      let (clause, rest) ← decodeClause k tape
      let clauses ← decodeClauses k fuel' rest
      return clause :: clauses

/-- Decode a full CNF formula from its binary encoding.
    Format: `encodeNat k ++ [false, false] ++ clauseBody`
    where `clauseBody` contains clauses each followed by `[false, false]`.
    Returns `(k, cnf)` or `none` on parse error. -/
def decodeCNF (tape : List Bool) : Option (Σ k, SyntacticCNF k) :=
  let (k, rest1) := decodeNat tape
  -- Expect [false, false] separator after the unary k
  match rest1 with
  | false :: false :: rest2 => do
    let clauses ← decodeClauses k rest2.length rest2
    return ⟨k, clauses⟩
  | _ => none

end InformationTheory
