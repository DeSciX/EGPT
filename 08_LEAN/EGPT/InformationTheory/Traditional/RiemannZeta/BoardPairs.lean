-- EGPT — Electronic Graph Paper Theory
-- Copyright (C) 2026 Essam Abadir
-- Licensed under the DeSciX Community Source Code License (DCSL) v1.0.
-- See LICENSE and DeSciX_Community_License_v1.pdf in the repository root.
-- Provided WITHOUT ANY WARRANTY. See the DCSL for details.

module

public import InformationTheory.Traditional.RiemannZeta.BoardSum
public import Mathlib.Analysis.SpecialFunctions.Trigonometric.Basic

/-!
# Traditional: BoardPairs: the board's zeros, written out, in pairs

BP1: for t ≥ 1 the board's sum is zero exactly at s = (2m + 1)·π·i, m any integer.
BP2 (the pair): if s is a zero then so is −s: station against shadow.
BP3: a mode of energy c read at level j (scale c·2^j) has its zeros at s·c·2^j = (2m + 1)·π·i:
     the zeros are counted in the mode's own unit.
-/

/-! In the standard dress (`Traditional/`), outside the core; statements print `Classical.choice`. -/

@[expose] public section

namespace InformationTheory
namespace Traditional
namespace BoardPairs

open BoardSum

/-- BP1. The board's zeros, written out -/
theorem zeros_written (t : ℕ) (ht : t ≠ 0) (s : ℂ) :
    boardSum t s = 0 ↔ ∃ m : ℤ, s = (2 * m + 1) * (Real.pi * Complex.I) := by
  rw [boardSum_zero_iff t ht, ← Complex.exp_pi_mul_I, Complex.exp_eq_exp_iff_exists_int]
  constructor
  · rintro ⟨n, hn⟩
    refine ⟨-n - 1, ?_⟩
    push_cast
    linear_combination (-1 : ℂ) * hn
  · rintro ⟨m, hm⟩
    refine ⟨-m - 1, ?_⟩
    push_cast
    linear_combination (-1 : ℂ) * hm

/-- BP2. The pair: station against shadow -/
theorem zeros_in_pairs (t : ℕ) (s : ℂ) (h : boardSum t s = 0) : boardSum t (-s) = 0 := by
  rw [boardSum_pair, h, mul_zero]

/-- BP3. A mode of energy c at level j: its zeros in the mode's own unit -/
theorem mode_level_zeros (s c : ℂ) (j : ℕ) :
    boardSum 1 (s * c * 2 ^ j) = 0 ↔ ∃ m : ℤ, s * c * 2 ^ j = (2 * m + 1) * (Real.pi * Complex.I) :=
  zeros_written 1 one_ne_zero _

end BoardPairs
end Traditional
end InformationTheory
