-- EGPT — Electronic Graph Paper Theory
-- Copyright (C) 2026 Essam Abadir
-- Licensed under the DeSciX Community Source Code License (DCSL) v1.0.
-- See LICENSE and DeSciX_Community_License_v1.pdf in the repository root.
-- Provided WITHOUT ANY WARRANTY. See the DCSL for details.

module

public import LongWay.FromTheTop.StationHalf
public import LongWay.FromTheTop.TickIsStation
public import LongWay.Further.RideCost
public import LongWay.RH.WholeNumberRH

/-!
# The self-mirrored family at half: the instances

`Station.record_half` read at the stations on the books, the uniformity of each supplied by proof.

(i) THE TICK (`tick_half`): a tick whose mirror is in its family has `2 × forward = n` and its drift
is `0`: the tick at rest (`TickIsStation.weight_forward`, `weight_back`; `TickBudget.drift`).

(ii) THE CAVITY: `Station.cavity_fam_half`, `Station.cavity_tower_fam_half` (in
`Entropy/StationHalf`).

(iii) A NUMBER'S PRIME ATOMS (`number_half`): a record of the station of `n`'s prime atoms occupies
a divisor `d` and its mirror the co-divisor `n / d` (`RideCost.mirror_codivisor`). If the two are in
one family then, for every cost that adds on products, `2 • c d = c n`, and `d * d = n`: the
profile of a record is the count of each prime it holds, so a record and its mirror in one family
occupy rearrangements of one list of atoms, whose products are equal (`RideCost.mirror_prod`).
In the constructive logarithm: `log_add (log d) (log d) = log n` (`number_log_half`).

(H7) THE WHOLE-NUMBER STATEMENT, READ THIS WAY (`wholeNumber_half`): on the board's station (the
`t` positions of a budget's address, each one flip weighing `c 2` for a cost `c` that adds on
products, `boardStation`), a record in the family of its mirror weighs half the budget's information, which
`riemannHypothesisWN_proved` reads as `t * c 2`.

Whole numbers, lists, an additive (cancellative) commutative monoid or commutative ring of weights;
identities only; nothing divided in any definition.

## Main statements
* `tick_half` — (H6)(i).
* `number_uniform`, `number_count`, `perm_of_count`, `number_half`, `number_log_half` — (H6)(iii).
* `boardStation`, `wholeNumber_half` — (H7).
-/

@[expose] public section

namespace InformationTheory
namespace Physics
namespace HalfInstances

open TwoReadings (sum sum_const_nsmul)
open Station (occ mirror number entry_box record_half record_mirror_weight number_weight
  logCost_atom_add single_beq)
open TickIsStation (hopStation onHops weight_forward weight_back onHops_total)
open RideCost (mirror_prod mirror_codivisor number_mirror)

/-! ## (H6)(i) The tick -/

/-- (H6)(i) THE TICK AT REST: a tick of `n` hops in the family of its mirror has `2 × forward = n`,
and its drift is `0` -/
theorem tick_half (n : ℕ) (p : List Bool) (hp : p ∈ (hopStation n).lift.window)
    (h : (hopStation n).lift.box (mirror p) = (hopStation n).lift.box p) :
    2 * TickBudget.forward p = (n : ℤ) ∧ TickBudget.drift p = 0 := by
  have hf : (hopStation n).lift.weight p = TickBudget.forward p := weight_forward (List.range n) p hp
  have hb : (hopStation n).lift.weight (mirror p) = TickBudget.back p :=
    weight_back (List.range n) p hp
  have ht : (hopStation n).total = (n : ℤ) := by
    show (onHops (List.range n)).total = _
    rw [onHops_total, List.length_range]
  have e := record_half (hopStation n) (fun _ _ _ _ _ => rfl) p hp h
  have em := record_mirror_weight (hopStation n) (fun _ _ _ _ _ => rfl) p hp h
  rw [two_nsmul, hf, ht] at e
  rw [hb, hf] at em
  refine ⟨by omega, ?_⟩
  unfold TickBudget.drift
  omega

/-! ## (H6)(iii) A number's prime atoms -/

section Number
variable {M : Type}

/-- the station of a number's prime atoms is uniform, by construction: one family is one prime -/
theorem number_uniform [AddCommMonoid M] (n : ℕ+) (c : ℕ → M) :
    ∀ a ∈ (number n c).window, ∀ b ∈ (number n c).window,
      (number n c).box a = (number n c).box b → (number n c).weight a = (number n c).weight b :=
  fun _ _ _ _ e => congrArg c (List.head_eq_of_cons_eq e)

/-- the count of the prime family `[a]` in a list of atoms is the list's count of `a` -/
theorem number_count (n : ℕ+) (c : ℕ → M) (a : ℕ) :
    ∀ l : List ℕ, (number n c).count [a] l = l.count a
  | [] => rfl
  | x :: l => by
      rw [List.count_cons, ← number_count n c a l]
      show cond ([x] == [a]) 1 0 + (number n c).count [a] l = _
      rw [single_beq]
      cases hb : Nat.beq x a
      · have hx : x ≠ a := Nat.ne_of_beq_eq_false hb
        simp [hx]
      · have hx : x = a := Nat.eq_of_beq_eq_true hb
        subst hx
        simp [Nat.add_comm]

