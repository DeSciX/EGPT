-- EGPT — Electronic Graph Paper Theory
-- Copyright (C) 2026 Essam Abadir
-- Licensed under the DeSciX Community Source Code License (DCSL) v1.0.
-- See LICENSE and DeSciX_Community_License_v1.pdf in the repository root.
-- Provided WITHOUT ANY WARRANTY. See the DCSL for details.

module

public import Mathlib.Analysis.SpecialFunctions.Complex.Log

/-!
# Traditional: BoardSum: the board's own sum at the weight e^(−s·K), its shift, its pair, its zeros

NAMES. The board at t levels; the population is its 2^t records; box K = the count of trues;
box K holds C(t, K) records. `boardSum t s` is the population's sum of e^(−s·K), per record.
Station and shadow are the K trues and the t − K falses of a record.

BS1 (closed form): boardSum t s = ((1 + e^(−s))/2)^t.
BS2 (shift): reading K + j in place of K multiplies the sum by e^(−s·j); no zero moves.
BS3 (the pair): station against shadow is the reflection s ↦ −s: boardSum t (−s) = e^(s·t) · boardSum t s.
BS4 (zeros): for t ≠ 0 the sum is zero exactly when e^(−s) = −1, and then the real part of s is 0:
     every zero is on the one line.
-/

/-! In the standard dress (`Traditional/`), outside the core; statements print `Classical.choice`. -/

@[expose] public section

namespace InformationTheory
namespace Traditional
namespace BoardSum

open Finset

/-- the population's sum of e^(−s·K), per record -/
noncomputable def boardSum (t : ℕ) (s : ℂ) : ℂ :=
  (∑ k ∈ range (t + 1), (t.choose k : ℂ) * Complex.exp (-s * k)) / 2 ^ t

theorem exp_count (s : ℂ) (k : ℕ) : Complex.exp (-s * k) = Complex.exp (-s) ^ k := by
  rw [← Complex.exp_natCast_mul]
  congr 1
  ring

/-- BS1. The closed form -/
theorem boardSum_closed (t : ℕ) (s : ℂ) : boardSum t s = ((1 + Complex.exp (-s)) / 2) ^ t := by
  unfold boardSum
  have h := add_pow (Complex.exp (-s)) 1 t
  rw [div_pow, show (1 : ℂ) + Complex.exp (-s) = Complex.exp (-s) + 1 from add_comm _ _, h]
  congr 1
  apply Finset.sum_congr rfl
  intro k _
  rw [exp_count]
  ring

/-- BS2. A shift of the reading multiplies the sum by a factor that is never zero -/
theorem boardSum_shift (t : ℕ) (s j : ℂ) :
    (∑ k ∈ range (t + 1), (t.choose k : ℂ) * Complex.exp (-s * (k + j))) / 2 ^ t
      = Complex.exp (-s * j) * boardSum t s := by
  unfold boardSum
  rw [← mul_div_assoc, Finset.mul_sum]
  congr 1
  apply Finset.sum_congr rfl
  intro k _
  rw [mul_add, Complex.exp_add]
  ring

/-- BS3. The pair: reading the shadow in place of the station is the reflection of s -/
theorem boardSum_pair (t : ℕ) (s : ℂ) :
    boardSum t (-s) = Complex.exp (s * t) * boardSum t s := by
  rw [boardSum_closed, boardSum_closed, neg_neg]
  have e : Complex.exp (s * t) = Complex.exp s ^ t := by
    rw [← Complex.exp_natCast_mul]
    congr 1
    ring
  rw [e, ← mul_pow]
  congr 1
  have h : Complex.exp s * Complex.exp (-s) = 1 := by
    rw [← Complex.exp_add]
    simp
  linear_combination (-(1 : ℂ) / 2) * h

/-- BS4a. Where the sum is zero -/
theorem boardSum_zero_iff (t : ℕ) (ht : t ≠ 0) (s : ℂ) :
    boardSum t s = 0 ↔ Complex.exp (-s) = -1 := by
  rw [boardSum_closed, pow_eq_zero_iff ht, div_eq_zero_iff]
  constructor
  · rintro (h | h)
    · linear_combination h
    · norm_num at h
  · intro h
    left
    rw [h]
    ring

/-- BS4b. Every zero of the board's sum is on the one line -/
theorem boardSum_zero_on_line (t : ℕ) (ht : t ≠ 0) (s : ℂ) (h : boardSum t s = 0) : s.re = 0 := by
  have h1 := (boardSum_zero_iff t ht s).mp h
  have h2 : ‖Complex.exp (-s)‖ = 1 := by
    rw [h1]
    simp
  rw [Complex.norm_exp] at h2
  have h3 := (Real.exp_eq_one_iff _).mp h2
  simpa using h3

/-- BS5. UNARY IS BINARY, as sums: the counts 0 … 2^t − 1 of one mode, each at the weight x^k, are the
board's t coins, the coin of level j at the scale 2^j -/
theorem unary_is_binary (x : ℂ) (t : ℕ) :
    ∑ k ∈ range (2 ^ t), x ^ k = ∏ j ∈ range t, (1 + x ^ (2 ^ j)) := by
  induction t with
  | zero => simp
  | succ t ih =>
    rw [Finset.prod_range_succ, ← ih, pow_succ, mul_two, Finset.sum_range_add]
    simp only [pow_add]
    rw [← Finset.mul_sum]
    ring

/-- BS6. A MODE IS THE BOARD UNDER SCALE GATES: a mode of energy c, its quanta 0 … 2^t − 1 at the
weight e^(−s·c·k) (Planck's sum of that mode), is the product of t one-level boards, the level j read
at the scale c·2^j -/
theorem mode_is_board (s c : ℂ) (t : ℕ) :
    ∑ k ∈ range (2 ^ t), Complex.exp (-(s * c) * k)
      = ∏ j ∈ range t, (2 * boardSum 1 (s * c * 2 ^ j)) := by
  have h : ∀ k : ℕ, Complex.exp (-(s * c) * k) = Complex.exp (-(s * c)) ^ k := fun k =>
    exp_count (s * c) k
  rw [Finset.sum_congr rfl (fun k _ => h k), unary_is_binary]
  apply Finset.prod_congr rfl
  intro j _
  rw [boardSum_closed, pow_one]
  have e : Complex.exp (-(s * c * 2 ^ j)) = Complex.exp (-(s * c)) ^ (2 ^ j) := by
    rw [← Complex.exp_natCast_mul]
    congr 1
    push_cast
    ring
  rw [e]
  ring

end BoardSum
end Traditional
end InformationTheory
