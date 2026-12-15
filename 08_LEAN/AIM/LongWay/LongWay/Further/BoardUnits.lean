-- EGPT — Electronic Graph Paper Theory
-- Copyright (C) 2026 Essam Abadir
-- Licensed under the DeSciX Community Source Code License (DCSL) v1.0.
-- See LICENSE and DeSciX_Community_License_v1.pdf in the repository root.
-- Provided WITHOUT ANY WARRANTY. See the DCSL for details.

module

public import LongWay.Further.Inherit
public import LongWay.RH.BoardCovariance
public import LongWay.Common.Records

/-!
# The board is the units of the budget, sorted by the number of ones

`Conservation.board c t` lists the `t + 1` boxes of a budget of `2^t` flips, box `k` weighing
`C(t,k)` units and carrying the quantum `read c (quantum (boxUnits t k _))`. The units themselves
are the `2^t` addresses `TwoStages.allAddr t`; an address is read by its box, the number of ones in
it. Here the board's sums are the units' sums, so the board's covariance of quanta and modes is the
units' covariance, and by `Inherit.budget_units` it is minus one square per join of halves.
Nothing existing is restated or changed: each tie is a new statement beside the old.

## Main statements
* (B1) GROUPING. `BoardUnits.grouping`: for any `H : ℕ → R`, the sum over `allAddr t` of
  `H (numOnes a)` is `wsum t H (t + 1)`, the sum over `k < t + 1` of `C(t,k) × H k`; Pascal's rule
  against the recursion of the listing (`wsum_pascal`).
* (B2) THE FIVE SUMS. `units_is_cnt`, `quanta_is_sum`, `quantaSq_is_sum`, `modes_is_sum`,
  `quantaModes_is_sum`: the board's sums are the units' sums, an address read by `unitQ c t`, the
  board's quantum of its box (`boxQ`, the board's own expression; `board_eq`).
* (B3) THE TIE. `board_cov_is_units_cov`: the left side of
  `Conservation.board_covariance_is_minus_variance` is `cov (B − q) q (allAddr t)`;
  `board_covariance_by_joins`: at the board's budget it is `−Partition.between t q q (allAddr t)`;
  `board_var_is_units_var`, `board_variance_by_joins`: the right side's variance, join by join.

No statement here uses `Classical.choice`.
-/

@[expose] public section

namespace InformationTheory
namespace BoardUnits

open TwoReadings Conservation LogRatio Records

variable {R : Type} [CommRing R]

/-! ## (B1) Grouping -/

/-- the box-weighted sum: `Σ_{k < n} C(t,k) × H k` -/
def wsum (t : ℕ) (H : ℕ → R) (n : ℕ) : R :=
  sum (fun k => (Nat.choose t k : R) * H k) (List.range n)

theorem wsum_succ (t : ℕ) (H : ℕ → R) (n : ℕ) :
    wsum t H (n + 1) = wsum t H n + (Nat.choose t n : R) * H n := by
  unfold wsum
  rw [List.range_succ, sum_append]
  show _ + ((Nat.choose t n : R) * H n + 0) = _
  rw [add_zero]

/-- Pascal's rule on the box-weighted sum -/
theorem wsum_pascal (t : ℕ) (H : ℕ → R) : ∀ n : ℕ,
    wsum (t + 1) H (n + 1) = wsum t (fun k => H (k + 1)) n + wsum t H (n + 1)
  | 0 => by
      rw [wsum_succ, wsum_succ]
      show (0 : R) + (Nat.choose (t + 1) 0 : R) * H 0 = 0 + (0 + (Nat.choose t 0 : R) * H 0)
      rw [Nat.choose_zero_right, Nat.choose_zero_right]; ring
  | n + 1 => by
      rw [wsum_succ, wsum_pascal t H n, wsum_succ t (fun k => H (k + 1)) n, wsum_succ t H (n + 1),
        Nat.choose_succ_succ, Nat.cast_add]
      ring