/-- two lists of whole numbers with the same count of every number are rearrangements of each other
(constructive: Mathlib's `List.perm_iff_count` prints `Classical.choice`) -/
theorem perm_of_count : ∀ (l₁ l₂ : List ℕ), (∀ a, l₁.count a = l₂.count a) → l₁.Perm l₂
  | [], [], _ => List.Perm.refl _
  | [], y :: l₂, h => by
      have e := h y
      rw [List.count_nil, List.count_cons_self] at e
      exact absurd e (Nat.succ_ne_zero _).symm
  | x :: l₁, l₂, h => by
      have hx : x ∈ l₂ :=
        List.count_pos_iff.1 (by rw [← h x, List.count_cons_self]; exact Nat.succ_pos _)
      obtain ⟨s, t, rfl⟩ := List.append_of_mem hx
      refine ((perm_of_count l₁ (s ++ t) (fun a => ?_)).cons x).trans List.perm_middle.symm
      have e := h a
      rw [List.count_cons, List.count_append, List.count_cons] at e
      rw [List.count_append]
      omega

variable [AddCancelCommMonoid M]

/-- (H6)(iii) A DIVISOR IN THE FAMILY OF ITS CO-DIVISOR: for every cost that adds on products, the
divisor `d` a record occupies costs half the number, and `d` is its own co-divisor, `d * d = n` -/
theorem number_half (n : ℕ+) (c : ℕ → M) (hc : ∀ a b, 0 < a → 0 < b → c (a * b) = c a + c b)
    (p : List Bool) (hp : p ∈ (number n c).lift.window)
    (h : (number n c).lift.box (mirror p) = (number n c).lift.box p) :
    2 • c (occ (number n c).window p).prod = c n
      ∧ (occ (number n c).window p).prod * (occ (number n c).window p).prod = n := by
  have hw := record_mirror_weight (number n c) (number_uniform n c) p hp h
  rw [number_weight n c hc (mirror p), number_weight n c hc p, mirror_codivisor n c p hp] at hw
  have hperm : (occ (number n c).window (mirror p)).Perm (occ (number n c).window p) := by
    refine perm_of_count _ _ (fun a => ?_)
    rw [← number_count n c a, ← number_count n c a, ← entry_box, ← entry_box, h]
  have hprod := mirror_prod n c p hp
  rw [hperm.prod_eq] at hprod
  refine ⟨?_, hprod⟩
  have e := number_mirror n c hc p hp
  rw [hw] at e
  rw [two_nsmul]
  exact e

end Number

/-- (H6)(iii) IN THE CONSTRUCTIVE LOGARITHM: a divisor `d` in the family of its co-divisor has
`log_add (log d) (log d) = log n` -/
theorem number_log_half (n : ℕ+) (p : List Bool)
    (hp : p ∈ (number n fun q => LogRatio.log q.toPNat').lift.window)
    (h : (number n fun q => LogRatio.log q.toPNat').lift.box (mirror p)
      = (number n fun q => LogRatio.log q.toPNat').lift.box p) :
    log_add (LogRatio.log (occ (number n fun q => LogRatio.log q.toPNat').window p).prod.toPNat')
        (LogRatio.log (occ (number n fun q => LogRatio.log q.toPNat').window p).prod.toPNat')
      = LogRatio.log n :=
  (two_nsmul _).symm.trans (((number_half n _ logCost_atom_add p hp h).1).trans
    (congrArg LogRatio.log (PNat.coe_toPNat' n)))

/-! ## (H7) The whole-number statement, read this way -/

/-- the board's station: the `t` positions of a budget's address, one family, each position one
flip weighing `w` -/
def boardStation {R : Type} (w : R) (t : ℕ) : Station ℕ R :=
  ⟨List.range t, fun _ => [0], fun _ => w⟩

/-- (H7) THE WHOLE-NUMBER STATEMENT, READ THIS WAY: on the board's station, for every cost that adds
on products, a record in the family of its mirror weighs half the budget's information, which
`riemannHypothesisWN_proved` reads as `t * c 2` -/
theorem wholeNumber_half {R : Type} [CommRing R] (c : PNat → R) (hc : ∀ a b, c (a * b) = c a + c b)
    (t : ℕ) (p : List Bool) (hp : p ∈ (boardStation (c 2) t).lift.window)
    (h : (boardStation (c 2) t).lift.box (mirror p) = (boardStation (c 2) t).lift.box p) :
    2 • (boardStation (c 2) t).lift.weight p = LogRatio.read c (LogRatio.budget (LogRatio.boardUnits t)) := by
  rw [record_half (boardStation (c 2) t) (fun _ _ _ _ _ => rfl) p hp h,
    (riemannHypothesisWN_proved.2 R c hc t).1]
  show sum (fun _ => c 2) (List.range t) = (t : R) * c 2
  rw [sum_const_nsmul, List.length_range, nsmul_eq_mul]

end HalfInstances
end Physics
end InformationTheory
