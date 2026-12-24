-- EGPT — Electronic Graph Paper Theory
-- Copyright (C) 2026 Essam Abadir
-- Licensed under the DeSciX Community Source Code License (DCSL) v1.0.
-- See LICENSE and DeSciX_Community_License_v1.pdf in the repository root.
-- Provided WITHOUT ANY WARRANTY. See the DCSL for details.

module

public import InformationTheory.EntropyNumber.Real
public import InformationTheory.Transport.EntropyNumber.Rat

/-!
# Transport of `InformationTheory.EntropyNumber.Real`

This file holds the readings of `InformationTheory.EntropyNumber.Real` in Mathlib's reals and cardinals: the declarations of that
file that depend on `Classical.choice`, moved here unchanged. The core file is free of choice.

## Declarations

* `wholeRead`, `fracRead`, `evaluate_binary_sequence` — the reader of a bit stream as a real number,
  `(ℕ → Bool) → ℝ`.
* `entropyRealEquivReal` — an equivalence `EntropyReal ≃ ℝ`, taken from the equality of the two
  cardinals by `Classical.choice`.
* `cardinal_entropyReal_eq_two_pow_aleph0` — `#EntropyReal = 2 ^ ℵ₀`.
* `cardinal_entropyReal` — `#EntropyReal = ℶ₁`.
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

open Cardinal

/-- The cardinality of `EntropyReal` (functions from `EntropyNat` to `Bool`)
is `2 ^ ℵ₀`. -/
lemma cardinal_entropyReal_eq_two_pow_aleph0 :
    Cardinal.mk EntropyReal = 2 ^ Cardinal.aleph0 := by
  calc
    Cardinal.mk EntropyReal
      = Cardinal.mk (ℕ → Bool)             := Cardinal.mk_congr entropyRealEquivFunNat
    _ = Cardinal.mk Bool ^ Cardinal.mk ℕ   := by rw [Cardinal.power_def]
    _ = 2 ^ Cardinal.aleph0                := by aesop

/-- THE FRACTIONAL DIGITS READ: the odd bits of a stream, most significant first, read as a
number in `[0, 1]` by the standard binary series. The fractional part of
`evaluate_binary_sequence`, which is its one owner -/
noncomputable def fracRead (seq : ℕ → Bool) : ℝ :=
  ∑' n : ℕ, (if seq (2 * n + 1) then (1 : ℝ) else 0) / (2 ^ (n + 1) : ℝ)

/-- THE WHOLE DIGITS READ: the even bits of a stream (bit `0` the sign, then the whole digits,
least significant first) read as a signed whole number. The whole part of
`evaluate_binary_sequence`, which is its one owner -/
noncomputable def wholeRead (seq : ℕ → Bool) : ℤ :=
  (if seq (2 * 0) then 1 else -1) *
    (∑' n : ℕ, (if seq (2 * (n + 1)) then (1 : ℤ) else 0) * (2 ^ n : ℤ))

/-- THE READER of a bit stream (`ℕ → Bool`) as a real number: an explicit map, the whole part
`wholeRead` plus the fractional part `fracRead`.

- The even bits spell an integer (bit `0` the sign, then the whole digits).
- The odd bits spell a fractional part in `[0, 1]` by the standard binary series.

Both parts are infinite sums (`tsum`) and the value is one of Mathlib's reals, so the declaration
is `noncomputable` and `#print axioms evaluate_binary_sequence` lists `Classical.choice`. That the
reader reaches every real is `read_digitsOf` (`LongWay/Transport/RealReading.lean`). -/
noncomputable def evaluate_binary_sequence (seq : ℕ → Bool) : ℝ :=
  (wholeRead seq : ℝ) + fracRead seq

/-- The hierarchy's bijection `EntropyReal ≃ ℝ`, taken by `Classical.choice` from the equality of
the two cardinals (`cardinal_entropyReal_eq_two_pow_aleph0`, `Cardinal.mk_real`). Neither of its
directions is the formatter `evaluate_binary_sequence`.

The formatter is a different statement: it is onto ℝ and one-to-one on the streams up to equal
value (`entropyRealReadEquiv`, `LongWay/Transport/RealReading.lean`); it is not a bijection of
`EntropyReal`. -/
noncomputable def entropyRealEquivReal : EntropyReal ≃ ℝ :=
  have h : mk EntropyReal = mk ℝ := by
    calc
      mk EntropyReal = 2 ^ aleph0 := cardinal_entropyReal_eq_two_pow_aleph0
      _           = #ℝ         := (Cardinal.mk_real).symm
  Classical.choice (Cardinal.eq.1 h)

/-- The cardinality of `EntropyReal` is `ℶ₁` (beth one). -/
lemma cardinal_entropyReal :
    Cardinal.mk EntropyReal = Cardinal.beth 1 := by
  rw [cardinal_entropyReal_eq_two_pow_aleph0]
  simp [Cardinal.beth_one]

end InformationTheory
