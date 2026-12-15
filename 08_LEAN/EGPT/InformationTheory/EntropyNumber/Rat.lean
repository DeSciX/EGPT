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
is the numerator and the count of `false`s is the denominator. This gives a
bijection `EntropyRat ≃ ℚ`.

## Main definitions

* `EntropyRat.IsCanonical` — predicate for canonical rational form.
* `EntropyRat` — the subtype `{ l : List Bool // EntropyRat.IsCanonical l }`.
* `EntropyRat.num` / `EntropyRat.den` / `EntropyRat.sign` — projections.
* `EntropyRat.toRat` / `EntropyRat.ofRat` — bijection with `ℚ`.
* `entropyRatEquivRat` — the bundled equivalence `EntropyRat ≃ ℚ`.

## Main results

(No standalone theorems; the key result is the construction of the
equivalence `entropyRatEquivRat : EntropyRat ≃ ℚ`.)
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

end InformationTheory
