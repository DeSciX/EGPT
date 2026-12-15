-- EGPT — Electronic Graph Paper Theory
-- Copyright (C) 2026 Essam Abadir
-- Licensed under the DeSciX Community Source Code License (DCSL) v1.0.
-- See LICENSE and DeSciX_Community_License_v1.pdf in the repository root.
-- Provided WITHOUT ANY WARRANTY. See the DCSL for details.

module

public import LongWay.FromTheTop.StationPlanck
public import LongWay.Gravity.InverseSquare

/-!
# The inverse-square count read from the top: coincidences are two budgets holding one cell

The data are a station `S` and TWO budgets `Ψ₁`, `Ψ₂` taken one level up (each a flip on every
record of the window). A COINCIDENCE is a (cell, record occupied by `Ψ₁`, record occupied by `Ψ₂`)
with the cell held in both records. `coincidences S Ψ₁ Ψ₂` adds `InverseSquare.coin` over every
pair of occupied records. Telling a coincidence apart in two stages, the cell first and then a
record of each budget that holds it, counts the same population:

(S1) COINCIDENCES BY CELL (`coincidences_by_cell`): for any station and any two budgets, the
total is the sum over the positions `i` of the window of `held Ψ₁ i * held Ψ₂ i`
(`StationFromTop.held`). No hypothesis on the station or the budgets.

(S2) WEIGHTED (`coincidences_weighted`): the coincidences of two records are themselves a record
one level up, the cells both hold (`List.zipWith (· && ·) p q`); its weight one level up
(`S.lift.weight`), added over every pair of occupied records, is the sum over the positions of
`(held Ψ₁ i * held Ψ₂ i) • (the weight of the unit there)`, in any additive commutative monoid.

(S3) THE MASS BUDGETS (`records_of_budget`, `held_mass`): on the one-family, weight-one station of
`A` cells (`Station.positions A`), the records the budget `m` occupies ARE the list
`Records.swarm A m` (the same list, not only up to permutation), and at every position the budget
`f + 1` holds `C(n, f)` records, `A = n + 1` (from `held_finest`, the finest reading, and
`records_choose`). `held_mass_agrees`: the one line of agreement with `InverseSquare.occ_count`,
which stays the owner of its statement.

(S4) THE LAW IS A CASE: `InverseSquare.total A m₁ m₂` is (S1)'s left side at the two mass budgets
(`total_from_top`, every `A`, `m₁`, `m₂`), so at `A = n + 1` and masses `f + 1` it is
`A × C(n, f₁) × C(n, f₂)` (`coincidences_masses`, `total_masses`), and the law follows by
`InverseSquare.share` (`law_from_top`, whose type is `InverseSquare.law (n + 1) (f₁ + 1) (f₂ + 1)`
literally: `law_agrees`). `law` and `inverse_square` stay the owners.

(S5) AT EVERY LEVEL (`coincidences_tower`, `coincidences_weighted_tower`): (S1) and (S2) for the
station `S.tower n`, by instantiation. The cells of level `n + 1` are the records of level `n`,
read from above: every family of level `n + 1` is pinned at level `n` by its own weight
(`Station.pinned_iff_lift_family`, `Station.tower_family_pinned`); nothing recurs on `n` beyond
the unfolding of `tower`.

(S6) IN INFORMATION, WITH PRICES (`masses_in_information`): for every cost `c` on positive counts
that adds on products (`EntropyNat.price` through its crossing with `ℕ+`, `LogRatio.read`), the
price of the coincidences at the mass budgets is the price of `A` plus the prices of the two held
counts. The counts are priced as positive whole numbers: `C(n, f)` is positive exactly when
`f ≤ n`, so the masses' condition `f ≤ n` is stated where the counts are priced, and nowhere else.
`law_in_information_from_top`: the one line of agreement with `InverseSquare.law_in_information`
(which stays the owner), in its form `c(A) + c(T) = c(m₁) + c(m₂) + c(W₁) + c(W₂)`.

Lists, whole numbers and an additive commutative monoid of weights; identities only; nothing
divided.
-/

@[expose] public section

namespace InformationTheory
namespace Physics
namespace InverseSquareFromTop

open TwoReadings (sum sum_map sum_ext sum_congr_mem sum_zero_mem sum_comm sum_const_nsmul
  sum_mul_left sum_mul_right)
