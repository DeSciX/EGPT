-- EGPT — Electronic Graph Paper Theory
-- Copyright (C) 2026 Essam Abadir
-- Licensed under the DeSciX Community Source Code License (DCSL) v1.0.
-- See LICENSE and DeSciX_Community_License_v1.pdf in the repository root.
-- Provided WITHOUT ANY WARRANTY. See the DCSL for details.

module

public import InformationTheory.EntropyNumber.LogarithmBijective
public import Mathlib.Data.Nat.Choose.Basic

/-!
# A difference of two constructive logarithms

A `LogRatio` is a pair of `ConstructibleLog`s read as a ratio (`up` over `down`), the way
`EntropyInt` is `EntropyNat × Bool`. Adding is `log_add` on each side, so every statement here
is a statement about whole numbers and is proved without `Classical.choice`.

## Main definitions
* `LogRatio`, `LogRatio.equivPair : LogRatio ≃ PNat × PNat`
* `LogRatio.add`, `LogRatio.neg`, `LogRatio.sub`, `LogRatio.Same` (decidable)
* `LogRatio.quantum`, `LogRatio.mode`, `LogRatio.budget`

## Main statements
* `LogRatio.unit_conservation` — the quantum's information plus the mode's information is the
  budget's.
* `LogRatio.board_unit_conservation` — the same for box `k` of the board of `t` levels, which
  holds `C(t,k)` of the `2^t` units.
-/

@[expose] public section

namespace InformationTheory

/-- the logarithm of a ratio of two positive whole numbers: log up − log down -/
structure LogRatio where
  up : ConstructibleLog
  down : ConstructibleLog

namespace LogRatio

/-- the constructive logarithm of a positive whole number -/
def log (n : PNat) : ConstructibleLog := logEquivPNat.symm n

/-- a ratio is a pair of positive whole numbers, and nothing else -/
def equivPair : LogRatio ≃ PNat × PNat where
  toFun r := (logEquivPNat r.up, logEquivPNat r.down)
  invFun p := ⟨log p.1, log p.2⟩
  left_inv r := by cases r; simp [log]
  right_inv p := by simp [log]

/-- a whole logarithm, as a ratio over 1 -/
def ofLog (a : ConstructibleLog) : LogRatio := ⟨a, log 1⟩
def add (a b : LogRatio) : LogRatio := ⟨log_add a.up b.up, log_add a.down b.down⟩
def neg (a : LogRatio) : LogRatio := ⟨a.down, a.up⟩
def sub (a b : LogRatio) : LogRatio := add a (neg b)

/-- two ratios are the same number: cross-multiplied, in whole numbers -/
def Same (a b : LogRatio) : Prop := a.up.src * b.down.src = b.up.src * a.down.src

instance (a b : LogRatio) : Decidable (Same a b) := by unfold Same; infer_instance

theorem same_refl (a : LogRatio) : Same a a := rfl
theorem same_symm {a b : LogRatio} (h : Same a b) : Same b a := h.symm

/-- adding logarithms is multiplying the numbers, by definition -/
theorem add_up (a b : LogRatio) : (add a b).up.src = a.up.src * b.up.src := rfl
theorem add_down (a b : LogRatio) : (add a b).down.src = a.down.src * b.down.src := rfl

/-- a difference taken and put back is the whole -/
theorem sub_add_cancel (b q : ConstructibleLog) :
    Same (add (ofLog q) (sub (ofLog b) (ofLog q))) (ofLog b) := by
  show (q.src * (b.src * 1)) * 1 = b.src * (1 * (1 * q.src))
  simp [mul_comm]

/-- THE CONSERVATION OF A UNIT: the quantum's information plus the mode's information is the
budget's. `Q` units in the box, `B` in the budget; the mode's information is log B − log Q. -/
def quantum (Q : PNat) : LogRatio := ofLog (log Q)
def mode (B Q : PNat) : LogRatio := sub (ofLog (log B)) (ofLog (log Q))
def budget (B : PNat) : LogRatio := ofLog (log B)

theorem unit_conservation (B Q : PNat) : Same (add (quantum Q) (mode B Q)) (budget B) :=
  sub_add_cancel (log B) (log Q)

/-- on the board of `t` levels: box `k` holds `C(t,k)` of the `2^t` units -/
theorem choose_pos_C : ∀ (t k : ℕ), k ≤ t → 0 < Nat.choose t k
  | _, 0, _ => by rw [Nat.choose_zero_right]; exact Nat.one_pos
  | 0, k + 1, h => absurd h (Nat.not_succ_le_zero k)
  | t + 1, k + 1, h => by
      rw [Nat.choose_succ_succ]
      exact Nat.add_pos_left (choose_pos_C t k (Nat.le_of_succ_le_succ h)) _
def boxUnits (t k : ℕ) (h : k ≤ t) : PNat := ⟨Nat.choose t k, choose_pos_C t k h⟩
def boardUnits (t : ℕ) : PNat := ⟨2 ^ t, Nat.two_pow_pos t⟩

theorem board_unit_conservation (t k : ℕ) (h : k ≤ t) :
    Same (add (quantum (boxUnits t k h)) (mode (boardUnits t) (boxUnits t k h))) (budget (boardUnits t)) :=
  unit_conservation _ _

/-- a closed case, by computation: 3 levels, box 1 -/
example : Same (add (quantum (boxUnits 3 1 (by decide))) (mode (boardUnits 3) (boxUnits 3 1 (by decide))))
    (budget (boardUnits 3)) := by decide

end LogRatio
end InformationTheory
