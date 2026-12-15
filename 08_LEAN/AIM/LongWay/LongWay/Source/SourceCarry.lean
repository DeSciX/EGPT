-- EGPT — Electronic Graph Paper Theory
-- Copyright (C) 2026 Essam Abadir
-- Licensed under the DeSciX Community Source Code License (DCSL) v1.0.
-- See LICENSE and DeSciX_Community_License_v1.pdf in the repository root.
-- Provided WITHOUT ANY WARRANTY. See the DCSL for details.

module

public import LongWay.Source.Source

/-!
# The budget's half with its carry, on every instance of the abstract source

A budget of `2^t` flips partitions in two, recursively. Its information is `t` times one flip's
(the first half of the source's covariance member). Halving the levels leaves a carry: `t` is
twice `t / 2` plus `t % 2`, quotient and residue, so the budget's information is twice the
information of half its levels plus the carry, and the carry is the price of one flip times the
odd level: one whole flip or none. Nothing is divided and nothing is estimated: the carry is an
exact object.

## Main statements
* `IIDParticleSource.half_with_carry`: the budget's information is twice half its levels' plus
  the carry.
* `IIDParticleSource.two_halves_and_carry`: a budget of `2^t` is two budgets of `2^(t/2)` and the
  carry, in information: the recursion, level by halving.
* `IIDParticleSource.two_halves_of_even`: with no odd level the two halves hold the whole budget.

Every statement is for every instance of the source and every cost that adds on products. No
statement here uses `Classical.choice`.
-/

@[expose] public section

namespace InformationTheory
namespace IIDParticleSource

open LogRatio

variable {R : Type} [CommRing R]

/-- THE BUDGET'S HALF WITH ITS CARRY: the budget's information is twice the information of half
its levels plus the carry, one flip's price times the odd level -/
theorem half_with_carry (α : Type) (t : ℕ) [S : IIDParticleSource α t] (c : PNat → R)
    (hc : ∀ a b, c (a * b) = c a + c b) :
    read c (budget (boardUnits t))
      = 2 * (((t / 2 : ℕ) : R) * c 2) + ((t % 2 : ℕ) : R) * c 2 := by
  rw [(S.covariance R c hc).1]
  have h : (2 : R) * ((t / 2 : ℕ) : R) + ((t % 2 : ℕ) : R) = (t : R) := by
    have h' := congrArg (Nat.cast (R := R)) (Nat.div_add_mod t 2)
    rwa [Nat.cast_add, Nat.cast_mul, Nat.cast_ofNat] at h'
  rw [← h, add_mul, mul_assoc]

/-- THE RECURSION: a budget of `2^t` is two budgets of `2^(t/2)` and the carry, in information -/
theorem two_halves_and_carry (α : Type) (t : ℕ) [S : IIDParticleSource α t]
    [S' : IIDParticleSource α (t / 2)] (c : PNat → R) (hc : ∀ a b, c (a * b) = c a + c b) :
    read c (budget (boardUnits t))
      = 2 * read c (budget (boardUnits (t / 2))) + ((t % 2 : ℕ) : R) * c 2 := by
  rw [(S'.covariance R c hc).1]
  exact half_with_carry α t c hc

/-- WITH NO ODD LEVEL THE TWO HALVES HOLD THE WHOLE BUDGET -/
theorem two_halves_of_even (α : Type) (t : ℕ) [S : IIDParticleSource α t]
    [S' : IIDParticleSource α (t / 2)] (c : PNat → R) (hc : ∀ a b, c (a * b) = c a + c b)
    (h : t % 2 = 0) :
    read c (budget (boardUnits t)) = 2 * read c (budget (boardUnits (t / 2))) := by
  rw [two_halves_and_carry α t c hc, h, Nat.cast_zero, zero_mul, add_zero]

end IIDParticleSource
end InformationTheory
