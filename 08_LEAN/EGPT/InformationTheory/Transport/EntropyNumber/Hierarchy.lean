-- EGPT — Electronic Graph Paper Theory
-- Copyright (C) 2026 Essam Abadir
-- Licensed under the DeSciX Community Source Code License (DCSL) v1.0.
-- See LICENSE and DeSciX_Community_License_v1.pdf in the repository root.
-- Provided WITHOUT ANY WARRANTY. See the DCSL for details.

module

public import InformationTheory.EntropyNumber.Hierarchy
public import InformationTheory.Transport.EntropyNumber.Real

/-!
# Transport of `InformationTheory.EntropyNumber.Hierarchy`

This file holds the readings of `InformationTheory.EntropyNumber.Hierarchy` in Mathlib's cardinals: the declarations of that
file that depend on `Classical.choice`, moved here unchanged. The core file is free of choice.

## Declarations

* `cardinal_of_level` — cardinalities follow the Beth sequence.
* `cardinal_L0_operator` — the L0-to-L0 operator space has
  cardinality `ℶ₂`.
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

-- === The Generalized Cardinality Proof ===

/-- **Theorem (The Hierarchy Cardinality):** For any level `n : ℕ`,
the cardinalities of the number analogues follow the Beth sequence:
- `Nat_L n` has cardinality ℶₙ.
- `Rat_L n` has cardinality ℶₙ.
- `Real_L n` has cardinality ℶₙ₊₁. -/
theorem cardinal_of_level (n : ℕ) :
    Cardinal.mk (Nat_L n) = beth n ∧
    Cardinal.mk (Rat_L n) = beth n ∧
    Cardinal.mk (Real_L n) = beth (n + 1) := by
  -- We prove this by induction on the level `n`.
  induction n with
  | zero =>
    -- Base Case: n = 0
    have h_nat_L0_card : Cardinal.mk (Nat_L 0) = beth 0 := by
      simp [Nat_L, beth_zero, cardinal_entropyNat]
    constructor
    · -- Part 1: Prove Cardinal.mk (Nat_L 0) = beth 0
      exact h_nat_L0_card
    · constructor
      · -- Part 2: Prove Cardinal.mk (Rat_L 0) = beth 0
        simp [Rat_L, Cardinal.mk_prod, h_nat_L0_card,
          beth_zero]
      · -- Part 3:  `Real_L 0 = Nat_L 1 = EntropyNat → Bool`,
          -- whose cardinality we already computed.
        simpa [Real_L, Nat_L] using cardinal_entropyReal
  | succ k ih =>
    -- Inductive Step: Assume the theorem holds for `k`.
    -- Prove it for `k+1`.
    -- The induction hypothesis gives us the cardinalities for
    -- level `k`.
    have h_nat_k_card := ih.1
    -- Establish the cardinality of Nat_L (k+1).
    have h_nat_Lk1_card :
        Cardinal.mk (Nat_L (k + 1)) = beth (k + 1) := by
      simp [Nat_L, h_nat_k_card]
    constructor
    · -- Part 1: Prove Cardinal.mk (Nat_L (k+1)) = beth (k+1)
      exact h_nat_Lk1_card
    · constructor
      · -- Part 2: Prove Cardinal.mk (Rat_L (k+1)) = beth (k+1)
        -- The product of two infinite cardinals of size
        -- `beth (k+1)` is itself.
        have : Cardinal.mk (Rat_L (k + 1)) = beth (k + 1) := by
          calc
            Cardinal.mk (Rat_L (k + 1))
                = Cardinal.mk (Nat_L (k + 1))
                  * Cardinal.mk (Nat_L (k + 1)) := by
                  simp [Rat_L, Cardinal.mk_prod]
            _   = (beth (k + 1)) * (beth (k + 1)) := by
                  simp [h_nat_Lk1_card]
            _   = beth (k + 1) := by
                  exact Cardinal.mul_eq_self
                    (Cardinal.aleph0_le_beth (k + 1 : Ordinal))
        simpa using this
      · -- Part 3: Prove Cardinal.mk (Real_L (k+1)) = beth (k+2)
        -- 2^(beth (k+1)) = beth (k+2) by `beth_succ`.
        simp [Real_L, Nat_L]
        aesop

/-- **Corollary:** The cardinality of a "System of Systems" operator
that maps the L0 Real space to itself is `beth 2`. -/
theorem cardinal_L0_operator :
    Cardinal.mk (InterLevelOperator 0 0) = beth 2 := by
  -- `Real_L 0` has cardinality beth 1
  have h_real_L0_card := (cardinal_of_level 0).right.right
  -- `beth 1` is infinite
  have h_beth1_inf : aleph0 ≤ beth 1 := Cardinal.aleph0_le_beth 1
  -- κ^κ = 2^κ for infinite κ
  have h_power : (beth 1) ^ (beth 1) = 2 ^ (beth 1) :=
    Cardinal.power_self_eq h_beth1_inf
  -- 2 ^ beth 1 = beth 2
  have h_beth2 : 2 ^ (beth 1) = beth 2 := by
    have h := (Cardinal.beth_succ 1).symm
    have : Order.succ (1 : Ordinal) = 2 := by norm_num
    rwa [this] at h
  -- Prepare the final chain of equalities
  have h_prod : (beth 1) ^ (beth 1) = beth 2 := by
    calc (beth 1) ^ (beth 1)
      _ = 2 ^ (beth 1) := h_power
      _ = beth 2       := h_beth2
  -- Cardinality of the operator space is (#Real_L 0)^(#Real_L 0)
  have : Cardinal.mk (InterLevelOperator 0 0) =
      (beth 1) ^ (beth 1) := by
    simp [InterLevelOperator, h_real_L0_card]
  -- Conclude with transitivity
  rw [this, h_prod]

end InformationTheory