/-- (B1) GROUPING. A reading of the `2^t` addresses by their number of ones, added over the
addresses, is the board's `C(t,k)`-weighted sum over the boxes `k = 0 … t`. -/
theorem grouping : ∀ (t : ℕ) (H : ℕ → R),
    sum (fun a => H (numOnes a)) (TwoStages.allAddr t) = wsum t H (t + 1)
  | 0, H => by
      have h0 : wsum 0 H 0 = 0 := rfl
      rw [wsum_succ, h0, Nat.choose_zero_right]
      show H 0 + 0 = (0 : R) + ((1 : ℕ) : R) * H 0
      rw [Nat.cast_one]; ring
  | t + 1, H => by
      rw [TwoStages.allAddr, sum_append, sum_map, sum_map]
      have e1 : (fun a => H (numOnes (true :: a))) = (fun a => H (numOnes a + 1)) :=
        funext fun a => by rw [numOnes_true]
      have e2 : (fun a => H (numOnes (false :: a))) = (fun a => H (numOnes a)) :=
        funext fun a => by rw [numOnes_false]
      rw [e1, e2, grouping t (fun k => H (k + 1)), grouping t H, wsum_pascal t H (t + 1), wsum_succ t H (t + 1),
        Nat.choose_succ_self, Nat.cast_zero, zero_mul, add_zero]

/-! ## (B2) The board's five sums are the units' sums -/

/-- the board's quantum of box `k` (its own expression, at `min k t`, which is `k` on every box) -/
def boxQ (c : PNat → R) (t k : ℕ) : R :=
  LogRatio.read c (quantum (boxUnits t (min k t) (Nat.min_le_right k t)))

/-- an address's quantum: the board's quantum of its box, the number of ones in it -/
def unitQ (c : PNat → R) (t : ℕ) (a : List Bool) : R := boxQ c t (numOnes a)

theorem boxUnits_congr {t k k' : ℕ} (e : k = k') (h : k ≤ t) (h' : k' ≤ t) :
    boxUnits t k h = boxUnits t k' h' := by
  subst e; rfl

theorem board_eq (c : PNat → R) (t : ℕ) :
    Conservation.board c t = (List.range (t + 1)).map fun k => ((Nat.choose t k : R), boxQ c t k) := by
  unfold Conservation.board
  rw [← List.map_coe_finRange_eq_range, List.map_map]
  apply List.map_congr_left
  intro k _
  show ((Nat.choose t k.1 : R), _) = ((Nat.choose t k.1 : R), boxQ c t k.1)
  unfold boxQ
  rw [boxUnits_congr (Nat.min_eq_left (Nat.le_of_lt_succ k.2)) (Nat.min_le_right k.1 t)
    (Nat.le_of_lt_succ k.2)]

variable {β : Type}

theorem units_map (w f : β → R) : ∀ L : List β, units (L.map fun x => (w x, f x)) = sum w L
  | [] => rfl
  | x :: L => by
      show w x + units (L.map fun x => (w x, f x)) = w x + sum w L
      rw [units_map w f L]

theorem quanta_map (w f : β → R) : ∀ L : List β,
    quanta (L.map fun x => (w x, f x)) = sum (fun x => w x * f x) L
  | [] => rfl
  | x :: L => by
      show w x * f x + quanta (L.map fun x => (w x, f x)) = w x * f x + sum (fun x => w x * f x) L
      rw [quanta_map w f L]

theorem quantaSq_map (w f : β → R) : ∀ L : List β,
    quantaSq (L.map fun x => (w x, f x)) = sum (fun x => w x * (f x * f x)) L
  | [] => rfl
  | x :: L => by
      show w x * f x * f x + quantaSq (L.map fun x => (w x, f x))
        = w x * (f x * f x) + sum (fun x => w x * (f x * f x)) L
      rw [quantaSq_map w f L, mul_assoc]

theorem modes_map (B : R) (w f : β → R) : ∀ L : List β,
    modes B (L.map fun x => (w x, f x)) = sum (fun x => w x * (B - f x)) L
  | [] => rfl
  | x :: L => by
      show w x * (B - f x) + modes B (L.map fun x => (w x, f x))
        = w x * (B - f x) + sum (fun x => w x * (B - f x)) L
      rw [modes_map B w f L]

theorem quantaModes_map (B : R) (w f : β → R) : ∀ L : List β,
    quantaModes B (L.map fun x => (w x, f x)) = sum (fun x => w x * (f x * (B - f x))) L
  | [] => rfl
  | x :: L => by
      show w x * f x * (B - f x) + quantaModes B (L.map fun x => (w x, f x))
        = w x * (f x * (B - f x)) + sum (fun x => w x * (f x * (B - f x))) L
      rw [quantaModes_map B w f L, mul_assoc]

