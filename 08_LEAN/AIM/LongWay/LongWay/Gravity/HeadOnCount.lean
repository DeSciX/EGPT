-- EGPT — Electronic Graph Paper Theory
-- Copyright (C) 2026 Essam Abadir
-- Licensed under the DeSciX Community Source Code License (DCSL) v1.0.
-- See LICENSE and DeSciX_Community_License_v1.pdf in the repository root.
-- Provided WITHOUT ANY WARRANTY. See the DCSL for details.

module

public import LongWay.Gravity.InverseSquare

/-!
# The head-on pairs, counted over the whole state space

On one axis the state of a tick is two records over the `A` cells: `fw` (a unit hopping
forward at this cell, or not) and `bk` (a unit hopping back). Their totals are
`N₊ = numOnes fw` and `N₋ = numOnes bk`. A HEAD-ON PAIR is a cell where both are true: the
head-on pairs of the axis are `InverseSquare.coin fw bk`: a coincidence of two flips, counted the
way `InverseSquare` counts coincidences, over the whole population of arrangements, with nothing
followed event by event.

* (H1) `head_on_pairs`: `A × (head-on pairs) = N₊ × N₋ + cov`, on one arrangement.
* (H2) `flux_total`, `drift_sq_total`, `flux_is_drift_sq_and_pairs`: summed over the cells, the
  flux `fw + bk` is `N₊ + N₋`, the squared drift `(fw − bk)²` is `N₊ + N₋ − 2 × (head-on pairs)`;
  so the flux is the squared drift plus twice the head-on pairs.
* (H3) `head_on_total`: over all arrangements, `A × (total head-on pairs) = N₊ × N₋ × W₊ × W₋`.
* (H4) `tick_one`, `tick_total`: a tick moves `fw` one cell forward and `bk` one cell back on a
  ring; on one arrangement the head-on pairs become the coincidences of `fw` with `bk` shifted by
  two cells, and their total over the population is unchanged.

No statement here uses `Classical.choice`.
-/

@[expose] public section

namespace InformationTheory
namespace Physics
namespace HeadOnCount

open Records ThermalTick TwoReadings InverseSquare

/-! ## (H1) The state as records -/

/-- (H1) THE HEAD-ON PAIRS ON ONE ARRANGEMENT. With `fw`, `bk` the forward and back hop records
of one axis over `A` cells: `A × (head-on pairs) = N₊ × N₋ + cov`, the covariance of the two hop
readings over the cells. It is `InverseSquare.one_arrangement` with the two swarms read as the
two hop classes. -/
theorem head_on_pairs (fw bk : List Bool) (h : fw.length = bk.length) :
    (fw.length : ℤ) * coin fw bk
      = (numOnes fw : ℤ) * numOnes bk
        + cov (fun x : Bool × Bool => bit x.1) (fun x => bit x.2) (List.zip fw bk) :=
  one_arrangement fw bk h

/-! ## (H2) The flux is the drift squared plus twice the head-on pairs -/

/-- the flux at a cell on the axis: the forward hop plus the back hop -/
def cellFlux (x : Bool × Bool) : ℤ := bit x.1 + bit x.2

/-- the drift at a cell on the axis: the forward hop minus the back hop -/
def cellDrift (x : Bool × Bool) : ℤ := bit x.1 - bit x.2

/-- one flip squared is itself: the drift squared at a cell is the flux less twice the head-on
pair there -/
theorem drift_sq_cell (x : Bool × Bool) :
    cellDrift x * cellDrift x = bit x.1 + bit x.2 - 2 * (bit x.1 * bit x.2) := by
  rcases x with ⟨a, b⟩
  cases a <;> cases b <;> rfl

/-- (H2) the flux summed over the cells is `N₊ + N₋` -/
theorem flux_total (fw bk : List Bool) (h : fw.length = bk.length) :
    sum cellFlux (List.zip fw bk) = (numOnes fw : ℤ) + numOnes bk := by
  show sum (fun x : Bool × Bool => bit x.1 + bit x.2) (List.zip fw bk) = _
  rw [sum_add, sum_fst_zip fw bk h, sum_snd_zip fw bk h]

/-- (H2) the squared drift summed over the cells is `N₊ + N₋ − 2 × (head-on pairs)` -/
theorem drift_sq_total (fw bk : List Bool) (h : fw.length = bk.length) :
    sum (fun x => cellDrift x * cellDrift x) (List.zip fw bk)
      = (numOnes fw : ℤ) + numOnes bk - 2 * coin fw bk := by
  have e : (fun x => cellDrift x * cellDrift x)
      = (fun x : Bool × Bool => (bit x.1 + bit x.2) - 2 * (bit x.1 * bit x.2)) :=
    funext drift_sq_cell
  rw [e, sum_sub, sum_add, sum_mul_left, sum_fst_zip fw bk h, sum_snd_zip fw bk h, sum_prod_zip]

