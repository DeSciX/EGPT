-- EGPT — Electronic Graph Paper Theory
-- Copyright (C) 2026 Essam Abadir
-- Licensed under the DeSciX Community Source Code License (DCSL) v1.0.
-- See LICENSE and DeSciX_Community_License_v1.pdf in the repository root.
-- Provided WITHOUT ANY WARRANTY. See the DCSL for details.

module

public import InformationTheory.Chain.GeneratorIsZeta
public import Mathlib.NumberTheory.LSeries.RiemannZeta

/-!
# Traditional: PlanckZeta: `RiemannHypothesis` read on Planck's law, continued

Planck's law of the primes' modes (one mode per prime at the energy log p), in its log form, is the
archive's `GeneratorIsZeta.generator_is_zeta`: right of 1 it is ζ, and its one continuation to the plane
less 1 is ζ.

PZ1: for ANY continuation g of Planck's law to the plane less 1, Mathlib's `RiemannHypothesis` is the
same statement read on g: every zero of g that is not a trivial one has real part 1/2.
PZ2: such a continuation exists.
-/

/-! In the standard dress (`Traditional/`), outside the core; statements print `Classical.choice`. -/

@[expose] public section

namespace InformationTheory
namespace Traditional
namespace PlanckZeta

/-- Planck's law of the primes' modes, in its log form, right of 1 -/
noncomputable def planck (s : ℂ) : ℂ :=
  Complex.exp (∑' p : Nat.Primes, -Complex.log (1 - (p : ℂ) ^ (-s)))

/-- PZ1. `RiemannHypothesis` is the same statement on any continuation of Planck's law -/
theorem riemannHypothesis_iff_on_planck (g : ℂ → ℂ) (hg : DifferentiableOn ℂ g {1}ᶜ)
    (hgs : ∀ s : ℂ, 1 < s.re → g s = planck s) :
    RiemannHypothesis ↔
      ∀ s : ℂ, g s = 0 → (¬∃ n : ℕ, s = -2 * (n + 1)) → s ≠ 1 → s.re = 1 / 2 := by
  have h := _root_.GeneratorIsZeta.generator_is_zeta.2.2 g hg hgs
  constructor
  · intro hRH s hz ht h1
    exact hRH s (by rw [← h h1]; exact hz) ht h1
  · intro hP s hz ht h1
    exact hP s (by rw [h h1]; exact hz) ht h1

/-- PZ2. A continuation of Planck's law to the plane less 1 exists -/
theorem planck_continues :
    ∃ g : ℂ → ℂ, DifferentiableOn ℂ g {1}ᶜ ∧ ∀ s : ℂ, 1 < s.re → g s = planck s :=
  ⟨riemannZeta, fun s hs => (differentiableAt_riemannZeta hs).differentiableWithinAt,
    fun s hs => (_root_.GeneratorIsZeta.generator_is_zeta.2.1 s hs).symm⟩

end PlanckZeta
end Traditional
end InformationTheory