open TwoStages (allAddr)
open Records (swarm keep countWith records_choose mem_records)
open Station (positions oneFamily oneFamily_weight positions_window held_finest)
open GridRotation (sum_filter_cond)
open RideCost (sum_smul_const)

variable {α : Type} {M : Type}

/-! ## The coincidences of two budgets one level up -/

/-- THE COINCIDENCES OF TWO BUDGETS one level up over a station: over every record `p` that `Ψ₁`
occupies and every record `q` that `Ψ₂` occupies (the records over the window are
`allAddr S.window.length`, which is `S.lift.window`), the cells both hold (`InverseSquare.coin`),
added. -/
def coincidences (S : Station α M) (Ψ₁ Ψ₂ : List Bool → Bool) : ℕ :=
  sum (fun p => sum (fun q => InverseSquare.coin p q) ((allAddr S.window.length).filter Ψ₂))
    ((allAddr S.window.length).filter Ψ₁)

/-- the coincidences of a record of `m` flips with any record, position by position -/
theorem coin_range : ∀ (m : ℕ) (p q : List Bool), p.length = m →
    InverseSquare.coin p q
      = sum (fun i => cond (p.getD i false && q.getD i false) (1 : ℕ) 0) (List.range m)
  | 0, [], _, _ => rfl
  | 0, _ :: _, _, h => absurd h (Nat.succ_ne_zero _)
  | _ + 1, [], _, h => absurd h (Nat.succ_ne_zero _).symm
  | m + 1, a :: p, [], _ => by
      rw [List.range_succ_eq_map]
      show 0 = cond (a && false) 1 0
        + sum (fun i => cond ((a :: p).getD i false && ([] : List Bool).getD i false) (1 : ℕ) 0)
            ((List.range m).map Nat.succ)
      rw [sum_map, Bool.and_false,
        sum_zero_mem _ _ (fun i _ => by
          show cond (p.getD i false && false) (1 : ℕ) 0 = 0
          rw [Bool.and_false]; rfl)]
      rfl
  | m + 1, a :: p, b :: q, h => by
      show cond (a && b) 1 0 + InverseSquare.coin p q = _
      rw [coin_range m p q (Nat.succ.inj h), List.range_succ_eq_map]
      show _ = cond (a && b) 1 0
        + sum (fun i => cond ((a :: p).getD i false && (b :: q).getD i false) (1 : ℕ) 0)
            ((List.range m).map Nat.succ)
      rw [sum_map]
      rfl

/-- one coincidence weighed: kept exactly when both cells are held -/
theorem cond_and_smul {N : Type} [AddCommMonoid N] (a b : Bool) (y : N) :
    cond (a && b) y 0 = (cond a (1 : ℕ) 0 * cond b (1 : ℕ) 0) • y := by
  cases a <;> cases b
  · exact (zero_nsmul y).symm
  · exact (zero_nsmul y).symm
  · exact (zero_nsmul y).symm
  · exact (one_nsmul y).symm

