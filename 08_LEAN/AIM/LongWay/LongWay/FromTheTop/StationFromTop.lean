-- EGPT — Electronic Graph Paper Theory
-- Copyright (C) 2026 Essam Abadir
-- Licensed under the DeSciX Community Source Code License (DCSL) v1.0.
-- See LICENSE and DeSciX_Community_License_v1.pdf in the repository root.
-- Provided WITHOUT ANY WARRANTY. See the DCSL for details.

module

public import LongWay.Further.Station
public import InformationTheory.EntropyNumber.Hierarchy
public import LongWay.Further.GridRotation

/-!
# The station read from the top: one budget at level two pins level one and level zero

An object of level two is one flip on every object of level one, and an object of level one is one
flip on every unit of level zero (`Nat_L (n + 2) = (Nat_L n → Bool) → Bool`, by definition). So
ONE budget `Ψ` taken at level two over a station `S` already holds, with nothing constructed:

(P1) LEVEL ONE IS PINNED. On the window `Ψ` is the record `S.lift.restrict Ψ`, a unit of
`S.lift.lift` (`Station.restrict_mem`), and the records it occupies are `S.lift.window.filter Ψ`
(`Station.occ_map`). Nothing new is stated for (P1): the books hold it.

(P2) LEVEL ZERO IS PINNED (`held`): for each position of the base window, the number of occupied
records that hold that position, computed from `Ψ` and the window alone. THE TWO STAGES: telling a
(record, unit) pair apart record first and unit second, or unit first and record second, counts
one population: the budget's weight two levels up is the sum over the positions of
`held • (the weight of the unit there)` (`two_stages`), in any additive commutative monoid, and
family by family the occupied records' counts in a family are the `held` numbers added over the
positions whose unit is in that family (`two_stages_family`).

(P3) THE WHOLE BUDGET. At `Ψ = fun _ => true` every position is held by exactly half of all the
records (`held_whole`); with (P2) there, this is `Station.weight_books`.

(P4) TYPED ON THE HIERARCHY. `Nat_L (n + 2) = ((Nat_L n → Bool) → Bool)` (`natL_two_levels`, by
`rfl`). A `B : (α → Bool) → Bool` is a budget at level two over a station on `α`: its flip on a
record is `B` at the level-one object "the units the record holds" (`fromTop`); on a restricted
record that object is the filter of the window (`fromTop_restrict`), and (P2) reads for `B` with
nothing else supplied (`two_stages_top`, and at `α := Nat_L n`, `two_stages_natL`).

Lists, whole numbers and an additive commutative monoid of weights; identities only.

## Main statements
* `Station.held`, `two_stages`, `two_stages_family` — (P2).
* `Station.held_whole` — (P3).
* `Station.natL_two_levels`, `fromTop`, `fromTop_restrict`, `two_stages_top`, `two_stages_natL` —
  (P4).
-/

@[expose] public section

namespace InformationTheory
namespace Station

open TwoReadings (sum sum_append sum_map sum_add sum_ext sum_congr_mem sum_filter_cons)
open TwoStages (allAddr allAddr_length)
open Physics.GridRotation (sum_filter_cond)
open Physics.RideCost (sum_smul_const)

variable {α : Type} {M : Type}

/-! ## (P2) Level zero pinned -/

/-- (P2) LEVEL ZERO PINNED. For the budget `Ψ` at level two (a flip on every record of the window)
and a position `i` of the base window: the number of records that `Ψ` occupies and that hold the
unit at position `i`. The records over the window are `allAddr S.window.length`, which is
`S.lift.window`. -/
def held (S : Station α M) (Ψ : List Bool → Bool) (i : ℕ) : ℕ :=
  sum (fun p => cond (Ψ p && p.getD i false) 1 0) (allAddr S.window.length)

