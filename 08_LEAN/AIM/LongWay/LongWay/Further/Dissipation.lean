-- EGPT — Electronic Graph Paper Theory
-- Copyright (C) 2026 Essam Abadir
-- Licensed under the DeSciX Community Source Code License (DCSL) v1.0.
-- See LICENSE and DeSciX_Community_License_v1.pdf in the repository root.
-- Provided WITHOUT ANY WARRANTY. See the DCSL for details.

module

public import LongWay.Fluid.FluidLaw

/-!
# Where the organized motion goes: two cuts of one population into equal bodies

For a population cut into `r` bodies of equal count, the level law
(`TwoReadings.cov_flatten_equal`) reads the whole's covariance as `r ×` the bodies' covariances
added (the motion within them) plus the covariance of the bodies' totals (the motion between
them). The whole's covariance does not depend on the order of the units
(`TwoReadings.cov_perm`). So for two cuts of the same
population into equal bodies, coarse and fine, the two readings are one number
(`level_two_cuts`): what the motion between bodies loses, the motion within them gains,
exactly (`within_gains_what_between_loses`).

On the hops of a tick the stress is that covariance, and a tick keeps the hops
(`PushResponse.hops_advance`), so the same holds for a cut before the tick and a cut after it
(`stress_two_cuts_tick`, `dissipation_tick`). No limit is taken and nothing is divided.
No statement here uses `Classical.choice`.

## Main statements
* `Dissipation.level_two_cuts`, `within_gains_what_between_loses` — identity D.
* `Dissipation.stress_two_cuts_tick`, `dissipation_tick` — identity D for the stress, across a tick.
-/

@[expose] public section

namespace InformationTheory
namespace Physics
namespace Dissipation

open TwoReadings MassShell Stress

section Order
variable {R : Type} [CommRing R] {α : Type}

/-- IDENTITY D. Two cuts of one population `L` into bodies of equal count (`m₁` and `m₂`):
`r₁ × Σ within₁ + between₁ = r₂ × Σ within₂ + between₂`. -/
theorem level_two_cuts (f g : α → R) (L : List α) (bs₁ bs₂ : List (List α)) (m₁ m₂ : R)
    (cut₁ : bs₁.flatten.Perm L) (cut₂ : bs₂.flatten.Perm L)
    (equal₁ : ∀ b ∈ bs₁, (cnt b : R) = m₁) (equal₂ : ∀ b ∈ bs₂, (cnt b : R) = m₂) :
    cnt bs₁ * TwoReadings.sum (fun b => cov f g b) bs₁ + cov (fun b => TwoReadings.sum f b) (fun b => TwoReadings.sum g b) bs₁
      = cnt bs₂ * TwoReadings.sum (fun b => cov f g b) bs₂
        + cov (fun b => TwoReadings.sum f b) (fun b => TwoReadings.sum g b) bs₂ :=
  (cov_flatten_equal f g m₁ bs₁ equal₁).symm.trans
    ((cov_perm f g cut₁).trans ((cov_perm f g cut₂).symm.trans (cov_flatten_equal f g m₂ bs₂ equal₂)))

/-- What the motion between bodies loses, the motion within them gains, exactly. -/
theorem within_gains_what_between_loses (f g : α → R) (L : List α) (bs₁ bs₂ : List (List α))
    (m₁ m₂ : R) (cut₁ : bs₁.flatten.Perm L) (cut₂ : bs₂.flatten.Perm L)
    (equal₁ : ∀ b ∈ bs₁, (cnt b : R) = m₁) (equal₂ : ∀ b ∈ bs₂, (cnt b : R) = m₂) :
    cnt bs₂ * TwoReadings.sum (fun b => cov f g b) bs₂ - cnt bs₁ * TwoReadings.sum (fun b => cov f g b) bs₁
      = cov (fun b => TwoReadings.sum f b) (fun b => TwoReadings.sum g b) bs₁
        - cov (fun b => TwoReadings.sum f b) (fun b => TwoReadings.sum g b) bs₂ := by
  have h := level_two_cuts f g L bs₁ bs₂ m₁ m₂ cut₁ cut₂ equal₁ equal₂
  rw [sub_eq_sub_iff_add_eq_add]
  exact h.symm.trans (add_comm _ _)

end Order

/-! ## The stress, across a tick -/

/-- The stress does not depend on the order of the hops. -/
theorem stress_perm (a b : Fin 3) {t t' : List Hop} (h : t.Perm t') : stress a b t = stress a b t' :=
  cov_perm _ _ h

/-- IDENTITY D FOR THE STRESS, ACROSS A TICK. Cut the hops of a population into bodies of equal
count before a tick (`bs₁`) and after it (`bs₂`): `r₁ × Σ stress₁ + between₁ = r₂ × Σ stress₂ +
between₂`, the part between being the covariance of the bodies' drifts. -/
theorem stress_two_cuts_tick (a b : Fin 3) (s : List Placed) (bs₁ bs₂ : List (List Hop)) (m₁ m₂ : ℤ)
    (cut₁ : bs₁.flatten.Perm (Stress.hops s)) (cut₂ : bs₂.flatten.Perm (Stress.hops (advance s)))
    (equal₁ : ∀ t ∈ bs₁, (t.length : ℤ) = m₁) (equal₂ : ∀ t ∈ bs₂, (t.length : ℤ) = m₂) :
    cnt bs₁ * TwoReadings.sum (fun t => stress a b t) bs₁ + cov (fun t => drift a t) (fun t => drift b t) bs₁
      = cnt bs₂ * TwoReadings.sum (fun t => stress a b t) bs₂
        + cov (fun t => drift a t) (fun t => drift b t) bs₂ := by
  rw [← stress_flatten_equal a b m₁ bs₁ equal₁, ← stress_flatten_equal a b m₂ bs₂ equal₂,
    stress_perm a b cut₁, stress_perm a b cut₂, PushResponse.hops_advance]

/-- The same, read as the exchange: what the drifts of the bodies lose across the tick and the
re-cut, the stresses within them gain. -/
theorem dissipation_tick (a b : Fin 3) (s : List Placed) (bs₁ bs₂ : List (List Hop)) (m₁ m₂ : ℤ)
    (cut₁ : bs₁.flatten.Perm (Stress.hops s)) (cut₂ : bs₂.flatten.Perm (Stress.hops (advance s)))
    (equal₁ : ∀ t ∈ bs₁, (t.length : ℤ) = m₁) (equal₂ : ∀ t ∈ bs₂, (t.length : ℤ) = m₂) :
    cnt bs₂ * TwoReadings.sum (fun t => stress a b t) bs₂ - cnt bs₁ * TwoReadings.sum (fun t => stress a b t) bs₁
      = cov (fun t => drift a t) (fun t => drift b t) bs₁ - cov (fun t => drift a t) (fun t => drift b t) bs₂ := by
  have h := stress_two_cuts_tick a b s bs₁ bs₂ m₁ m₂ cut₁ cut₂ equal₁ equal₂
  rw [sub_eq_sub_iff_add_eq_add]
  exact h.symm.trans (add_comm _ _)

end Dissipation
end Physics
end InformationTheory
