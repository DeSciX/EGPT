-- EGPT — Electronic Graph Paper Theory
-- Copyright (C) 2026 Essam Abadir
-- Licensed under the DeSciX Community Source Code License (DCSL) v1.0.
-- See LICENSE and DeSciX_Community_License_v1.pdf in the repository root.
-- Provided WITHOUT ANY WARRANTY. See the DCSL for details.

module

public import InformationTheory.Traditional.RiemannZeta.Waypoint
public import Mathlib.Analysis.SpecialFunctions.Complex.Log

/-!
# Traditional: EqualParts: the budget's two parts add up, and by conservation they are equal

On the board: the quanta's information Q and the modes' information M of a unit add up to the budget's
t·ln 2 (W1). So the two spread equally, exactly, at every budget.
EP1: the variance of M is the variance of Q, exactly.
EP2: the parts add up to nothing left over: var Q + var M + 2·cov = 0.
EP3: the quanta's share of the spread is exactly 1/2, at every budget.
On the weight: the station's weight e^(s·u) and the shadow's e^((1−s)·u).
EP4: station times shadow is the whole, e^u.
EP5: the two parts are equal in size exactly when the real part of s is 1/2.
-/

/-! In the standard dress (`Traditional/`), outside the core; statements print `Classical.choice`. -/

@[expose] public section

namespace InformationTheory
namespace Traditional
namespace EqualParts

open Finset Waypoint

/-- the variance of the modes' information over the 2^t units -/
noncomputable def varM (t : ℕ) : ℝ :=
  (∑ k ∈ range (t + 1), (t.choose k : ℝ) * (modesInfo t k - meanM t) ^ 2) / 2 ^ t

/-- EP1. By conservation the two spread equally, exactly -/
theorem varM_eq_varQ (t : ℕ) : varM t = varQ t := by
  unfold varM varQ
  congr 1
  apply Finset.sum_congr rfl
  intro k hk
  rw [modes_eq t k (Nat.lt_succ_iff.mp (Finset.mem_range.mp hk)), meanM_eq]
  ring

/-- EP2. The parts add up with nothing left over -/
theorem parts_add_up (t : ℕ) : varQ t + varM t + 2 * cov t = 0 := by
  rw [varM_eq_varQ, cov_eq_neg_var]
  ring

/-- EP3. The quanta's share of the spread is exactly 1/2, at every budget -/
theorem share_half (t : ℕ) (h : varQ t ≠ 0) : varQ t / (varQ t + varM t) = 1 / 2 := by
  rw [varM_eq_varQ, ← two_mul, div_eq_iff (mul_ne_zero two_ne_zero h)]
  ring

/-- EP4. Station's weight times shadow's weight is the whole -/
theorem weights_add_up (s : ℂ) (u : ℝ) :
    Complex.exp (s * u) * Complex.exp ((1 - s) * u) = Complex.exp u := by
  rw [← Complex.exp_add]
  congr 1
  ring

/-- EP5. The two parts are equal in size exactly on the line -/
theorem equal_parts_iff (s : ℂ) {u : ℝ} (hu : u ≠ 0) :
    ‖Complex.exp (s * u)‖ = ‖Complex.exp ((1 - s) * u)‖ ↔ s.re = 1 / 2 := by
  have e1 : (s * u).re = s.re * u := by simp
  have e2 : ((1 - s) * u).re = (1 - s.re) * u := by simp
  rw [Complex.norm_exp, Complex.norm_exp, Real.exp_eq_exp, e1, e2]
  constructor
  · intro h
    have h0 : (2 * s.re - 1) * u = 0 := by linarith
    rcases mul_eq_zero.mp h0 with h' | h'
    · linarith
    · exact absurd h' hu
  · intro h
    rw [h]
    ring

end EqualParts
end Traditional
end InformationTheory