/-- the first position of `a :: L` is held by the occupied records whose first flip is on -/
theorem held_zero (S : Station α M) (a : α) (L : List α) (Ψ : List Bool → Bool) :
    (S.on (a :: L)).held Ψ 0 = sum (fun q => cond (Ψ (true :: q)) 1 0) (allAddr L.length) := by
  show sum (fun p => cond (Ψ p && p.getD 0 false) 1 0)
      ((allAddr L.length).map (List.cons true) ++ (allAddr L.length).map (List.cons false)) = _
  rw [sum_append, sum_map, sum_map]
  have h0 : sum (fun q => cond (Ψ (false :: q) && (false :: q).getD 0 false) (1 : ℕ) 0)
      (allAddr L.length) = 0 :=
    TwoReadings.sum_zero_mem _ _ (fun q _ => by
      show cond (Ψ (false :: q) && false) 1 0 = 0
      rw [Bool.and_false]; rfl)
  rw [h0, Nat.add_zero]
  exact sum_ext (fun q => by
    show cond (Ψ (true :: q) && true) 1 0 = _
    rw [Bool.and_true]) _

/-- a later position of `a :: L` is held as the position below in the two halves of the
records -/
theorem held_succ (S : Station α M) (a : α) (L : List α) (Ψ : List Bool → Bool) (i : ℕ) :
    (S.on (a :: L)).held Ψ (i + 1)
      = (S.on L).held (fun q => Ψ (true :: q)) i + (S.on L).held (fun q => Ψ (false :: q)) i := by
  show sum (fun p => cond (Ψ p && p.getD (i + 1) false) 1 0)
      ((allAddr L.length).map (List.cons true) ++ (allAddr L.length).map (List.cons false)) = _
  rw [sum_append, sum_map, sum_map]
  rfl

/-- THE TWO STAGES on a window `L`, for any reading `w` of the units in an additive commutative
monoid: the occupied records' weights added = the positions' `held • w` added. By induction on the
window with the cons structure of `allAddr`, `Ψ` carried along as `fun q => Ψ (b :: q)`, as
`weight_books_aux` is proved. -/
theorem two_stages_aux {N : Type} [AddCommMonoid N] (S : Station α M) (w : α → N) :
    ∀ (L : List α) (Ψ : List Bool → Bool),
    sum (fun p => cond (Ψ p) (sum w (occ L p)) 0) (allAddr L.length)
      = sum (fun x => (S.on L).held Ψ x.1 • w x.2) ((List.range L.length).zip L)
  | [], Ψ => by
      show cond (Ψ []) ((0 : N)) 0 + 0 = 0
      cases Ψ [] <;> exact add_zero 0
  | a :: L, Ψ => by
      have ht := two_stages_aux S w L (fun q => Ψ (true :: q))
      have hf := two_stages_aux S w L (fun q => Ψ (false :: q))
      have e1 : sum (fun p => cond (Ψ p) (sum w (occ (a :: L) p)) 0)
          ((allAddr L.length).map (List.cons true))
          = sum (fun q => cond (Ψ (true :: q)) (1 : ℕ) 0) (allAddr L.length) • w a
            + sum (fun q => cond (Ψ (true :: q)) (sum w (occ L q)) 0) (allAddr L.length) := by
        rw [sum_map, ← sum_smul_const, ← sum_add]
        refine sum_ext (fun q => ?_) _
        show cond (Ψ (true :: q)) (w a + sum w (occ L q)) 0 = _
        cases Ψ (true :: q)
        · show (0 : N) = 0 • w a + 0
          rw [zero_nsmul, add_zero]
        · show w a + sum w (occ L q) = 1 • w a + sum w (occ L q)
          rw [one_nsmul]
      have e0 : sum (fun p => cond (Ψ p) (sum w (occ (a :: L) p)) 0)
          ((allAddr L.length).map (List.cons false))
          = sum (fun q => cond (Ψ (false :: q)) (sum w (occ L q)) 0) (allAddr L.length) :=
        sum_map _ _ _
      have hz : (List.range (a :: L).length).zip (a :: L)
          = (0, a) :: ((List.range L.length).zip L).map (Prod.map Nat.succ id) := by
        rw [List.length_cons, List.range_succ_eq_map, List.zip_cons_cons, List.zip_map_left]
      show sum (fun p => cond (Ψ p) (sum w (occ (a :: L) p)) 0)
          ((allAddr L.length).map (List.cons true) ++ (allAddr L.length).map (List.cons false))
        = _
      rw [sum_append, e1, e0, ht, hf, hz]
      show _ = (S.on (a :: L)).held Ψ 0 • w a
        + sum (fun x => (S.on (a :: L)).held Ψ x.1 • w x.2)
            (((List.range L.length).zip L).map (Prod.map Nat.succ id))
      rw [held_zero, sum_map, add_assoc, ← sum_add]
      congr 1
      refine sum_ext (fun x => ?_) _
      show _ = (S.on (a :: L)).held Ψ (x.1 + 1) • w x.2
      rw [held_succ, add_nsmul]