/-- (H2) THE FLUX IS THE DRIFT SQUARED PLUS TWICE THE HEAD-ON PAIRS, summed over the cells: the pair
part of the flux, in total, is exactly the coincidence count. -/
theorem flux_is_drift_sq_and_pairs (fw bk : List Bool) (h : fw.length = bk.length) :
    sum cellFlux (List.zip fw bk)
      = sum (fun x => cellDrift x * cellDrift x) (List.zip fw bk) + 2 * coin fw bk := by
  rw [flux_total fw bk h, drift_sq_total fw bk h]; ring

/-! ## (H3) Over all arrangements -/

/-- (H3) THE HEAD-ON PAIRS OVER ALL ARRANGEMENTS. Over every pair of arrangements of `N₊`
forward hops and `N₋` back hops on `A` cells: `A × (total head-on pairs) = N₊ × N₋ × W₊ × W₋`,
`W = C(A, N)`. The same law as `InverseSquare.law`, the swarms read as the two hop classes. -/
theorem head_on_total (A Np Nm : ℕ) :
    (A : ℤ) * total A Np Nm = (Np : ℤ) * Nm * (A.choose Np : ℤ) * (A.choose Nm : ℤ) :=
  law A Np Nm

/-! ## (H4) A tick on the ring -/

theorem coin_snoc : ∀ (p q : List Bool) (a b : Bool), p.length = q.length →
    coin (p ++ [a]) (q ++ [b]) = coin p q + cond (a && b) 1 0
  | [], [], a, b, _ => by
      show cond (a && b) 1 0 + 0 = 0 + cond (a && b) 1 0
      rw [Nat.add_comm]
  | [], _ :: _, _, _, h => absurd h (Nat.succ_ne_zero _).symm
  | _ :: _, [], _, _, h => absurd h (Nat.succ_ne_zero _)
  | a' :: p, b' :: q, a, b, h => by
      show cond (a' && b') 1 0 + coin (p ++ [a]) (q ++ [b]) = cond (a' && b') 1 0 + coin p q + cond (a && b) 1 0
      rw [coin_snoc p q a b (Nat.succ.inj h), Nat.add_assoc]

/-- one step of the ring applied to both records keeps their coincidences -/
theorem coin_shift : ∀ p q : List Bool, p.length = q.length → coin (shift p) (shift q) = coin p q
  | [], [], _ => rfl
  | [], _ :: _, h => absurd h (Nat.succ_ne_zero _).symm
  | _ :: _, [], h => absurd h (Nat.succ_ne_zero _)
  | a :: p, b :: q, h => by
      show coin (p ++ [a]) (q ++ [b]) = cond (a && b) 1 0 + coin p q
      rw [coin_snoc p q a b (Nat.succ.inj h), Nat.add_comm]

/-- (H4) A TICK ON ONE ARRANGEMENT. The forward hops move one cell forward (`unshift`), the back
hops one cell back (`shift`). The head-on pairs after the tick are the coincidences of `fw` with
`bk` shifted by two cells. -/
theorem tick_one (fw bk : List Bool) (h : fw.length = bk.length) :
    coin (unshift fw) (shift bk) = coin fw (shiftN 2 bk) := by
  rw [← coin_shift (unshift fw) (shift bk) (by rw [length_unshift, length_shift, h]), shift_unshift]
  rfl

/-- (H4) THE TICK OVER THE POPULATION. The head-on pairs after the tick, added over every pair of
arrangements of `N₊` forward and `N₋` back hops, are the total before the tick. -/
theorem tick_total (A Np Nm : ℕ) :
    sum (fun fw => sum (fun bk => (coin (unshift fw) (shift bk) : ℤ)) (swarm A Nm)) (swarm A Np)
      = total A Np Nm := by
  rw [← shifted_total A Np Nm 0 2]
  unfold totalBy
  apply sum_congr_mem
  intro fw hfw
  apply sum_congr_mem
  intro bk hbk
  show ((coin (unshift fw) (shift bk) : ℕ) : ℤ) = ((coin fw (shiftN 2 bk) : ℕ) : ℤ)
  rw [tick_one fw bk (by rw [len_swarm hfw, len_swarm hbk])]

end HeadOnCount
end Physics
end InformationTheory
