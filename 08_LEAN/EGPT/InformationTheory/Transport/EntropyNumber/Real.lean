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

/-- The "Clean Forward Trip": an explicit, constructive surjection from
information space (`ℕ → Bool`) to the classical continuum (`ℝ`).

We split the infinite sequence of bits into even and odd indices:
- The even bits encode an integer (sign + finite binary expansion).
- The odd bits encode a fractional part in `[0, 1]` via standard binary series.

This proves constructively that the discrete information space can generate
every point in the continuous real line, without invoking `Classical.choice`. -/
noncomputable def evaluate_binary_sequence (seq : ℕ → Bool) : ℝ :=
  (wholeRead seq : ℝ) + fracRead seq

/-- The emergent reals have exactly the same cardinality as `ℝ`
(the continuum).

While the forward map (`evaluate_binary_sequence`) is a constructive
surjection, the return map (`ℝ → EntropyReal`) requires `Classical.choice`
to select a canonical binary representation for duals (e.g., `0.0111...` vs
`0.1000...`). We isolate this classical dependency to the `Equiv` itself,
keeping the generative forward direction clean. -/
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
