-- EGPT — Electronic Graph Paper Theory
-- Copyright (C) 2026 Essam Abadir
-- Licensed under the DeSciX Community Source Code License (DCSL) v1.0.
-- See LICENSE and DeSciX_Community_License_v1.pdf in the repository root.
-- Provided WITHOUT ANY WARRANTY. See the DCSL for details.

module

public import Mathlib.Analysis.SpecialFunctions.Log.Basic
public import Mathlib.Analysis.SpecialFunctions.Exp

/-!
# Traditional: the quanta's and the modes' information on one budget, in real logarithms

NAMES. An information unit is one whole bit from the source (entropy = information = energy units).
The budget is 2^t units. The board has t levels and t + 1 boxes; box k holds C(t, k) units: the
Quantum of that box, the area of the bell curve over it. The boxes are the modes.
For a unit in box k:
  `quantaInfo t k` = ln C(t, k)            the information in its quantum;
  `modesInfo t k`  = ln (2^t / C(t, k))    the information in its mode (which box).

W1 (conservation):  quantaInfo + modesInfo = t·ln 2, for every unit.
W2 (exact):         the covariance of the two over the budget is minus the variance of the quanta's information.
-/

/-! In the standard dress (`Traditional/`), outside the core; statements print `Classical.choice`. Two named propositions (`def … : Prop`) and the two theorems stated on them are not included: the library takes no new named `Prop` here. -/

@[expose] public section

namespace InformationTheory
namespace Traditional
namespace Waypoint

open Finset

/-- the information in the quantum of box k -/
noncomputable def quantaInfo (t k : ℕ) : ℝ := Real.log (t.choose k)

/-- the information in the mode (which box) of a unit of box k -/
noncomputable def modesInfo (t k : ℕ) : ℝ := Real.log ((2 : ℝ) ^ t / (t.choose k))

/-- the mean of the quanta's information over the 2^t units -/
noncomputable def meanQ (t : ℕ) : ℝ :=
  (∑ k ∈ range (t + 1), (t.choose k : ℝ) * quantaInfo t k) / 2 ^ t

/-- the mean of the modes' information over the 2^t units -/
noncomputable def meanM (t : ℕ) : ℝ :=
  (∑ k ∈ range (t + 1), (t.choose k : ℝ) * modesInfo t k) / 2 ^ t

/-- the variance of the quanta's information over the 2^t units -/
noncomputable def varQ (t : ℕ) : ℝ :=
  (∑ k ∈ range (t + 1), (t.choose k : ℝ) * (quantaInfo t k - meanQ t) ^ 2) / 2 ^ t

/-- the covariance of the quanta's and the modes' information over the 2^t units -/
noncomputable def cov (t : ℕ) : ℝ :=
  (∑ k ∈ range (t + 1),
      (t.choose k : ℝ) * ((quantaInfo t k - meanQ t) * (modesInfo t k - meanM t))) / 2 ^ t

/-- W1. CONSERVATION PER UNIT -/
theorem modes_eq (t k : ℕ) (h : k ≤ t) : modesInfo t k = t * Real.log 2 - quantaInfo t k := by
  have hc : ((t.choose k : ℕ) : ℝ) ≠ 0 := by exact_mod_cast (Nat.choose_pos h).ne'
  unfold modesInfo quantaInfo
  rw [Real.log_div (pow_ne_zero t (by norm_num)) hc, Real.log_pow]

theorem meanM_eq (t : ℕ) : meanM t = t * Real.log 2 - meanQ t := by
  have hsum : ∑ k ∈ range (t + 1), (t.choose k : ℝ) = 2 ^ t := by
    exact_mod_cast Nat.sum_range_choose t
  have h2 : (2 : ℝ) ^ t ≠ 0 := by positivity
  unfold meanM meanQ
  rw [Finset.sum_congr rfl (fun k hk => by
    rw [modes_eq t k (Nat.lt_succ_iff.mp (Finset.mem_range.mp hk))])]
  simp only [mul_sub]
  rw [Finset.sum_sub_distrib, ← Finset.sum_mul, hsum, sub_div, mul_div_cancel_left₀ _ h2]

/-- W2. THE COVARIANCE IS MINUS THE VARIANCE, exactly, at every budget -/
theorem cov_eq_neg_var (t : ℕ) : cov t = -varQ t := by
  unfold cov varQ
  rw [← neg_div, ← Finset.sum_neg_distrib]
  congr 1
  apply Finset.sum_congr rfl
  intro k hk
  rw [modes_eq t k (Nat.lt_succ_iff.mp (Finset.mem_range.mp hk)), meanM_eq]
  ring

end Waypoint
end Traditional
end InformationTheory
