-- EGPT — Electronic Graph Paper Theory
-- Copyright (C) 2026 Essam Abadir
-- Licensed under the DeSciX Community Source Code License (DCSL) v1.0.
-- See LICENSE and DeSciX_Community_License_v1.pdf in the repository root.
-- Provided WITHOUT ANY WARRANTY. See the DCSL for details.

module
public import InformationTheory.EntropyNumber.Int
public import Mathlib.Data.Rat.Defs
public import Mathlib.Data.Rat.Lemmas
public import Mathlib.Algebra.Order.Ring.Unbundled.Rat



/-!
# EntropyRat: Information-Theoretic Rationals

The rationals viewed as asymmetric particle history PMFs. An `EntropyRat` is a
`List Bool` in canonical form `sign :: 1…1 ++ 0…0` where the count of `true`s
is the numerator and the count of `false`s is the denominator.

## Main definitions

* `EntropyRat.IsCanonical` — predicate for canonical rational form.
* `EntropyRat` — the subtype `{ l : List Bool // EntropyRat.IsCanonical l }`.
* `EntropyRat.num` / `EntropyRat.den` / `EntropyRat.sign` — projections.
* `EntropyRat.ofRat` — the canonical form of a rational of Mathlib.

## Main results

* `EntropyRat.parts` — the facts of the canonical form, on the projections.
* `EntropyRat.toRat` — the rational a canonical form spells, by the constructor of `ℚ`.
* `entropyRatEquivRat` — the equivalence `EntropyRat ≃ ℚ` (`ofRat_toRat`, `toRat_ofRat`), free of
  `Classical.choice`.

## The transport side

`InformationTheory.Transport.EntropyNumber.Rat` holds one fact, `EntropyRat.toRat_eq_mkRat`, which
names Lean's `mkRat` and so depends on `Classical.choice`. This file is free of choice.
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

/--
A predicate asserting that a `List Bool` is in the canonical form for a
rational. The form is `sign :: 1...1 ++ 0...0`. We also enforce that the
rational is normalized (numerator and denominator are coprime), the denominator
is non-zero, and zero has a unique non-negative representation.
-/
def EntropyRat.IsCanonical (l : List Bool) : Prop :=
  ∃ (s : Bool) (p q : ℕ),
    l = [s] ++ List.replicate p true ++ List.replicate q false ∧
    q > 0 ∧
    Nat.Coprime p q ∧
    (p = 0 → s = true)