section Weight
variable [AddCommMonoid M]

/-- (P2) THE TWO STAGES. The budget `Ψ` at level two, read on the window as the record
`S.lift.restrict Ψ`, weighs two levels up what the positions of the base window weigh, each
counted `held` times: telling a (record, unit) pair apart record first and unit second, or unit
first and record second, counts one population. -/
theorem two_stages (S : Station α M) (Ψ : List Bool → Bool) :
    S.lift.lift.weight (S.lift.restrict Ψ)
      = sum (fun x => S.held Ψ x.1 • S.weight x.2) ((List.range S.window.length).zip S.window) := by
  rw [weight_restrict, sum_filter_cond]
  exact two_stages_aux S S.weight S.window Ψ

/-- (P2) THE TWO STAGES, FAMILY BY FAMILY. The occupied records' counts in the family `F` (the
entry `F` of each occupied record's profile `S.lift.box`), added, are the `held` numbers added over
the positions whose unit is in `F`. -/
theorem two_stages_family (S : Station α M) (Ψ : List Bool → Bool) (F : List ℕ) :
    sum (fun p => S.count F (occ S.window p)) (S.lift.window.filter Ψ)
      = sum (fun x => cond (S.box x.2 == F) (S.held Ψ x.1) 0)
          ((List.range S.window.length).zip S.window) := by
  rw [sum_filter_cond]
  refine (two_stages_aux S (fun a => cond (S.box a == F) (1 : ℕ) 0) S.window Ψ).trans ?_
  refine sum_ext (fun x => ?_) _
  show (S.on S.window).held Ψ x.1 • cond (S.box x.2 == F) 1 0 = cond (S.box x.2 == F) (S.held Ψ x.1) 0
  cases S.box x.2 == F
  · exact Nat.mul_zero _
  · exact Nat.mul_one _

end Weight

/-! ## (P3) The whole budget -/

/-- the records of depth `m` holding position `i < m`, doubled, are all `2^m` of them -/
theorem held_all : ∀ (m i : ℕ), i < m →
    2 * sum (fun p => cond (p.getD i false) (1 : ℕ) 0) (allAddr m) = 2 ^ m
  | 0, _, h => absurd h (Nat.not_lt_zero _)
  | m + 1, 0, _ => by
      show 2 * sum (fun p => cond (p.getD 0 false) (1 : ℕ) 0)
        ((allAddr m).map (List.cons true) ++ (allAddr m).map (List.cons false)) = 2 ^ (m + 1)
      rw [sum_append, sum_map, sum_map]
      have h1 : sum (fun q => cond ((true :: q).getD 0 false) (1 : ℕ) 0) (allAddr m) = 2 ^ m :=
        (TwoReadings.sum_const_nsmul (1 : ℕ) (allAddr m)).trans
          (by rw [allAddr_length, smul_eq_mul, Nat.mul_one])
      have h0 : sum (fun q => cond ((false :: q).getD 0 false) (1 : ℕ) 0) (allAddr m) = 0 :=
        TwoReadings.sum_zero_mem _ _ (fun _ _ => rfl)
      rw [h1, h0, Nat.add_zero, Nat.pow_succ, Nat.mul_comm]
  | m + 1, i + 1, h => by
      show 2 * sum (fun p => cond (p.getD (i + 1) false) (1 : ℕ) 0)
        ((allAddr m).map (List.cons true) ++ (allAddr m).map (List.cons false)) = 2 ^ (m + 1)
      rw [sum_append, sum_map, sum_map]
      show 2 * (sum (fun q => cond (q.getD i false) (1 : ℕ) 0) (allAddr m)
          + sum (fun q => cond (q.getD i false) (1 : ℕ) 0) (allAddr m)) = 2 ^ (m + 1)
      rw [Nat.mul_add, held_all m i (Nat.lt_of_succ_lt_succ h), Nat.pow_succ, Nat.mul_two]