/-- THE TWO STAGES FOR A PAIR OF RECORDS: over two lists of records and a list of cells (each with
its position and its weight), the coincidences weighed and added record first equal, cell first,
the cell's weight times the product of the two lists' counts of records holding it -/
theorem exchange {β N : Type} [AddCommMonoid N] (F₁ F₂ : List (List Bool)) (X : List β)
    (pos : β → ℕ) (w : β → N) :
    sum (fun p => sum (fun q =>
        sum (fun x => cond (p.getD (pos x) false && q.getD (pos x) false) (w x) 0) X) F₂) F₁
      = sum (fun x => (sum (fun p => cond (p.getD (pos x) false) (1 : ℕ) 0) F₁
          * sum (fun q => cond (q.getD (pos x) false) (1 : ℕ) 0) F₂) • w x) X := by
  have inner : ∀ p : List Bool,
      sum (fun q => sum (fun x => cond (p.getD (pos x) false && q.getD (pos x) false) (w x) 0) X) F₂
        = sum (fun x => sum (fun q => cond (p.getD (pos x) false && q.getD (pos x) false) (w x) 0)
            F₂) X :=
    fun p => sum_comm (fun q x => cond (p.getD (pos x) false && q.getD (pos x) false) (w x) 0) X F₂
  refine (sum_ext inner F₁).trans ((sum_comm (fun p x =>
    sum (fun q => cond (p.getD (pos x) false && q.getD (pos x) false) (w x) 0) F₂) X F₁).trans
    (sum_ext (fun x => ?_) X))
  calc sum (fun p => sum (fun q => cond (p.getD (pos x) false && q.getD (pos x) false) (w x) 0)
          F₂) F₁
      = sum (fun p => sum (fun q => (cond (p.getD (pos x) false) (1 : ℕ) 0
          * cond (q.getD (pos x) false) (1 : ℕ) 0) • w x) F₂) F₁ :=
        sum_ext (fun p => sum_ext (fun q => cond_and_smul _ _ _) F₂) F₁
    _ = sum (fun p => sum (fun q => cond (p.getD (pos x) false) (1 : ℕ) 0
          * cond (q.getD (pos x) false) (1 : ℕ) 0) F₂ • w x) F₁ :=
        sum_ext (fun p => sum_smul_const _ _ F₂) F₁
    _ = sum (fun p => sum (fun q => cond (p.getD (pos x) false) (1 : ℕ) 0
          * cond (q.getD (pos x) false) (1 : ℕ) 0) F₂) F₁ • w x :=
        sum_smul_const _ _ F₁
    _ = _ := by
        rw [sum_ext (fun p => sum_mul_left (cond (p.getD (pos x) false) (1 : ℕ) 0)
          (fun q => cond (q.getD (pos x) false) (1 : ℕ) 0) F₂) F₁, sum_mul_right]

/-- `held` read on the occupied records: the records `Ψ` occupies that hold position `i` -/
theorem held_filter (S : Station α M) (Ψ : List Bool → Bool) (i : ℕ) :
    S.held Ψ i = sum (fun p => cond (p.getD i false) (1 : ℕ) 0) ((allAddr S.window.length).filter Ψ) := by
  rw [sum_filter_cond]
  refine sum_ext (fun p => ?_) _
  show cond (Ψ p && p.getD i false) 1 0 = cond (Ψ p) (cond (p.getD i false) 1 0) 0
  cases Ψ p <;> rfl

/-! ## (S1) Coincidences by cell, any station, any two budgets -/

/-- (S1) COINCIDENCES BY CELL. For ANY station and ANY two budgets `Ψ₁`, `Ψ₂` one level up: the
coincidences of every record `Ψ₁` occupies with every record `Ψ₂` occupies, added, are the sum
over the positions of the window of what `Ψ₁` holds there times what `Ψ₂` holds there. The cell
first, then a record of each budget holding it: one population counted in two orders. -/
theorem coincidences_by_cell (S : Station α M) (Ψ₁ Ψ₂ : List Bool → Bool) :
    coincidences S Ψ₁ Ψ₂
      = sum (fun i => S.held Ψ₁ i * S.held Ψ₂ i) (List.range S.window.length) := by
  have hc : coincidences S Ψ₁ Ψ₂
      = sum (fun p => sum (fun q => sum (fun i => cond (p.getD (id i) false && q.getD (id i) false)
          (1 : ℕ) 0) (List.range S.window.length)) ((allAddr S.window.length).filter Ψ₂))
          ((allAddr S.window.length).filter Ψ₁) :=
    sum_congr_mem _ _ _ (fun p hp => sum_ext (fun q =>
      coin_range _ p q (mem_records _ p (List.mem_filter.1 hp).1)) _)
  refine hc.trans ((exchange _ _ (List.range S.window.length) id (fun _ => (1 : ℕ))).trans
    (sum_ext (fun i => ?_) _))
  rw [held_filter S Ψ₁ i, held_filter S Ψ₂ i, smul_eq_mul, Nat.mul_one]
  rfl

/-! ## (S2) Weighted: the coincidences are a record one level up -/

theorem zip_range_cons {β : Type} (a : β) (L : List β) :
    (List.range (a :: L).length).zip (a :: L)
      = (0, a) :: ((List.range L.length).zip L).map (Prod.map Nat.succ id) := by
  rw [List.length_cons, List.range_succ_eq_map, List.zip_cons_cons, List.zip_map_left]