/-- (B2) the board's units are the addresses, counted -/
theorem units_is_cnt (c : PNat → R) (t : ℕ) :
    units (Conservation.board c t) = cnt (TwoStages.allAddr t) := by
  have g := grouping t (fun _ => (1 : R))
  rw [sum_const, one_mul] at g
  rw [g, board_eq, units_map]
  unfold wsum
  have e : (fun k => (Nat.choose t k : R) * 1) = fun k => (Nat.choose t k : R) :=
    funext fun k => mul_one _
  rw [e]

/-- (B2) the board's quanta are the addresses' quanta, added -/
theorem quanta_is_sum (c : PNat → R) (t : ℕ) :
    quanta (Conservation.board c t) = sum (unitQ c t) (TwoStages.allAddr t) := by
  rw [board_eq, quanta_map]
  exact (grouping t (boxQ c t)).symm

/-- (B2) the board's squared quanta are the addresses' squared quanta, added -/
theorem quantaSq_is_sum (c : PNat → R) (t : ℕ) :
    quantaSq (Conservation.board c t) = sum (fun a => unitQ c t a * unitQ c t a) (TwoStages.allAddr t) := by
  rw [board_eq, quantaSq_map]
  exact (grouping t (fun k => boxQ c t k * boxQ c t k)).symm

/-- (B2) the board's modes are the addresses' modes `B − q`, added -/
theorem modes_is_sum (c : PNat → R) (t : ℕ) (B : R) :
    modes B (Conservation.board c t) = sum (fun a => B - unitQ c t a) (TwoStages.allAddr t) := by
  rw [board_eq, modes_map]
  exact (grouping t (fun k => B - boxQ c t k)).symm

/-- (B2) the board's quanta times modes are the addresses', added -/
theorem quantaModes_is_sum (c : PNat → R) (t : ℕ) (B : R) :
    quantaModes B (Conservation.board c t)
      = sum (fun a => unitQ c t a * (B - unitQ c t a)) (TwoStages.allAddr t) := by
  rw [board_eq, quantaModes_map]
  exact (grouping t (fun k => boxQ c t k * (B - boxQ c t k))).symm

/-! ## (B3) The tie -/

/-- (B3) the left side of `board_covariance_is_minus_variance`, for any budget reading `B`, is
the units' covariance of modes and quanta on the `2^t` addresses -/
theorem board_cov_is_units_cov (c : PNat → R) (t : ℕ) (B : R) :
    units (Conservation.board c t) * quantaModes B (Conservation.board c t) - quanta (Conservation.board c t) * modes B (Conservation.board c t)
      = cov (fun a => B - unitQ c t a) (unitQ c t) (TwoStages.allAddr t) := by
  rw [units_is_cnt, quantaModes_is_sum, quanta_is_sum, modes_is_sum]
  have e : (fun a => (B - unitQ c t a) * unitQ c t a) = fun a => unitQ c t a * (B - unitQ c t a) :=
    funext fun a => mul_comm _ _
  unfold cov
  rw [e]; ring

/-- (B3) the board's variance of quanta is the units' variance on the `2^t` addresses -/
theorem board_var_is_units_var (c : PNat → R) (t : ℕ) :
    units (Conservation.board c t) * quantaSq (Conservation.board c t) - quanta (Conservation.board c t) * quanta (Conservation.board c t)
      = var (unitQ c t) (TwoStages.allAddr t) := by
  rw [units_is_cnt, quantaSq_is_sum, quanta_is_sum]; rfl

/-- (B3) THE TIE. The board's covariance of quanta and modes, at the board's own budget, is minus
one square per join of halves of the `2^t` addresses (`Inherit.budget_units`). -/
theorem board_covariance_by_joins (c : PNat → R) (t : ℕ) :
    units (Conservation.board c t) * quantaModes (LogRatio.read c (budget (boardUnits t))) (Conservation.board c t)
        - quanta (Conservation.board c t) * modes (LogRatio.read c (budget (boardUnits t))) (Conservation.board c t)
      = -Partition.between t (unitQ c t) (unitQ c t) (TwoStages.allAddr t) := by
  rw [board_cov_is_units_cov, Inherit.budget_units]

/-- (B3) the board's variance of quanta is one square per join of halves of the `2^t` addresses -/
theorem board_variance_by_joins (c : PNat → R) (t : ℕ) :
    units (Conservation.board c t) * quantaSq (Conservation.board c t)
        - quanta (Conservation.board c t) * quanta (Conservation.board c t)
      = Partition.between t (unitQ c t) (unitQ c t) (TwoStages.allAddr t) := by
  rw [board_var_is_units_var, Partition.var_eq_between _ t _ (TwoStages.allAddr_length t)]

end BoardUnits
end InformationTheory
