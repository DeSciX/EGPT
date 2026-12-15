-- EGPT — Electronic Graph Paper Theory
-- Copyright (C) 2026 Essam Abadir
-- Licensed under the DeSciX Community Source Code License (DCSL) v1.0.
-- See LICENSE and DeSciX_Community_License_v1.pdf in the repository root.
-- Provided WITHOUT ANY WARRANTY. See the DCSL for details.

module

public import LongWay.Further.Dissipation

/-!
# Where the organized motion goes, for bodies of any counts

The flux `Π = Σ f·g` of a population is additive over any cut of it into bodies
(`TwoReadings.sum_flatten`), and it does not depend on the order of the units
(`TwoReadings.sum_perm`) (`flux_cut`). Each body's flux is split by its own count:
`n × Π = F × G + cov` (`flux_body`, the form of `Stress.flux_split`). So for two cuts of one
population into bodies of ANY counts, the bodies' fluxes added are one number, the population's
flux, with each body's flux split by its own count (`flux_two_cuts`). Nothing is divided.

On the hops of a tick the flux on axes `a`, `b` is `Σ hop_a·hop_b`; a tick keeps the hops
(`PushResponse.hops_advance`), so the same holds for a cut before the tick and a cut after it,
each body split by `Stress.flux_split` (`flux_two_cuts_tick`).
No statement here uses `Classical.choice`.

## Main statements
* `FluxCuts.flux_cut` — the flux added over any cut is the population's flux.
* `FluxCuts.flux_body` — each body: `n × Π = F × G + cov`.
* `FluxCuts.flux_two_cuts` — (L7), two cuts into bodies of any counts.
* `FluxCuts.flux_two_cuts_tick` — (L7) for the hops, across a tick.
-/

@[expose] public section

namespace InformationTheory
namespace Physics
namespace FluxCuts

open TwoReadings MassShell Stress Dissipation

section Any
variable {R : Type} [CommRing R] {α : Type}

/-- THE FLUX OVER A CUT. Cut a population into bodies of any counts, in any order: the bodies'
fluxes added are the population's flux. -/
theorem flux_cut (f g : α → R) (L : List α) (bs : List (List α)) (cut : bs.flatten.Perm L) :
    TwoReadings.sum (fun B => TwoReadings.sum (fun a => f a * g a) B) bs
      = TwoReadings.sum (fun a => f a * g a) L := by
  rw [← sum_flatten, sum_perm _ cut]

/-- EACH BODY SPLIT BY ITS OWN COUNT: `n × Π = F × G + cov`. -/
theorem flux_body (f g : α → R) (B : List α) :
    cnt B * TwoReadings.sum (fun a => f a * g a) B
      = TwoReadings.sum f B * TwoReadings.sum g B + cov f g B := by
  simp only [cov]; ring

/-- TWO CUTS INTO BODIES OF ANY COUNTS. The bodies' fluxes added are one number, the
population's, for either cut; each body's flux is split by its own count. -/
theorem flux_two_cuts (f g : α → R) (L : List α) (bs₁ bs₂ : List (List α))
    (cut₁ : bs₁.flatten.Perm L) (cut₂ : bs₂.flatten.Perm L) :
    TwoReadings.sum (fun B => TwoReadings.sum (fun a => f a * g a) B) bs₁
        = TwoReadings.sum (fun B => TwoReadings.sum (fun a => f a * g a) B) bs₂
      ∧ TwoReadings.sum (fun B => TwoReadings.sum (fun a => f a * g a) B) bs₁
        = TwoReadings.sum (fun a => f a * g a) L
      ∧ cnt L * TwoReadings.sum (fun a => f a * g a) L
        = TwoReadings.sum f L * TwoReadings.sum g L + cov f g L
      ∧ (∀ B : List α, cnt B * TwoReadings.sum (fun a => f a * g a) B
        = TwoReadings.sum f B * TwoReadings.sum g B + cov f g B) :=
  ⟨(flux_cut f g L bs₁ cut₁).trans (flux_cut f g L bs₂ cut₂).symm, flux_cut f g L bs₁ cut₁,
    flux_body f g L, flux_body f g⟩

end Any

/-- TWO CUTS OF THE HOPS, BEFORE AND AFTER A TICK, INTO BODIES OF ANY COUNTS. The bodies'
fluxes `Σ hop_a·hop_b` added are one number; each body's flux is split by its own count,
`length × Π = drift_a × drift_b + stress` (`Stress.flux_split`). -/
theorem flux_two_cuts_tick (a b : Fin 3) (s : List Placed) (bs₁ bs₂ : List (List Hop))
    (cut₁ : bs₁.flatten.Perm (Stress.hops s)) (cut₂ : bs₂.flatten.Perm (Stress.hops (advance s))) :
    TwoReadings.sum (fun t => TwoReadings.sum (fun h => comp a h * comp b h) t) bs₁
        = TwoReadings.sum (fun t => TwoReadings.sum (fun h => comp a h * comp b h) t) bs₂
      ∧ ∀ t : List Hop, (t.length : ℤ) * TwoReadings.sum (fun h => comp a h * comp b h) t
        = drift a t * drift b t + stress a b t := by
  rw [PushResponse.hops_advance] at cut₂
  exact ⟨(flux_two_cuts (comp a) (comp b) (Stress.hops s) bs₁ bs₂ cut₁ cut₂).1,
    fun t => flux_split a b t⟩

end FluxCuts
end Physics
end InformationTheory
