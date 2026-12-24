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
# The encoding of the CNF types: the choice-free part

This file holds the type `UniversalCNF`, the ordering of literals and the decoding functions
(`decodeNat`, `decodeLiteral`, `decodeClause`, `decodeClauses`, `decodeCNF`) for the CNF types
(`Clause`, `SyntacticCNF`, `UniversalCNF`).

## Main definitions

* `UniversalCNF` -- sigma type `Σ k, SyntacticCNF k`.
* `literal_le_prop` / `DecidableRel literal_le_prop` -- propositional literal ordering.

## Main results

* `decodeCNF_encodeCNF` -- `decodeCNF (encodeCNF cnf) = some ⟨k, cnf⟩`.
* `encodeCNF_injective` -- distinct CNFs over `k` variables have distinct tapes.

This file is free of choice. The one bijection of CNFs with `EntropyNat` is `cnfEquivEntropyNat`
(`Isomorphisms/CNF/CNFAsEntropyNat.lean`).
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
- `encodeLiteral l` = `polarity :: encodeNat (l.particle_idx.val + 1)`
- `encodeClause c` = literals joined by single `[false]` delimiter after each
- `encodeCNF cnf` = `encodeNat k ++ [false, false] ++ (clauses.map (· ++ [false,false])).join`

A literal holds at least one `true` after its polarity bit, so a literal followed by its
delimiter is never `[false, false]`: the decoder inverts the encoder
(`decodeCNF_encodeCNF`), and `encodeCNF` is injective (`encodeCNF_injective`).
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
    Format: `polarity :: encodeNat (index + 1)`.
    Returns `none` if the tape is empty, holds no `true` after the polarity, or the decoded
    index is `≥ k`. -/
def decodeLiteral (k : ℕ) (tape : List Bool) : Option (Literal k × List Bool) :=
  match tape with
  | [] => none
  | polarity :: rest =>
    match countLeadingTrue rest with
    | (0, _) => none
    | (idx + 1, remainder) =>
      if h : idx < k then
        some (⟨⟨idx, h⟩, polarity⟩, remainder)
      else
        none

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

/-! ### The decoder inverts the encoder -/

/-- the body of a clause: each literal followed by its `false` delimiter -/
private def clauseBody {k : ℕ} (c : Clause k) : List Bool :=
  (c.map fun l => encodeLiteral l ++ [false]).flatten

private theorem foldl_encodeClause {k : ℕ} :
    ∀ (c : Clause k) (acc : List Bool),
      c.foldl (fun acc l => List.append acc (List.append (encodeLiteral l) [false])) acc
        = acc ++ clauseBody c
  | [], acc => (List.append_nil acc).symm
  | l :: c, acc => by
    show c.foldl _ (List.append acc (List.append (encodeLiteral l) [false])) = _
    rw [foldl_encodeClause c]
    show (acc ++ (encodeLiteral l ++ [false])) ++ clauseBody c
      = acc ++ ((encodeLiteral l ++ [false]) ++ clauseBody c)
    rw [List.append_assoc]

private theorem encodeClause_eq {k : ℕ} (c : Clause k) : encodeClause c = clauseBody c :=
  (foldl_encodeClause c []).trans (List.nil_append _)

private theorem countLeadingTrue_replicate (r : List Bool) :
    ∀ n : ℕ, countLeadingTrue (List.replicate n true ++ false :: r) = (n, false :: r)
  | 0 => rfl
  | n + 1 => by
    show (match countLeadingTrue (List.replicate n true ++ false :: r) with
      | (m, remainder) => (m + 1, remainder)) = (n + 1, false :: r)
    rw [countLeadingTrue_replicate r n]

private theorem decodeLiteral_encode {k : ℕ} (l : Literal k) (r : List Bool) :
    decodeLiteral k (encodeLiteral l ++ false :: r) = some (l, false :: r) := by
  obtain ⟨⟨i, hi⟩, p⟩ := l
  show (match countLeadingTrue (List.replicate (i + 1) true ++ false :: r) with
    | (0, _) => none
    | (idx + 1, remainder) =>
      if h : idx < k then some ((⟨⟨idx, h⟩, p⟩ : Literal k), remainder) else none) = _
  rw [countLeadingTrue_replicate r (i + 1)]
  exact dif_pos hi

