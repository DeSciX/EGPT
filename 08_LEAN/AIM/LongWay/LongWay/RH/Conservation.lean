-- EGPT — Electronic Graph Paper Theory
-- Copyright (C) 2026 Essam Abadir
-- Licensed under the DeSciX Community Source Code License (DCSL) v1.0.
-- See LICENSE and DeSciX_Community_License_v1.pdf in the repository root.
-- Provided WITHOUT ANY WARRANTY. See the DCSL for details.

module

public import Mathlib.Algebra.Ring.Defs
public import Mathlib.Algebra.Group.Basic

/-!
# Conservation and covariance on a board, for any cost

A board is a list of boxes; a box is (weight, quantum's information). The cost (entropy
function) takes values in any commutative ring. The mode's information of a box is what is
left of the budget's: `B - q`. Everything is cleared of denominators: `N² × covariance` and
`N² × variance`. No statement here uses `Classical.choice`. The proofs use the ring axioms only
(no `ring` tactic), so the abstract source (`IIDParticleSource.covariance`) can carry them without
widening what its importers see.

## Main statements
* `Conservation.conservation` — quanta's information + modes' information = the budget's.
* `Conservation.covariance_is_minus_variance` — `N² × covariance(quanta, modes)
  = − N² × variance(quanta)`, exactly, on every board and for every cost.
* `Conservation.equal_spreads` — the modes' spread equals the quanta's spread.
-/

@[expose] public section

namespace InformationTheory
namespace Conservation

variable {R : Type} [CommRing R]

/-- total weight (the number of information units) -/
def units : List (R × R) → R
  | [] => 0
  | (w, _) :: L => w + units L
/-- the quanta's information, added over the units -/
def quanta : List (R × R) → R
  | [] => 0
  | (w, q) :: L => w * q + quanta L
/-- the quanta's information squared, added over the units -/
def quantaSq : List (R × R) → R
  | [] => 0
  | (w, q) :: L => w * q * q + quantaSq L
/-- the modes' information, added over the units: what is left of the budget's `B` -/
def modes (B : R) : List (R × R) → R
  | [] => 0
  | (w, q) :: L => w * (B - q) + modes B L
/-- quantum's information times mode's information, added over the units -/
def quantaModes (B : R) : List (R × R) → R
  | [] => 0
  | (w, q) :: L => w * q * (B - q) + quantaModes B L

/-- the modes' information squared, added over the units -/
def modesSq (B : R) : List (R × R) → R
  | [] => 0
  | (w, q) :: L => w * (B - q) * (B - q) + modesSq B L

/-- the modes' information is what the budget leaves: `M = B·N − Q` -/
theorem modes_eq (B : R) : ∀ L : List (R × R), modes B L = B * units L - quanta L
  | [] => by simp [modes, units, quanta]
  | (w, q) :: L => by
      simp only [modes, units, quanta, modes_eq B L, mul_sub, mul_add, mul_comm B w]
      exact sub_add_sub_comm _ _ _ _

/-- Conservation in toto: quanta's information + modes' information = the budget's, unit by unit. -/
theorem conservation (B : R) (L : List (R × R)) : quanta L + modes B L = B * units L := by
  rw [modes_eq]; exact add_sub_cancel _ _

theorem quantaModes_eq (B : R) : ∀ L : List (R × R), quantaModes B L = B * quanta L - quantaSq L
  | [] => by simp [quantaModes, quanta, quantaSq]
  | (w, q) :: L => by
      simp only [quantaModes, quanta, quantaSq, quantaModes_eq B L, mul_sub, mul_add,
        mul_comm B (w * q)]
      exact sub_add_sub_comm _ _ _ _

/-- `N² × covariance(quanta, modes) = − N² × variance(quanta)`, exactly, on every board and for every cost. -/
theorem covariance_is_minus_variance (B : R) (L : List (R × R)) :
    units L * quantaModes B L - quanta L * modes B L
      = -(units L * quantaSq L - quanta L * quanta L) := by
  rw [quantaModes_eq, modes_eq, mul_sub, mul_sub, neg_sub,
    show units L * (B * quanta L) = quanta L * (B * units L) by
      rw [mul_left_comm, mul_comm (units L) (quanta L), mul_left_comm]]
  exact sub_sub_sub_cancel_left _ _ _

/-- the modes' spread split by the budget: `Σ w(B−q)² = B·Σ w(B−q) − Σ wq(B−q)` -/
theorem modesSq_split (B : R) : ∀ L : List (R × R), modesSq B L = B * modes B L - quantaModes B L
  | [] => by simp [modesSq, modes, quantaModes]
  | (w, q) :: L => by
      simp only [modesSq, modes, quantaModes, modesSq_split B L, mul_add]
      rw [show w * (B - q) * (B - q) = B * (w * (B - q)) - w * q * (B - q) by
        rw [mul_sub (w * (B - q)), mul_comm (w * (B - q)) B, mul_assoc w q, mul_comm q (B - q),
          ← mul_assoc w (B - q) q]]
      exact sub_add_sub_comm _ _ _ _

theorem modesSq_eq (B : R) (L : List (R × R)) :
    modesSq B L = B * B * units L - 2 * B * quanta L + quantaSq L := by
  rw [modesSq_split, modes_eq, quantaModes_eq, mul_sub, ← mul_assoc B B, two_mul, add_mul, sub_sub,
    sub_add, add_sub_assoc]

/-- The modes' spread equals the quanta's spread: each holds exactly half of the two. -/
theorem equal_spreads (B : R) (L : List (R × R)) :
    units L * modesSq B L - modes B L * modes B L
      = units L * quantaSq L - quanta L * quanta L := by
  have hQ : B * units L - modes B L = quanta L :=
    sub_eq_of_eq_add (conservation B L).symm
  have hN : units L * (B * modes B L) = modes B L * (B * units L) := by
    rw [mul_left_comm, mul_comm (units L) (modes B L), mul_left_comm]
  rw [modesSq_split, mul_sub, sub_right_comm, hN, ← mul_sub, hQ, mul_comm (modes B L) (quanta L),
    ← neg_sub, covariance_is_minus_variance, neg_neg]
end Conservation
end InformationTheory
