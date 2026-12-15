-- EGPT — Electronic Graph Paper Theory
-- Copyright (C) 2026 Essam Abadir
-- Licensed under the DeSciX Community Source Code License (DCSL) v1.0.
-- See LICENSE and DeSciX_Community_License_v1.pdf in the repository root.
-- Provided WITHOUT ANY WARRANTY. See the DCSL for details.

module

public import LongWay.Source.Source
public import LongWay.Traditional.Reflection

/-!
# Traditional: station and shadow are one cost, by the source's uniqueness

At a point `s` of the strip the station prices a count at `re s` times the count's cost and the
shadow at `1 − re s` times it. Both add when counts multiply and neither falls, and together they
are the count's whole cost (`station_shadow_budget`).

This file consumes the abstract source's UNIQUENESS member (`IIDParticleSource.uniqueRate`) on an
instance: station and shadow are one and the same cost up to the exchange rate
(`station_shadow_one_cost`). Their rates are `re s` and `1 − re s` flips, which add to one flip
(`rates_add`). They are the same cost, with the same rate, exactly when the real part is one half
(`same_cost_iff`, `same_rate_iff`).

Nothing here is a statement about the zeros of `riemannZeta`, and nothing here states or proves
`RiemannHypothesis`. Mathlib's real logarithm is used; statements print `Classical.choice`.
-/

@[expose] public section

namespace InformationTheory
namespace IIDParticleSource

open Traditional

/-- the station's price of a count at the point `s`: the real part times the count's cost -/
noncomputable def stationCost (s : ℂ) (n : ℕ+) : ℝ := s.re * Reflection.realCost n

/-- the shadow's price of a count at the point `s`: what the real part leaves, times the count's
cost -/
noncomputable def shadowCost (s : ℂ) (n : ℕ+) : ℝ := (1 - s.re) * Reflection.realCost n

theorem realCost_mono (a b : ℕ+) (h : a ≤ b) : Reflection.realCost a ≤ Reflection.realCost b := by
  unfold Reflection.realCost
  exact Real.log_le_log (by exact_mod_cast a.pos) (by exact_mod_cast h)

theorem realCost_two_pos : 0 < Reflection.realCost 2 := by
  unfold Reflection.realCost
  exact Real.log_pos (by norm_num)

/-- STATION AND SHADOW HOLD THE COUNT'S WHOLE COST -/
theorem station_shadow_budget (s : ℂ) (n : ℕ+) :
    stationCost s n + shadowCost s n = Reflection.realCost n := by
  unfold stationCost shadowCost
  ring

/-- THE RATES ADD TO ONE FLIP -/
theorem rates_add (s : ℂ) : stationCost s 2 + shadowCost s 2 = Reflection.realCost 2 :=
  station_shadow_budget s 2

/-- **THE RATES IN THE UNIT OF ONE FLIP**: with the count's cost measured in flips (the logarithm
base two, the entropy theorem's constant being one), the station's rate is the real part and the
shadow's is what it leaves; together they are exactly one flip -/
theorem rates_in_flips (s : ℂ) :
    stationCost s 2 / Reflection.realCost 2 = s.re ∧
    shadowCost s 2 / Reflection.realCost 2 = 1 - s.re ∧
    stationCost s 2 / Reflection.realCost 2 + shadowCost s 2 / Reflection.realCost 2 = 1 := by
  have hp := realCost_two_pos
  unfold stationCost shadowCost
  refine ⟨?_, ?_, ?_⟩
  · field_simp
  · field_simp
  · field_simp
    ring

/-- **STATION AND SHADOW ARE ONE COST UP TO THE RATE**, by the instance's uniqueness member: in the
strip, the station's price of a count times the shadow's rate is the shadow's price of the count
times the station's rate -/
theorem station_shadow_one_cost (α : Type) (t : ℕ) [inst : IIDParticleSource α t] (s : ℂ)
    (h0 : 0 < s.re) (h1 : s.re < 1) (n : ℕ+) :
    stationCost s n * shadowCost s 2 = shadowCost s n * stationCost s 2 := by
  have h1' : 0 < 1 - s.re := by linarith
  refine inst.uniqueRate ℝ (stationCost s) (shadowCost s) ?_ ?_ ?_ ?_ ?_ ?_ n
  · intro a b; unfold stationCost; rw [Reflection.realCost_adds]; ring
  · intro a b h; unfold stationCost
    exact mul_le_mul_of_nonneg_left (realCost_mono a b h) h0.le
  · intro a b; unfold shadowCost; rw [Reflection.realCost_adds]; ring
  · intro a b h; unfold shadowCost
    exact mul_le_mul_of_nonneg_left (realCost_mono a b h) h1'.le
  · exact mul_pos h0 realCost_two_pos
  · exact mul_pos h1' realCost_two_pos

/-- THE SAME RATE IS ONE HALF: station and shadow have the same rate exactly when the real part is
one half -/
theorem same_rate_iff (s : ℂ) : stationCost s 2 = shadowCost s 2 ↔ s.re = 1 / 2 := by
  unfold stationCost shadowCost
  have hp := realCost_two_pos
  constructor
  · intro h
    have := mul_right_cancel₀ hp.ne' h
    linarith
  · intro h
    rw [h]; norm_num

/-- **STATION AND SHADOW ARE THE SAME COST EXACTLY AT ONE HALF**: on an instance, in the strip, the
two price every count alike exactly when the real part is one half. The step from the same rate to
the same price of every count is the instance's uniqueness member -/
theorem same_cost_iff (α : Type) (t : ℕ) [IIDParticleSource α t] (s : ℂ)
    (h0 : 0 < s.re) (h1 : s.re < 1) :
    (∀ n : ℕ+, stationCost s n = shadowCost s n) ↔ s.re = 1 / 2 := by
  constructor
  · intro h
    exact (same_rate_iff s).1 (h 2)
  · intro h n
    have hr := (same_rate_iff s).2 h
    have hu := station_shadow_one_cost α t s h0 h1 n
    rw [← hr] at hu
    exact mul_right_cancel₀ (mul_pos h0 realCost_two_pos).ne' hu

end IIDParticleSource
end InformationTheory