/-- a clause's body, then the separator, decodes to the clause, given fuel for its literals -/
private theorem decodeClause_go_encode {k : ℕ} (rest : List Bool) :
    ∀ (c : Clause k) (acc : List (Literal k)) (fuel : ℕ), (clauseBody c).length < fuel →
      decodeClause.go k fuel (clauseBody c ++ false :: false :: rest) acc
        = some (acc.reverse ++ c, rest)
  | [], acc, fuel + 1, _ => by
    show some (acc.reverse, rest) = some (acc.reverse ++ [], rest)
    rw [List.append_nil]
  | ⟨⟨i, hi⟩, p⟩ :: c, acc, fuel + 1, hf => by
    have hlen : (clauseBody c).length < fuel := by
      have e : (clauseBody ((⟨⟨i, hi⟩, p⟩ : Literal k) :: c)).length
          = (i + 3) + (clauseBody c).length := by
        show ((p :: List.replicate (i + 1) true) ++ [false] ++ clauseBody c).length = _
        rw [List.length_append, List.length_append, List.length_cons, List.length_replicate,
          List.length_singleton]
      rw [e] at hf
      exact Nat.lt_of_lt_of_le (Nat.lt_add_of_pos_left (Nat.succ_pos _))
        (Nat.le_of_lt_succ hf)
    have htape : clauseBody ((⟨⟨i, hi⟩, p⟩ : Literal k) :: c) ++ false :: false :: rest
        = p :: true :: (List.replicate i true ++ false :: (clauseBody c ++ false :: false :: rest)) := by
      show (p :: List.replicate (i + 1) true) ++ [false] ++ clauseBody c ++ false :: false :: rest = _
      simp only [List.replicate_succ, List.cons_append, List.append_assoc, List.singleton_append,
        List.nil_append]
    have hlit : decodeLiteral k (p :: true :: (List.replicate i true ++
        false :: (clauseBody c ++ false :: false :: rest)))
        = some (⟨⟨i, hi⟩, p⟩, false :: (clauseBody c ++ false :: false :: rest)) := by
      have := decodeLiteral_encode (⟨⟨i, hi⟩, p⟩ : Literal k) (clauseBody c ++ false :: false :: rest)
      simpa only [encodeLiteral, encodeNat, List.replicate_succ, List.cons_append] using this
    rw [htape]
    cases p with
    | false =>
      show (match decodeLiteral k (false :: true :: (List.replicate i true ++
          false :: (clauseBody c ++ false :: false :: rest))) with
        | none => none
        | some (lit, remainder) =>
          match remainder with
          | false :: rest => decodeClause.go k fuel rest (lit :: acc)
          | [] => some ((lit :: acc).reverse, [])
          | _ => none) = _
      rw [hlit]
      show decodeClause.go k fuel (clauseBody c ++ false :: false :: rest) (_ :: acc) = _
      rw [decodeClause_go_encode rest c _ fuel hlen, List.reverse_cons, List.append_assoc]
      rfl
    | true =>
      show (match decodeLiteral k (true :: true :: (List.replicate i true ++
          false :: (clauseBody c ++ false :: false :: rest))) with
        | none => none
        | some (lit, remainder) =>
          match remainder with
          | false :: rest => decodeClause.go k fuel rest (lit :: acc)
          | [] => some ((lit :: acc).reverse, [])
          | _ => none) = _
      rw [hlit]
      show decodeClause.go k fuel (clauseBody c ++ false :: false :: rest) (_ :: acc) = _
      rw [decodeClause_go_encode rest c _ fuel hlen, List.reverse_cons, List.append_assoc]
      rfl

/-- the clauses' tape: each clause's body followed by the separator -/
private def clausesTape {k : ℕ} (cnf : SyntacticCNF k) : List Bool :=
  (cnf.map fun c => clauseBody c ++ [false, false]).flatten