/--
An `EntropyRat` is a `List Bool` that is proven to be in the canonical,
normalized form for a rational number.
-/
abbrev EntropyRat := { l : List Bool // EntropyRat.IsCanonical l }

/-- A `ParticleWaveform` is a synonym for `EntropyRat`. -/
abbrev ParticleWaveform := EntropyRat

/-- Parses the numerator (count of `true`s) from a canonical rational list. -/
def EntropyRat.num (r : EntropyRat) : ℕ :=
  r.val.tail.count true

/-- Parses the denominator (count of `false`s) from a canonical rational
list. -/
def EntropyRat.den (r : EntropyRat) : ℕ :=
  r.val.tail.count false

/-- Parses the sign bit from a canonical rational list. -/
def EntropyRat.sign (r : EntropyRat) : Bool :=
  r.val.head (by
    rcases r.property with ⟨s, p, q, h_struct, _, _⟩
    rw [h_struct]; simp)

/-- Encodes a standard `ℚ` into its canonical, normalized `List Bool`
representation. -/
def EntropyRat.ofRat (q_in : ℚ) : EntropyRat :=
  let s := decide (0 ≤ q_in.num)
  let p := q_in.num.natAbs
  let q := q_in.den
  let l := [s] ++ List.replicate p true ++ List.replicate q false
  ⟨l, by
    use s, p, q
    refine ⟨rfl, q_in.den_pos, ?_, ?_⟩
    · simpa [p, q] using q_in.reduced
    · intro hp_eq_zero
      dsimp [s, p]
      have h_num_zero : q_in.num = 0 := Int.natAbs_eq_zero.mp hp_eq_zero
      rw [h_num_zero]; simp⟩

/-- THE PARTS OF A CANONICAL FORM: the list is its sign, then `num` trues, then `den` falses; the
denominator is positive, the two counts are coprime, and zero carries the sign `true`. The facts
the predicate `IsCanonical` holds, stated on the projections. -/
theorem EntropyRat.parts (r : EntropyRat) :
    r.val = [r.sign] ++ List.replicate r.num true ++ List.replicate r.den false ∧
    r.den > 0 ∧ Nat.Coprime r.num r.den ∧ (r.num = 0 → r.sign = true) := by
  rcases r with ⟨l, s, p, q, h, hq, hc, hz⟩
  subst h
  have hn : EntropyRat.num ⟨[s] ++ List.replicate p true ++ List.replicate q false,
      ⟨s, p, q, rfl, hq, hc, hz⟩⟩ = p := by
    simp [EntropyRat.num, List.count_append, List.count_replicate]
  have hd : EntropyRat.den ⟨[s] ++ List.replicate p true ++ List.replicate q false,
      ⟨s, p, q, rfl, hq, hc, hz⟩⟩ = q := by
    simp [EntropyRat.den, List.count_append, List.count_replicate]
  have hs : EntropyRat.sign ⟨[s] ++ List.replicate p true ++ List.replicate q false,
      ⟨s, p, q, rfl, hq, hc, hz⟩⟩ = s := by
    simp [EntropyRat.sign]
  rw [hn, hd, hs]
  exact ⟨rfl, hq, hc, hz⟩

/-- Decodes the rational `p/q` from its canonical `List Bool` representation, by the constructor
of `ℚ` itself: the canonical form already holds a positive denominator and coprime counts, so
nothing is normalised (`mkRat` is not called). -/
def EntropyRat.toRat (r : EntropyRat) : ℚ where
  num := if r.sign then (r.num : ℤ) else -(r.num : ℤ)
  den := r.den
  den_nz := Nat.pos_iff_ne_zero.mp r.parts.2.1
  reduced := by
    have h := r.parts.2.2.1
    cases r.sign <;> simpa using h

/-- the sign of the canonical form of a rational -/
theorem EntropyRat.ofRat_sign (q : ℚ) : (EntropyRat.ofRat q).sign = decide (0 ≤ q.num) := by
  simp [EntropyRat.ofRat, EntropyRat.sign]

/-- the numerator count of the canonical form of a rational -/
theorem EntropyRat.ofRat_num (q : ℚ) : (EntropyRat.ofRat q).num = q.num.natAbs := by
  simp [EntropyRat.ofRat, EntropyRat.num, List.count_append, List.count_replicate]

/-- the denominator count of the canonical form of a rational -/
theorem EntropyRat.ofRat_den (q : ℚ) : (EntropyRat.ofRat q).den = q.den := by
  simp [EntropyRat.ofRat, EntropyRat.den, List.count_append, List.count_replicate]

/-- a canonical form, decoded and encoded again, is itself -/
theorem EntropyRat.ofRat_toRat (r : EntropyRat) : EntropyRat.ofRat r.toRat = r := by
  apply Subtype.ext
  obtain ⟨hv, hq, hc, hz⟩ := r.parts
  rw [hv]
  show [decide (0 ≤ (if r.sign then (r.num : ℤ) else -(r.num : ℤ)))]
      ++ List.replicate (if r.sign then (r.num : ℤ) else -(r.num : ℤ)).natAbs true
      ++ List.replicate r.den false = _
  cases hs : r.sign with
  | true =>
    have h0 : (0 : ℤ) ≤ (r.num : ℤ) := Int.natCast_nonneg _
    simp only [ite_true, Int.natAbs_natCast, decide_eq_true h0]
  | false =>
    have hp : r.num ≠ 0 := fun h0 => by have := hz h0; rw [hs] at this; cases this
    have hlt : ¬ (0 : ℤ) ≤ -(r.num : ℤ) := fun h =>
      hp (Int.ofNat.inj (Int.le_antisymm (Int.neg_nonneg.mp h) (Int.natCast_nonneg _)))
    simp only [Bool.false_eq_true, ite_false, Int.natAbs_neg, Int.natAbs_natCast,
      decide_eq_false hlt]

/-- a rational, encoded and decoded again, is itself -/
theorem EntropyRat.toRat_ofRat (q : ℚ) : (EntropyRat.ofRat q).toRat = q := by
  apply Rat.ext
  · show (if (EntropyRat.ofRat q).sign then ((EntropyRat.ofRat q).num : ℤ)
        else -((EntropyRat.ofRat q).num : ℤ)) = q.num
    rw [EntropyRat.ofRat_sign, EntropyRat.ofRat_num]
    by_cases h : 0 ≤ q.num
    · rw [decide_eq_true h, if_pos rfl]; exact Int.natAbs_of_nonneg h
    · rw [decide_eq_false h, if_neg Bool.false_ne_true,
        Int.ofNat_natAbs_of_nonpos (Int.le_of_lt (Int.not_le.mp h)), Int.neg_neg]
  · exact EntropyRat.ofRat_den q

/-- The canonical equivalence `EntropyRat ≃ ℚ`: forward `toRat`, back `ofRat`. Both directions are
computable and the declaration prints `propext` and `Quot.sound` only. -/
def entropyRatEquivRat : EntropyRat ≃ ℚ where
  toFun := EntropyRat.toRat
  invFun := EntropyRat.ofRat
  left_inv := EntropyRat.ofRat_toRat
  right_inv := EntropyRat.toRat_ofRat

end InformationTheory