/-- (P3) THE WHOLE BUDGET. At `Ψ = fun _ => true` (every record occupied) each position of the
window is held by exactly half of all the records: `2 * held = 2 ^ m`. With (P2) at this budget
(`two_stages S (fun _ => true)`: the all-true record two levels up weighs the whole population's
weight), this is `Station.weight_books`: `2 • Σ_records weight = 2^m • total`, which stays the
owner of that statement. -/
theorem held_whole (S : Station α M) (i : ℕ) (hi : i < S.window.length) :
    2 * S.held (fun _ => true) i = 2 ^ S.window.length :=
  held_all S.window.length i hi

/-! ## (P4) Typed on the hierarchy -/

/-- (P4) an object of level two is one flip on every object of level one, each one flip on every
object of level zero -/
theorem natL_two_levels (n : ℕ) : Nat_L (n + 2) = ((Nat_L n → Bool) → Bool) := rfl

/-- (P4) a budget `B` at level two over a station on `α`, read as a flip on every record: `B` at the
level-one object "the units the record holds" -/
def fromTop [DecidableEq α] (S : Station α M) (B : (α → Bool) → Bool) : List Bool → Bool :=
  fun p => B (fun a => decide (a ∈ occ S.window p))

/-- (P4) on the record of a level-one object `φ`, the budget's flip is `B` at "the units of the
window that `φ` occupies" -/
theorem fromTop_restrict [DecidableEq α] (S : Station α M) (B : (α → Bool) → Bool)
    (φ : α → Bool) :
    S.fromTop B (S.restrict φ) = B (fun a => decide (a ∈ S.window.filter φ)) := by
  show B (fun a => decide (a ∈ occ S.window (S.window.map φ))) = _
  rw [occ_map]

/-- (P4) THE TWO STAGES FOR A BUDGET TYPED AT LEVEL TWO: (P2) for `B : (α → Bool) → Bool` with
nothing else supplied -/
theorem two_stages_top [DecidableEq α] [AddCommMonoid M] (S : Station α M)
    (B : (α → Bool) → Bool) :
    S.lift.lift.weight (S.lift.restrict (S.fromTop B))
      = sum (fun x => S.held (S.fromTop B) x.1 • S.weight x.2)
          ((List.range S.window.length).zip S.window) :=
  two_stages S (S.fromTop B)

/-- (P4) ON THE HIERARCHY: a station on `Nat_L n` and a budget `B : Nat_L (n + 2)`; the pinned
records are readings of `Nat_L (n + 1)` objects (`restrict`), the held positions are `Nat_L n`
objects; (P2) holds for `B` -/
theorem two_stages_natL (n : ℕ) [DecidableEq (Nat_L n)] [AddCommMonoid M] (S : Station (Nat_L n) M)
    (B : Nat_L (n + 2)) :
    S.lift.lift.weight (S.lift.restrict (S.fromTop B))
      = sum (fun x => S.held (S.fromTop B) x.1 • S.weight x.2)
          ((List.range S.window.length).zip S.window) :=
  two_stages_top S B

end Station
end InformationTheory