private theorem decodeClauses_encode {k : ℕ} :
    ∀ (cnf : SyntacticCNF k) (fuel : ℕ), (clausesTape cnf).length ≤ fuel →
      decodeClauses k fuel (clausesTape cnf) = some cnf
  | [], 0, _ => rfl
  | [], _ + 1, _ => rfl
  | c :: cnf, 0, hf => by
    have : (clausesTape (c :: cnf)).length = (clauseBody c).length + 2 + (clausesTape cnf).length := by
      show (clauseBody c ++ [false, false] ++ clausesTape cnf).length = _
      rw [List.length_append, List.length_append]; rfl
    rw [this] at hf
    exact absurd hf (Nat.not_le_of_lt (Nat.lt_of_lt_of_le (Nat.succ_pos 1)
      (Nat.le_trans (Nat.le_add_left 2 _) (Nat.le_add_right _ _))))
  | c :: cnf, fuel + 1, hf => by
    have htape : clausesTape (c :: cnf) = clauseBody c ++ false :: false :: clausesTape cnf := by
      show clauseBody c ++ [false, false] ++ clausesTape cnf = _
      rw [List.append_assoc]; rfl
    have hlen : (clausesTape (c :: cnf)).length
        = (clauseBody c).length + 2 + (clausesTape cnf).length := by
      rw [htape, List.length_append, List.length_cons, List.length_cons]
      show (clauseBody c).length + ((clausesTape cnf).length + 2) = _
      rw [Nat.add_comm (clausesTape cnf).length 2, ← Nat.add_assoc]
    have hne : (clausesTape (c :: cnf)).isEmpty = false := by
      rw [htape]; cases clauseBody c <;> rfl
    have hc : decodeClause k (clausesTape (c :: cnf)) = some (c, clausesTape cnf) := by
      show decodeClause.go k (clausesTape (c :: cnf)).length (clausesTape (c :: cnf)) [] = _
      rw [hlen]
      conv => lhs; arg 3; rw [htape]
      rw [decodeClause_go_encode (clausesTape cnf) c [] _
        (Nat.lt_of_lt_of_le (Nat.lt_succ_self _)
          (Nat.le_trans (Nat.le_add_right _ 1) (Nat.le_add_right _ _)))]
      rfl
    have hrest : (clausesTape cnf).length ≤ fuel := by
      rw [hlen] at hf
      have h1 : (clausesTape cnf).length + 1 ≤ (clauseBody c).length + 2 + (clausesTape cnf).length := by
        rw [Nat.add_comm ((clauseBody c).length + 2) (clausesTape cnf).length]
        exact Nat.add_le_add_left (Nat.le_add_left 1 ((clauseBody c).length + 1)) _
      exact Nat.le_of_succ_le_succ (Nat.le_trans h1 hf)
    show (if (clausesTape (c :: cnf)).isEmpty then some [] else do
      let (clause, rest) ← decodeClause k (clausesTape (c :: cnf))
      let clauses ← decodeClauses k fuel rest
      return clause :: clauses) = _
    rw [hne, if_neg Bool.false_ne_true, hc]
    show (decodeClauses k fuel (clausesTape cnf)).bind (fun clauses => some (c :: clauses)) = _
    rw [decodeClauses_encode cnf fuel hrest]
    rfl

private theorem encodeCNF_eq {k : ℕ} (cnf : SyntacticCNF k) :
    encodeCNF cnf = List.replicate k true ++ false :: false :: clausesTape cnf := by
  show List.replicate k true ++ ([false, false] ++
    List.foldl List.append [] (cnf.map fun c => List.append (encodeClause c) [false, false])) = _
  rw [foldl_List_append_eq_foldl_append, foldl_append_nil_eq_flatten]
  have : (cnf.map fun c => List.append (encodeClause c) [false, false])
      = cnf.map fun c => clauseBody c ++ [false, false] := by
    congr 1; funext c; rw [encodeClause_eq]; rfl
  rw [this]; rfl

/-- **The decoder inverts the encoder.** -/
theorem decodeCNF_encodeCNF {k : ℕ} (cnf : SyntacticCNF k) :
    decodeCNF (encodeCNF cnf) = some ⟨k, cnf⟩ := by
  rw [encodeCNF_eq]
  show (match countLeadingTrue (List.replicate k true ++ false :: false :: clausesTape cnf) with
    | (k', rest1) =>
      match rest1 with
      | false :: false :: rest2 => (decodeClauses k' rest2.length rest2).bind
          (fun clauses => some (⟨k', clauses⟩ : Σ k, SyntacticCNF k))
      | _ => none) = _
  rw [countLeadingTrue_replicate]
  show (decodeClauses k (clausesTape cnf).length (clausesTape cnf)).bind _ = _
  rw [decodeClauses_encode cnf _ (Nat.le_refl _)]
  rfl

/-- **The encoder is injective.** -/
theorem encodeCNF_injective (k : ℕ) : Function.Injective (@encodeCNF k) := by
  intro a b h
  have e : some (⟨k, a⟩ : Σ k, SyntacticCNF k) = some (⟨k, b⟩ : Σ k, SyntacticCNF k) := by
    rw [← decodeCNF_encodeCNF a, ← decodeCNF_encodeCNF b, h]
  exact eq_of_heq (Sigma.mk.inj_iff.mp (Option.some.inj e)).2

end InformationTheory
