-- EGPT — Electronic Graph Paper Theory
-- Copyright (C) 2026 Essam Abadir
-- Licensed under the DeSciX Community Source Code License (DCSL) v1.0.
-- See LICENSE and DeSciX_Community_License_v1.pdf in the repository root.
-- Provided WITHOUT ANY WARRANTY. See the DCSL for details.

module

public import LongWay.Common.TicketMirror

/-!
# Traditional: the budget's half, on the ticket read from its centre

A cut of the ticket of length `2n` read from its centre is a signed offset, an `EntropyInt`
(magnitude and one sign bit): the station holds `n + d` and the shadow `n − d`, and together they
hold the budget `2n` (`TicketMirror.entropyInt_offset_budget`). Read as rationals of the budget,
the station's part is `(n + d) / 2n` and the shadow's `(n − d) / 2n`.

## Main statements
* `parts_add`: station and shadow hold the budget: the two parts add to `1`.
* `one_state_iff_half`: station and shadow are one state exactly at `1/2`.
* `half_iff_centre`: `1/2` is exactly the cut at the centre, offset `0`.
* `every_rational_is_cut`: every rational is the station's part of some cut.

## What is not claimed
Nothing here is a statement about the zeros of `riemannZeta`, and nothing here states or proves
`RiemannHypothesis`. That a zero's real part is its budget's station part is NOT stated here.

Mathlib's rationals and reals are used; statements print `Classical.choice`. Not core.
-/

@[expose] public section

namespace InformationTheory
namespace Traditional
namespace BudgetHalf

/-- the station's part of the budget `2n` at the cut of offset `x`: `(n + d) / 2n` -/
noncomputable def stationPart (n : ℕ) (x : EntropyInt) : ℚ :=
  ((n : ℤ) + entropyIntEquivInt x : ℚ) / (2 * n)

/-- the shadow's part: `(n − d) / 2n` -/
noncomputable def shadowPart (n : ℕ) (x : EntropyInt) : ℚ :=
  ((n : ℤ) - entropyIntEquivInt x : ℚ) / (2 * n)

/-- STATION AND SHADOW HOLD THE BUDGET: the two parts add to one
(`TicketMirror.entropyInt_offset_budget`) -/
theorem parts_add (n : ℕ) (hn : 0 < n) (x : EntropyInt) : stationPart n x + shadowPart n x = 1 := by
  have h := TicketMirror.entropyInt_offset_budget n x
  have hn' : (2 * n : ℚ) ≠ 0 := by positivity
  unfold stationPart shadowPart
  rw [← add_div, div_eq_one_iff_eq hn']
  have h' : ((n : ℤ) + entropyIntEquivInt x) + ((n : ℤ) - entropyIntEquivInt x) = 2 * n := by linarith
  have h'' : (((n : ℤ) + entropyIntEquivInt x : ℤ) : ℚ) + (((n : ℤ) - entropyIntEquivInt x : ℤ) : ℚ)
      = ((2 * n : ℤ) : ℚ) := by rw [← Int.cast_add, h']
  push_cast at h'' ⊢
  linarith

/-- STATION AND SHADOW ARE ONE STATE EXACTLY AT ONE HALF -/
theorem one_state_iff_half (n : ℕ) (hn : 0 < n) (x : EntropyInt) :
    stationPart n x = shadowPart n x ↔ stationPart n x = 1 / 2 := by
  have h := parts_add n hn x
  constructor
  · intro e; linarith
  · intro e; linarith

/-- ONE HALF IS THE CUT AT THE CENTRE: offset zero -/
theorem half_iff_centre (n : ℕ) (hn : 0 < n) (x : EntropyInt) :
    stationPart n x = 1 / 2 ↔ entropyIntEquivInt x = 0 := by
  have hn' : (2 * n : ℚ) ≠ 0 := by positivity
  unfold stationPart
  rw [div_eq_iff hn']
  constructor
  · intro e; push_cast at e; exact_mod_cast (by linarith : (entropyIntEquivInt x : ℚ) = 0)
  · intro e; rw [e]; push_cast; ring

/-- EVERY RATIONAL IS THE STATION'S PART OF A CUT: budget `2n` with `n` the denominator, offset
`2·num − den` -/
theorem every_rational_is_cut (q : ℚ) : ∃ n : ℕ, 0 < n ∧ ∃ x : EntropyInt, stationPart n x = q := by
  refine ⟨q.den, q.den_pos, entropyIntEquivInt.symm (2 * q.num - q.den), ?_⟩
  unfold stationPart
  rw [Equiv.apply_symm_apply]
  rw [div_eq_iff (by positivity)]
  push_cast
  have h := Rat.mul_den_eq_num q
  linarith

end BudgetHalf
end Traditional
end InformationTheory