/-- the weight of the units held by both records, position by position -/
theorem occ_meet {N : Type} [AddCommMonoid N] (w : α → N) : ∀ (L : List α) (p q : List Bool),
    sum w (Station.occ L (List.zipWith (· && ·) p q))
      = sum (fun x => cond (p.getD x.1 false && q.getD x.1 false) (w x.2) 0)
          ((List.range L.length).zip L)
  | [], _, _ => rfl
  | a :: L, [], q => by
      show (0 : N) = _
      exact (sum_zero_mem _ _ (fun x _ => rfl)).symm
  | a :: L, b :: p, [] => by
      show (0 : N) = _
      refine (sum_zero_mem _ _ (fun x _ => ?_)).symm
      show cond ((b :: p).getD x.1 false && false) (w x.2) 0 = 0
      rw [Bool.and_false]; rfl
  | a :: L, b :: p, c :: q => by
      have ih := occ_meet w L p q
      rw [zip_range_cons]
      show sum w (cond (b && c) (a :: Station.occ L (List.zipWith (· && ·) p q))
          (Station.occ L (List.zipWith (· && ·) p q)))
        = cond (b && c) (w a) 0
          + sum (fun x => cond ((b :: p).getD x.1 false && (c :: q).getD x.1 false) (w x.2) 0)
              (((List.range L.length).zip L).map (Prod.map Nat.succ id))
      rw [sum_map]
      have e : (fun y : ℕ × α => cond ((b :: p).getD (Prod.map Nat.succ id y).1 false
            && (c :: q).getD (Prod.map Nat.succ id y).1 false) (w (Prod.map Nat.succ id y).2) 0)
          = (fun x => cond (p.getD x.1 false && q.getD x.1 false) (w x.2) 0) := rfl
      rw [e, ← ih]
      cases b && c
      · exact (zero_add _).symm
      · rfl

/-- (S2) COINCIDENCES BY CELL, WEIGHED. For any station weighed in an additive commutative monoid
and any two budgets one level up: the coincidences of two records are the record of the cells
both hold (`List.zipWith (· && ·) p q`); its weight one level up, added over every pair of occupied
records, is the sum over the positions of `(held Ψ₁ i * held Ψ₂ i) • (the weight of the unit
there)`. -/
theorem coincidences_weighted [AddCommMonoid M] (S : Station α M) (Ψ₁ Ψ₂ : List Bool → Bool) :
    sum (fun p => sum (fun q => S.lift.weight (List.zipWith (· && ·) p q))
        (S.lift.window.filter Ψ₂)) (S.lift.window.filter Ψ₁)
      = sum (fun x => (S.held Ψ₁ x.1 * S.held Ψ₂ x.1) • S.weight x.2)
          ((List.range S.window.length).zip S.window) := by
  refine (sum_ext (fun p => sum_ext (fun q => occ_meet S.weight S.window p q) _) _).trans
    ((exchange _ _ ((List.range S.window.length).zip S.window) Prod.fst
      (fun x => S.weight x.2)).trans (sum_ext (fun x => ?_) _))
  rw [held_filter S Ψ₁ x.1, held_filter S Ψ₂ x.1]
  rfl

/-! ## (S3) The mass budgets on the one-family, weight-one station -/

/-- on the one-family, weight-one station the budget `m` occupies the records of `m` trues: the
filter by the budget is `keep m`, the same list -/
theorem filter_budget_keep (W : List α) (m : ℕ) : ∀ L : List (List Bool),
    (∀ p ∈ L, (oneFamily W).lift.weight p = numOnes p) →
    L.filter ((oneFamily W).budget m) = keep m L
  | [], _ => rfl
  | p :: L, h => by
      have ih := filter_budget_keep W m L (fun q hq => h q (List.mem_cons_of_mem p hq))
      have hp := h p (List.mem_cons_self ..)
      cases hb : Nat.beq (numOnes p) m
      · have hne : numOnes p ≠ m := Nat.ne_of_beq_eq_false hb
        rw [List.filter_cons_of_neg (show ¬ ((oneFamily W).budget m p = true) from
          fun e => hne (hp.symm.trans (of_decide_eq_true e))), ih]
        show keep m L = cond (Nat.beq (numOnes p) m) (p :: keep m L) (keep m L)
        rw [hb]; rfl
      · have heq : numOnes p = m := Nat.eq_of_beq_eq_true hb
        rw [List.filter_cons_of_pos (show (oneFamily W).budget m p = true from
          decide_eq_true (hp.trans heq)), ih]
        show p :: keep m L = cond (Nat.beq (numOnes p) m) (p :: keep m L) (keep m L)
        rw [hb]; rfl

