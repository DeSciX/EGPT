-- EGPT — Electronic Graph Paper Theory
-- Copyright (C) 2026 Essam Abadir
-- Licensed under the DeSciX Community Source Code License (DCSL) v1.0.
-- See LICENSE and DeSciX_Community_License_v1.pdf in the repository root.
-- Provided WITHOUT ANY WARRANTY. See the DCSL for details.

module

public import InformationTheory.Physics.Common
public import InformationTheory.Entropy.Shannon
public import InformationTheory.Entropy.Axioms

/-!
# Transport of `InformationTheory.Physics.Common`

This file holds the readings of `InformationTheory.Physics.Common` in Mathlib's reals and finite types: the declarations of that
file that depend on `Classical.choice`, moved here unchanged. The core file is free of choice.

## Declarations

The macrostates and the `H_physical_system` entropy function, which evaluates to `C * log k` on
uniform distributions.

* `MBMacrostate`, `UDMacrostate` -- occupancy vectors summing to M.
* `C_physical_NNReal` -- the physical constant C (set to 1).
* `H_physical_system_uniform_only_calc` -- entropy for uniform dists.
* `H_physical_system` -- dispatches uniform vs non-uniform.
* `Multiset.count_finset_sum` -- `Multiset.count` distributes over a `Finset` sum of multisets.
* `card_fin_eq_self` -- `Fintype.card (Fin k) = k`.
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

namespace InformationTheory.Physics.Common

open InformationTheory

/-- Maxwell-Boltzmann macrostate: an occupancy vector over `Fin N` summing to `M`. -/
def MBMacrostate (N M : ℕ) := { q : Fin N → ℕ // ∑ i, q i = M }
/-- Uniform-distribution macrostate: an occupancy vector over `Fin N` summing to `M`. -/
def UDMacrostate (N M : ℕ) := { q : Fin N → ℕ // ∑ i, q i = M }

/-- `Multiset.count` distributes over a `Finset` sum of
multisets. -/
@[simp] lemma Multiset.count_finset_sum
    {α β : Type*} [DecidableEq α] [DecidableEq β] {s : Finset β}
    (f : β → Multiset α) (a : α) :
    Multiset.count a (∑ i ∈ s, f i) =
      ∑ i ∈ s, Multiset.count a (f i) := by
  -- We proceed by induction on the structure of `s`.
  refine Finset.induction ?base ?step s
  · -- base case: `s = ∅`
    simp
  · -- inductive step: `s = insert b s'` with `b ∉ s'`
    intro b s' hb_not_mem ih
    simp [Finset.sum_insert (s := s') hb_not_mem,
      Multiset.count_add, ih]

/-- Convert `Real.log k` to `NNReal`, given `k ≥ 1` so the log is non-negative. -/
noncomputable def RealLogNatToNNReal (k : ℕ)
    (hk_ge1 : k ≥ 1) : NNReal :=
  ⟨Real.log (k : ℝ), by
    apply Real.log_nonneg
    rw [Nat.one_le_cast]
    exact hk_ge1
  ⟩

/-- The physical constant `C` as an `NNReal`, set to 1 for simplicity. -/
noncomputable def C_physical_NNReal : NNReal := 1.0

/--
Calculates `C_physical_NNReal * log k` for a uniform distribution
over `k` states.
Requires `k ≥ 1` (as `k=0` has no uniform dist and `log 0` is
undefined). Outputs NNReal.
-/
noncomputable def H_physical_system_uniform_only_calc
    (k : ℕ) (hk_ge1 : k ≥ 1) : NNReal :=
  if _hk_eq_1 : k = 1 then
    0 -- H(uniform_1) = C * log 1 = 0
  else
    C_physical_NNReal * RealLogNatToNNReal k hk_ge1

/--
Phase 1 concrete definition of H_physical_system.
For uniform distributions, it computes C * log k.
For non-uniform distributions, its behavior is currently 0 for
this phase. This is a placeholder until general distributions are
handled in Phase 2.
-/
noncomputable def H_physical_system {α : Type}
    [Fintype α] (p : α → NNReal) : NNReal :=
  let k := Fintype.card α
  if hk_is_0 : k = 0 then
    0 -- No states, entropy is 0
  else
    let k_pos_proof : 0 < k := Nat.pos_of_ne_zero hk_is_0
    if _h_is_uniform : p = uniformDist k_pos_proof then
        H_physical_system_uniform_only_calc k
          (Nat.one_le_of_lt k_pos_proof)
    else
        0 -- Placeholder for non-uniform distributions

/-- Evaluate `H_physical_system` on a `Fin k` distribution and coerce to `ℝ`. -/
noncomputable def eval_H_phys_system_on_fin_dist_to_real
    {k : ℕ} (p_dist : Fin k → NNReal) : ℝ :=
  (InformationTheory.Physics.Common.H_physical_system
    (α := Fin k) p_dist : ℝ)

/-- `Fintype.card (Fin k) = k`. -/
lemma card_fin_eq_self (k : ℕ) :
    Fintype.card (Fin k) = k := by
  simp only [Fintype.card_fin]

end InformationTheory.Physics.Common