theorem length_keep (m : ℕ) : ∀ L : List (List Bool), (keep m L).length = countWith m L
  | [] => rfl
  | p :: L => by
      show (cond (Nat.beq (numOnes p) m) (p :: keep m L) (keep m L)).length
        = cond (Nat.beq (numOnes p) m) 1 0 + countWith m L
      cases Nat.beq (numOnes p) m
      · exact (length_keep m L).trans (Nat.zero_add _).symm
      · exact (congrArg (· + 1) (length_keep m L)).trans (Nat.add_comm _ _)

/-- (S3) THE RECORDS OF A MASS BUDGET ARE THE SWARM. On the one-family, weight-one station of `A`
cells, the records the budget `m` occupies one level up are `Records.swarm A m`, the same list in
the same order. -/
theorem records_of_budget (A m : ℕ) :
    (positions A).lift.window.filter ((positions A).budget m) = swarm A m := by
  show (oneFamily (List.range A)).lift.window.filter ((oneFamily (List.range A)).budget m)
    = keep m (allAddr A)
  rw [filter_budget_keep (List.range A) m _ (oneFamily_weight _)]
  show keep m (allAddr (List.range A).length) = keep m (allAddr A)
  rw [List.length_range]

/-- (S3) WHAT A MASS BUDGET HOLDS AT A CELL. On the one-family, weight-one station of `n + 1`
cells, the budget `f + 1` one level up holds `C(n, f)` records at every position: by the finest
reading (`held_finest`, the position set aside) and the count of the records of `n` flips with
`f` trues (`records_choose`). -/
theorem held_mass (n f i : ℕ) (hi : i ≤ n) :
    (positions (n + 1)).held ((positions (n + 1)).budget (f + 1)) i = n.choose f := by
  have hlt : i < (List.range (n + 1)).length := by rw [List.length_range]; exact Nat.lt_succ_of_le hi
  have ha : (positions (n + 1)).window[i]? = some i := List.getElem?_range (Nat.lt_succ_of_le hi)
  refine (held_finest (positions (n + 1)) f i i ha).trans ?_
  show ((oneFamily ((List.range (n + 1)).eraseIdx i)).lift.window.filter
      ((oneFamily ((List.range (n + 1)).eraseIdx i)).budget f)).length = n.choose f
  rw [filter_budget_keep _ f _ (oneFamily_weight _), length_keep]
  show countWith f (allAddr ((List.range (n + 1)).eraseIdx i).length) = n.choose f
  rw [List.length_eraseIdx_of_lt hlt, List.length_range, Nat.add_sub_cancel, records_choose]

/-- (S3) AGREEMENT with `InverseSquare.occ_count`, which stays the owner of its statement -/
theorem held_mass_agrees (n f i : ℕ) (hi : i ≤ n) :
    ((positions (n + 1)).held ((positions (n + 1)).budget (f + 1)) i : ℤ)
      = InverseSquare.occCount i (f + 1) (allAddr (n + 1)) := by
  rw [held_mass n f i hi, InverseSquare.occ_count n f i hi]

/-! ## (S4) The law is a case -/

theorem cast_sum {β : Type} (f : β → ℕ) : ∀ L : List β,
    ((sum f L : ℕ) : ℤ) = sum (fun x => (f x : ℤ)) L
  | [] => rfl
  | x :: L => by
      show ((f x + sum f L : ℕ) : ℤ) = (f x : ℤ) + sum (fun x => (f x : ℤ)) L
      rw [Nat.cast_add, cast_sum f L]

/-- (S4) THE TOTAL IS THE COINCIDENCES OF TWO MASS BUDGETS. At every `A`, `m₁`, `m₂`:
`InverseSquare.total A m₁ m₂` is (S1)'s left side at the budgets `m₁` and `m₂` one level up over
the one-family, weight-one station of `A` cells. -/
theorem total_from_top (A m₁ m₂ : ℕ) :
    InverseSquare.total A m₁ m₂
      = (coincidences (positions A) ((positions A).budget m₁) ((positions A).budget m₂) : ℤ) := by
  have e₁ : (allAddr (positions A).window.length).filter ((positions A).budget m₁) = swarm A m₁ :=
    records_of_budget A m₁
  have e₂ : (allAddr (positions A).window.length).filter ((positions A).budget m₂) = swarm A m₂ :=
    records_of_budget A m₂
  show _ = ((sum (fun p => sum (fun q => InverseSquare.coin p q)
      ((allAddr (positions A).window.length).filter ((positions A).budget m₂)))
      ((allAddr (positions A).window.length).filter ((positions A).budget m₁)) : ℕ) : ℤ)
  rw [e₁, e₂, cast_sum]
  exact sum_ext (fun p => (cast_sum _ _).symm) _

/-- (S4) THE COINCIDENCES OF TWO MASS BUDGETS: `A × C(n, f₁) × C(n, f₂)` with `A = n + 1`, from
(S1) and (S3) -/
theorem coincidences_masses (n f₁ f₂ : ℕ) :
    coincidences (positions (n + 1)) ((positions (n + 1)).budget (f₁ + 1))
        ((positions (n + 1)).budget (f₂ + 1))
      = (n + 1) * (n.choose f₁ * n.choose f₂) := by
  rw [coincidences_by_cell, sum_congr_mem _ (fun _ => n.choose f₁ * n.choose f₂) _ (fun i hi => by
    have hi' : i ≤ n := Nat.le_of_lt_succ (by
      have h := List.mem_range.1 hi
      rwa [show (positions (n + 1)).window.length = n + 1 from List.length_range] at h)
    show (positions (n + 1)).held _ i * (positions (n + 1)).held _ i = _
    rw [held_mass n f₁ i hi', held_mass n f₂ i hi']), sum_const_nsmul, smul_eq_mul,
    List.length_range]
  show (List.range (n + 1)).length * _ = _
  rw [List.length_range]

/-- (S4) THE TOTAL AT THE MASS BUDGETS: `total (n + 1) (f₁ + 1) (f₂ + 1) = A × C(n, f₁) × C(n, f₂)` -/
theorem total_masses (n f₁ f₂ : ℕ) :
    InverseSquare.total (n + 1) (f₁ + 1) (f₂ + 1)
      = ((n + 1 : ℕ) : ℤ) * (n.choose f₁ : ℤ) * (n.choose f₂ : ℤ) := by
  rw [total_from_top, coincidences_masses, Nat.cast_mul, Nat.cast_mul, mul_assoc]

/-- (S4) THE LAW FROM THE TOP, by `InverseSquare.share` (one unit's share, `(n + 1) × C(n, f) =
(f + 1) × C(n + 1, f + 1)`) -/
theorem law_from_top (n f₁ f₂ : ℕ) :
    ((n + 1 : ℕ) : ℤ) * InverseSquare.total (n + 1) (f₁ + 1) (f₂ + 1)
      = ((f₁ + 1 : ℕ) : ℤ) * ((f₂ + 1 : ℕ) : ℤ) * ((n + 1).choose (f₁ + 1) : ℤ)
          * ((n + 1).choose (f₂ + 1) : ℤ) := by
  have h₁ : ((n + 1 : ℕ) : ℤ) * (n.choose f₁ : ℤ) = ((f₁ + 1 : ℕ) : ℤ) * ((n + 1).choose (f₁ + 1) : ℤ) := by
    rw [← Nat.cast_mul, ← Nat.cast_mul, InverseSquare.share]
  have h₂ : ((n + 1 : ℕ) : ℤ) * (n.choose f₂ : ℤ) = ((f₂ + 1 : ℕ) : ℤ) * ((n + 1).choose (f₂ + 1) : ℤ) := by
    rw [← Nat.cast_mul, ← Nat.cast_mul, InverseSquare.share]
  rw [total_masses]
  calc ((n + 1 : ℕ) : ℤ) * (((n + 1 : ℕ) : ℤ) * (n.choose f₁ : ℤ) * (n.choose f₂ : ℤ))
      = (((n + 1 : ℕ) : ℤ) * (n.choose f₁ : ℤ)) * (((n + 1 : ℕ) : ℤ) * (n.choose f₂ : ℤ)) := by ring
    _ = _ := by rw [h₁, h₂]; ring

/-- (S4) AGREEMENT with `InverseSquare.law`, which stays the owner: the statement read from the top
is the owner's at `A = n + 1`, `m = f + 1`, type for type -/
theorem law_agrees (n f₁ f₂ : ℕ) :
    law_from_top n f₁ f₂ = InverseSquare.law (n + 1) (f₁ + 1) (f₂ + 1) := rfl

/-! ## (S5) At every level -/

/-- (S5) COINCIDENCES BY CELL AT EVERY LEVEL. (S1) for the station `S.tower n`: the cells of level
`n + 1` are the records of level `n`, read from above (`Station.pinned_iff_lift_family`,
`Station.tower_family_pinned`: every family of the upper level is pinned one level down by its
own weight); the statement is (S1) itself, instantiated, with no recursion on `n` beyond the
unfolding of `tower`. -/
theorem coincidences_tower [AddCommMonoid M] (S : Station α M) (n : ℕ) (Ψ₁ Ψ₂ : List Bool → Bool) :
    coincidences (S.tower n) Ψ₁ Ψ₂
      = sum (fun i => (S.tower n).held Ψ₁ i * (S.tower n).held Ψ₂ i)
          (List.range (S.tower n).window.length) :=
  coincidences_by_cell (S.tower n) Ψ₁ Ψ₂

/-- (S5) (S2) at every level of the tower, by instantiation -/
theorem coincidences_weighted_tower [AddCommMonoid M] (S : Station α M) (n : ℕ)
    (Ψ₁ Ψ₂ : List Bool → Bool) :
    sum (fun p => sum (fun q => (S.tower n).lift.weight (List.zipWith (· && ·) p q))
        ((S.tower n).lift.window.filter Ψ₂)) ((S.tower n).lift.window.filter Ψ₁)
      = sum (fun x => ((S.tower n).held Ψ₁ x.1 * (S.tower n).held Ψ₂ x.1) • (S.tower n).weight x.2)
          ((List.range (S.tower n).window.length).zip (S.tower n).window) :=
  coincidences_weighted (S.tower n) Ψ₁ Ψ₂

/-! ## (S6) In information, with prices -/

/-- the coincidences of two mass budgets are a positive count when each mass fits the window
(`f ≤ n`, the condition under which `C(n, f)` is positive) -/
theorem coincidences_pos (n f₁ f₂ : ℕ) (h₁ : f₁ ≤ n) (h₂ : f₂ ≤ n) :
    0 < coincidences (positions (n + 1)) ((positions (n + 1)).budget (f₁ + 1))
        ((positions (n + 1)).budget (f₂ + 1)) := by
  rw [coincidences_masses]
  exact Nat.mul_pos (Nat.succ_pos n) (Nat.mul_pos (Nat.choose_pos h₁) (Nat.choose_pos h₂))

/-- (S6) THE COINCIDENCES IN INFORMATION. For every cost `c` on positive counts that adds on
products, with values in any additive commutative monoid: the price of the coincidences of two
mass budgets is the price of the area `A = n + 1` plus the prices of what each budget holds at a
cell, `C(n, f₁)` and `C(n, f₂)`. The counts are positive, hence priced, when `f₁, f₂ ≤ n`. -/
theorem masses_in_information {N : Type} [AddCommMonoid N] (c : ℕ+ → N)
    (add : ∀ a b, c (a * b) = c a + c b) (n f₁ f₂ : ℕ) (h₁ : f₁ ≤ n) (h₂ : f₂ ≤ n) :
    c ⟨_, coincidences_pos n f₁ f₂ h₁ h₂⟩
      = c ⟨n + 1, Nat.succ_pos n⟩ + c ⟨n.choose f₁, Nat.choose_pos h₁⟩
          + c ⟨n.choose f₂, Nat.choose_pos h₂⟩ := by
  have e : (⟨_, coincidences_pos n f₁ f₂ h₁ h₂⟩ : ℕ+)
      = (⟨n + 1, Nat.succ_pos n⟩ : ℕ+)
          * ((⟨n.choose f₁, Nat.choose_pos h₁⟩ : ℕ+) * (⟨n.choose f₂, Nat.choose_pos h₂⟩ : ℕ+)) :=
    PNat.eq (coincidences_masses n f₁ f₂)
  exact (congrArg c e).trans ((add _ _).trans
    ((congrArg (fun t => c ⟨n + 1, Nat.succ_pos n⟩ + t) (add _ _)).trans (add_assoc _ _ _).symm))

/-- (S6) AGREEMENT with `InverseSquare.law_in_information`, which stays the owner, in its form
`c(A) + c(T) = c(m₁) + c(m₂) + c(W₁) + c(W₂)` (at `A = 2r × 2r`, `c(A) = c(2r) + c(2r)`): from
(S6) and one unit's share, `A × C(n, f) = m × W` -/
theorem law_in_information_from_top {N : Type} [AddCommMonoid N] (c : ℕ+ → N)
    (add : ∀ a b, c (a * b) = c a + c b) (n f₁ f₂ : ℕ) (h₁ : f₁ ≤ n) (h₂ : f₂ ≤ n) :
    c ⟨n + 1, Nat.succ_pos n⟩ + c ⟨_, coincidences_pos n f₁ f₂ h₁ h₂⟩
      = c ⟨f₁ + 1, Nat.succ_pos f₁⟩ + c ⟨f₂ + 1, Nat.succ_pos f₂⟩
          + c ⟨(n + 1).choose (f₁ + 1), Nat.choose_pos (Nat.succ_le_succ h₁)⟩
          + c ⟨(n + 1).choose (f₂ + 1), Nat.choose_pos (Nat.succ_le_succ h₂)⟩ := by
  have e₁ : (⟨n + 1, Nat.succ_pos n⟩ : ℕ+) * (⟨n.choose f₁, Nat.choose_pos h₁⟩ : ℕ+)
      = (⟨f₁ + 1, Nat.succ_pos f₁⟩ : ℕ+)
          * (⟨(n + 1).choose (f₁ + 1), Nat.choose_pos (Nat.succ_le_succ h₁)⟩ : ℕ+) :=
    PNat.eq (InverseSquare.share n f₁)
  have e₂ : (⟨n + 1, Nat.succ_pos n⟩ : ℕ+) * (⟨n.choose f₂, Nat.choose_pos h₂⟩ : ℕ+)
      = (⟨f₂ + 1, Nat.succ_pos f₂⟩ : ℕ+)
          * (⟨(n + 1).choose (f₂ + 1), Nat.choose_pos (Nat.succ_le_succ h₂)⟩ : ℕ+) :=
    PNat.eq (InverseSquare.share n f₂)
  have a₁ : c ⟨n + 1, Nat.succ_pos n⟩ + c ⟨n.choose f₁, Nat.choose_pos h₁⟩
      = c ⟨f₁ + 1, Nat.succ_pos f₁⟩ + c ⟨(n + 1).choose (f₁ + 1), Nat.choose_pos (Nat.succ_le_succ h₁)⟩ :=
    (add _ _).symm.trans ((congrArg c e₁).trans (add _ _))
  have a₂ : c ⟨n + 1, Nat.succ_pos n⟩ + c ⟨n.choose f₂, Nat.choose_pos h₂⟩
      = c ⟨f₂ + 1, Nat.succ_pos f₂⟩ + c ⟨(n + 1).choose (f₂ + 1), Nat.choose_pos (Nat.succ_le_succ h₂)⟩ :=
    (add _ _).symm.trans ((congrArg c e₂).trans (add _ _))
  rw [masses_in_information c add n f₁ f₂ h₁ h₂]
  calc c ⟨n + 1, Nat.succ_pos n⟩ + (c ⟨n + 1, Nat.succ_pos n⟩ + c ⟨n.choose f₁, Nat.choose_pos h₁⟩
          + c ⟨n.choose f₂, Nat.choose_pos h₂⟩)
      = (c ⟨n + 1, Nat.succ_pos n⟩ + c ⟨n.choose f₁, Nat.choose_pos h₁⟩)
          + (c ⟨n + 1, Nat.succ_pos n⟩ + c ⟨n.choose f₂, Nat.choose_pos h₂⟩) := by ac_rfl
    _ = (c ⟨f₁ + 1, Nat.succ_pos f₁⟩ + c ⟨(n + 1).choose (f₁ + 1), Nat.choose_pos (Nat.succ_le_succ h₁)⟩)
          + (c ⟨f₂ + 1, Nat.succ_pos f₂⟩
            + c ⟨(n + 1).choose (f₂ + 1), Nat.choose_pos (Nat.succ_le_succ h₂)⟩) := by rw [a₁, a₂]
    _ = _ := by ac_rfl

end InverseSquareFromTop
end Physics
end InformationTheory
