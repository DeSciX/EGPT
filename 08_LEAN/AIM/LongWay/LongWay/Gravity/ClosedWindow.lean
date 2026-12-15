-- EGPT — Electronic Graph Paper Theory
-- Copyright (C) 2026 Essam Abadir
-- Licensed under the DeSciX Community Source Code License (DCSL) v1.0.
-- See LICENSE and DeSciX_Community_License_v1.pdf in the repository root.
-- Provided WITHOUT ANY WARRANTY. See the DCSL for details.

module

public import LongWay.Gravity.WindowLaw
public import LongWay.Common.TwoStages

/-!
# A closed window is a ring of twice its length

A window of `n` cells on one axis, closed by two reflecting walls. Under channel exclusion its
state on the axis is two records of length `n` (`HeadOnCount`): `fw` (a unit hopping forward
at the cell, or not) and `bk` (a unit hopping back). One step (`closedStep`): every unit streams
one cell along its hop; a unit that would cross a wall is turned back instead, its hop reversed
and its cell kept. So the forward record moves one cell on, taking in at the near end the back
unit turned at the near wall (`streamIn`), and the back record moves one cell back, taking in at
the far end the forward unit turned at the far wall.

Lay the two records head to tail, `ring fw bk = fw ++ bk.reverse`: a record of `2n` cells.

* (W4) `ringEquiv`: pairs of records of length `n` ≃ records of length `n + n`, by
  `TwoStages.split` and the reversal of the second record.
* (W4) `step_is_unshift`, `ringEquiv_step`: one step of the closed window is one
  `InverseSquare.unshift` of the ring (the last entry to the front: around the ring, the content of
  every cell moves one cell on).
* (W4) `ring_mass`: the count of units is the ring's `numOnes`.
* (W4) `ring_head_on`: the coincidences of the ring with its own reverse are twice the head-on
  pairs of the window (`coin fw bk`).
* (W4) `closed_law`, `closed_shifted_total`: `InverseSquare.law` and `shifted_total` read on the
  window with walls: over every pair of states of two closed windows of `n` cells with `m₁` and
  `m₂` units, `(n + n) × total = m₁ × m₂ × W₁ × W₂`; and after any numbers of steps `k₁`, `k₂` of
  the two windows the coincidences of their rings total the same.

No statement here uses `Classical.choice`.
-/

@[expose] public section

namespace InformationTheory
namespace Physics
namespace ClosedWindow

open Records ThermalTick TwoReadings InverseSquare WindowLaw TwoStages

/-! ## The step of a closed window -/

/-- forward streaming along a record with `a` entering at the near end: every entry moves one cell
on; the result is the new record and the entry that reaches the far wall -/
def streamIn (a : Bool) : List Bool → List Bool × Bool
  | [] => ([], a)
  | x :: xs => (a :: (streamIn x xs).1, (streamIn x xs).2)

/-- (W4) ONE STEP OF THE CLOSED WINDOW. The back unit at the first cell is turned at the near wall
and enters the forward record there; the forward record streams one cell on; the forward unit at
the last cell is turned at the far wall and enters the back record there; the back record streams
one cell back. -/
def closedStep : List Bool → List Bool → List Bool × List Bool
  | fw, [] => (fw, [])
  | fw, b :: bk => ((streamIn b fw).1, bk ++ [(streamIn b fw).2])

/-- the two records laid head to tail: the ring of `2n` cells -/
def ring (fw bk : List Bool) : List Bool := fw ++ bk.reverse

theorem streamIn_snoc : ∀ (a : Bool) (xs : List Bool), (streamIn a xs).1 ++ [(streamIn a xs).2] = a :: xs
  | _, [] => rfl
  | a, x :: xs => by
      show a :: ((streamIn x xs).1 ++ [(streamIn x xs).2]) = a :: x :: xs
      rw [streamIn_snoc x xs]

theorem length_streamIn : ∀ (a : Bool) (xs : List Bool), (streamIn a xs).1.length = xs.length
  | _, [] => rfl
  | a, x :: xs => by
      show ((streamIn x xs).1.length + 1) = xs.length + 1
      rw [length_streamIn x xs]

theorem unshift_snoc (p : List Bool) (b : Bool) : unshift (p ++ [b]) = b :: p :=
  unshift_shift (b :: p)

/-- (W4) THE STEP IS ONE ROTATION OF THE RING. For records of one length, the ring of the stepped
window is the ring unshifted: `ring (closedStep fw bk) = unshift (ring fw bk)`. -/
theorem step_is_unshift : ∀ (fw bk : List Bool), fw.length = bk.length →
    ring (closedStep fw bk).1 (closedStep fw bk).2 = unshift (ring fw bk)
  | [], [], _ => rfl
  | _ :: _, [], h => absurd h (Nat.succ_ne_zero _)
  | fw, b :: bk, _ => by
      show (streamIn b fw).1 ++ (bk ++ [(streamIn b fw).2]).reverse = unshift (fw ++ (b :: bk).reverse)
      have e1 : (bk ++ [(streamIn b fw).2]).reverse = [(streamIn b fw).2] ++ bk.reverse := by
        rw [List.reverse_append]; rfl
      rw [e1, List.reverse_cons, ← List.append_assoc fw, unshift_snoc, ← List.append_assoc, streamIn_snoc]
      rfl

theorem length_step : ∀ (fw bk : List Bool), fw.length = bk.length →
    (closedStep fw bk).1.length = fw.length ∧ (closedStep fw bk).2.length = bk.length
  | fw, [], _ => ⟨rfl, rfl⟩
  | fw, b :: bk, _ => by
      refine ⟨length_streamIn b fw, ?_⟩
      show (bk ++ [(streamIn b fw).2]).length = bk.length + 1
      rw [List.length_append]; rfl

/-! ## The Equiv of states -/

/-- the reversal of a record, as an `Equiv` of records of one length -/
def revEquiv (n : ℕ) : Addr n ≃ Addr n where
  toFun l := ⟨l.1.reverse, by rw [List.length_reverse, l.2]⟩
  invFun l := ⟨l.1.reverse, by rw [List.length_reverse, l.2]⟩
  left_inv l := Subtype.ext (List.reverse_reverse l.1)
  right_inv l := Subtype.ext (List.reverse_reverse l.1)

/-- (W4) THE CLOSED WINDOW'S STATES ARE THE RING'S RECORDS. Pairs of records of length `n` ≃
records of length `n + n`: `(fw, bk) ↦ fw ++ bk.reverse`, back by `take n` and the reversal of
`drop n` (`TwoStages.split`). -/
def ringEquiv (n : ℕ) : Addr n × Addr n ≃ Addr (n + n) :=
  ((split n n).trans (Equiv.prodCongr (Equiv.refl (Addr n)) (revEquiv n))).symm

theorem ringEquiv_apply (n : ℕ) (x : Addr n × Addr n) : (ringEquiv n x).1 = ring x.1.1 x.2.1 := rfl

/-- one step of the closed window on its states -/
def stepA (n : ℕ) (x : Addr n × Addr n) : Addr n × Addr n :=
  (⟨(closedStep x.1.1 x.2.1).1, by rw [(length_step x.1.1 x.2.1 (by rw [x.1.2, x.2.2])).1, x.1.2]⟩,
   ⟨(closedStep x.1.1 x.2.1).2, by rw [(length_step x.1.1 x.2.1 (by rw [x.1.2, x.2.2])).2, x.2.2]⟩)

/-- one rotation of the ring on its records -/
def unshiftA (m : ℕ) (r : Addr m) : Addr m := ⟨unshift r.1, by rw [length_unshift, r.2]⟩

/-- (W4) THE EQUIV CARRIES THE STEP TO THE ROTATION: `ringEquiv (step x) = unshift (ringEquiv x)`. -/
theorem ringEquiv_step (n : ℕ) (x : Addr n × Addr n) :
    ringEquiv n (stepA n x) = unshiftA (n + n) (ringEquiv n x) :=
  Subtype.ext (step_is_unshift x.1.1 x.2.1 (by rw [x.1.2, x.2.2]))

/-! ## What the Equiv carries -/

/-- (W4) THE COUNT OF UNITS IS THE RING'S MASS: `numOnes (ring fw bk) = numOnes fw + numOnes bk`. -/
theorem ring_mass (fw bk : List Bool) : numOnes (ring fw bk) = numOnes fw + numOnes bk := by
  rw [ring, numOnes_append, numOnes_reverse]

theorem coin_comm : ∀ p q : List Bool, coin p q = coin q p
  | [], [] => rfl
  | [], _ :: _ => rfl
  | _ :: _, [] => rfl
  | a :: p, b :: q => by
      show cond (a && b) 1 0 + coin p q = cond (b && a) 1 0 + coin q p
      rw [Bool.and_comm, coin_comm p q]

theorem coin_reverse : ∀ p q : List Bool, p.length = q.length → coin p.reverse q.reverse = coin p q
  | [], [], _ => rfl
  | [], _ :: _, h => absurd h (Nat.succ_ne_zero _).symm
  | _ :: _, [], h => absurd h (Nat.succ_ne_zero _)
  | a :: p, b :: q, h => by
      rw [List.reverse_cons, List.reverse_cons,
        coin_append _ _ _ _ (by rw [List.length_reverse, List.length_reverse, Nat.succ.inj h]),
        coin_reverse p q (Nat.succ.inj h)]
      show coin p q + (cond (a && b) 1 0 + 0) = cond (a && b) 1 0 + coin p q
      rw [Nat.add_zero, Nat.add_comm]

/-- (W4) THE HEAD-ON PAIRS ARE THE RING'S COINCIDENCES WITH ITS OWN REVERSE. For records of one
length: `coin (ring fw bk) (ring fw bk).reverse = 2 × coin fw bk`. Each head-on pair of the window
is met twice around the ring. -/
theorem ring_head_on (fw bk : List Bool) (h : fw.length = bk.length) :
    coin (ring fw bk) (ring fw bk).reverse = 2 * coin fw bk := by
  have e : (ring fw bk).reverse = bk ++ fw.reverse := by
    rw [ring, List.reverse_append, List.reverse_reverse]
  rw [e, ring, coin_append fw bk bk.reverse fw.reverse h,
    coin_reverse bk fw h.symm, coin_comm bk fw, Nat.two_mul]

/-! ## The inverse-square count read on a closed window -/

/-- (W4) `InverseSquare.law` READ ON CLOSED WINDOWS. Through `ringEquiv` the states of a closed
window of `n` cells with `m` units are the arrangements of a swarm of mass `m` on the ring of
`n + n` cells (`ring_mass`); over every pair of states of two such windows,
`(n + n) × total = m₁ × m₂ × W₁ × W₂`. -/
theorem closed_law (n m₁ m₂ : ℕ) :
    ((n + n : ℕ) : ℤ) * total (n + n) m₁ m₂
      = (m₁ : ℤ) * m₂ * ((n + n).choose m₁ : ℤ) * ((n + n).choose m₂ : ℤ) :=
  law (n + n) m₁ m₂

/-- `k` steps of the ring the other way -/
def unshiftN : ℕ → List Bool → List Bool
  | 0, p => p
  | k + 1, p => unshift (unshiftN k p)

theorem shiftN_succ' : ∀ (k : ℕ) (p : List Bool), shiftN (k + 1) p = shiftN k (shift p)
  | 0, _ => rfl
  | k + 1, p => by
      show shift (shiftN (k + 1) p) = shift (shiftN k (shift p))
      rw [shiftN_succ' k p]

theorem shiftN_append : ∀ (p q : List Bool), shiftN p.length (p ++ q) = q ++ p
  | [], q => by rw [List.append_nil]; rfl
  | a :: p, q => by
      show shiftN (p.length + 1) (a :: (p ++ q)) = q ++ a :: p
      rw [shiftN_succ']
      show shiftN p.length ((p ++ q) ++ [a]) = q ++ a :: p
      rw [List.append_assoc, shiftN_append p (q ++ [a]), List.append_assoc]
      rfl

theorem shiftN_add : ∀ (a b : ℕ) (p : List Bool), shiftN (a + b) p = shiftN a (shiftN b p)
  | 0, b, p => by rw [Nat.zero_add]; rfl
  | a + 1, b, p => by
      rw [Nat.succ_add]
      show shift (shiftN (a + b) p) = shift (shiftN a (shiftN b p))
      rw [shiftN_add a b p]

/-- on a ring of `L + 1` cells, one rotation the other way is `L` rotations -/
theorem unshift_eq_shiftN (L : ℕ) (p : List Bool) (h : p.length = L + 1) : unshift p = shiftN L p := by
  have hl : (unshift p).length = L + 1 := by rw [length_unshift, h]
  have hp := shift_unshift p
  revert hl hp
  cases unshift p with
  | nil => intro hl; exact absurd hl (Nat.succ_ne_zero L).symm
  | cons c r =>
      intro hl hp
      have hr : r.length = L := Nat.succ.inj hl
      rw [← hp]
      show c :: r = shiftN L (r ++ [c])
      rw [← hr, shiftN_append]
      rfl

theorem length_unshiftN : ∀ (k : ℕ) (p : List Bool), (unshiftN k p).length = p.length
  | 0, _ => rfl
  | k + 1, p => by
      show (unshift (unshiftN k p)).length = _
      rw [length_unshift, length_unshiftN k p]

theorem unshiftN_eq_shiftN (L : ℕ) : ∀ (k : ℕ) (p : List Bool), p.length = L + 1 →
    unshiftN k p = shiftN (k * L) p
  | 0, p, _ => by rw [Nat.zero_mul]; rfl
  | k + 1, p, h => by
      show unshift (unshiftN k p) = _
      rw [unshift_eq_shiftN L _ (by rw [length_unshiftN, h]), unshiftN_eq_shiftN L k p h,
        ← shiftN_add, Nat.succ_mul, Nat.add_comm]

theorem unshiftN_nil : ∀ k : ℕ, unshiftN k [] = []
  | 0 => rfl
  | k + 1 => by show unshift (unshiftN k []) = []; rw [unshiftN_nil k]; rfl

theorem shiftN_nil : ∀ j : ℕ, shiftN j [] = []
  | 0 => rfl
  | j + 1 => by show shift (shiftN j []) = []; rw [shiftN_nil j]; rfl

/-- `k` steps of the closed window -/
def stepN : ℕ → List Bool × List Bool → List Bool × List Bool
  | 0, x => x
  | k + 1, x => closedStep (stepN k x).1 (stepN k x).2

/-- (W4) `k` steps of the closed window are `k` rotations of its ring -/
theorem stepN_is_unshiftN (fw bk : List Bool) (h : fw.length = bk.length) : ∀ k : ℕ,
    ring (stepN k (fw, bk)).1 (stepN k (fw, bk)).2 = unshiftN k (ring fw bk)
      ∧ (stepN k (fw, bk)).1.length = fw.length ∧ (stepN k (fw, bk)).2.length = bk.length
  | 0 => ⟨rfl, rfl, rfl⟩
  | k + 1 => by
      obtain ⟨e, h1, h2⟩ := stepN_is_unshiftN fw bk h k
      have hk : (stepN k (fw, bk)).1.length = (stepN k (fw, bk)).2.length := by rw [h1, h2, h]
      obtain ⟨l1, l2⟩ := length_step _ _ hk
      refine ⟨?_, ?_, ?_⟩
      · show ring (closedStep (stepN k (fw, bk)).1 (stepN k (fw, bk)).2).1
            (closedStep (stepN k (fw, bk)).1 (stepN k (fw, bk)).2).2 = unshift (unshiftN k (ring fw bk))
        rw [step_is_unshift _ _ hk, e]
      · show (closedStep (stepN k (fw, bk)).1 (stepN k (fw, bk)).2).1.length = _
        rw [l1, h1]
      · show (closedStep (stepN k (fw, bk)).1 (stepN k (fw, bk)).2).2.length = _
        rw [l2, h2]

/-- (W4) `InverseSquare.shifted_total` READ ON CLOSED WINDOWS. Over every pair of ring records of
two closed windows of `n` cells with `m₁` and `m₂` units, the coincidences of the rings after
`k₁` and `k₂` steps of the two windows (`k` steps are `unshiftN k` of the ring,
`stepN_is_unshiftN`) total the population's total coincidences. -/
theorem closed_shifted_total (n m₁ m₂ k₁ k₂ : ℕ) :
    TwoReadings.sum (fun p => TwoReadings.sum (fun q => (coin (unshiftN k₁ p) (unshiftN k₂ q) : ℤ))
      (swarm (n + n) m₂)) (swarm (n + n) m₁)
      = total (n + n) m₁ m₂ := by
  have key : ∀ (k : ℕ) (p : List Bool), p.length = n + n → unshiftN k p = shiftN (k * (n + n - 1)) p := by
    intro k p hp
    cases hA : n + n with
    | zero =>
        rw [hA] at hp
        rw [List.eq_nil_of_length_eq_zero hp, unshiftN_nil, shiftN_nil]
    | succ L =>
        rw [hA] at hp
        rw [Nat.add_sub_cancel]
        exact unshiftN_eq_shiftN L k p hp
  rw [← shifted_total (n + n) m₁ m₂ (k₁ * (n + n - 1)) (k₂ * (n + n - 1))]
  unfold totalBy
  apply sum_congr_mem
  intro p hp
  apply sum_congr_mem
  intro q hq
  rw [key k₁ p (len_swarm hp), key k₂ q (len_swarm hq)]

end ClosedWindow
end Physics
end InformationTheory
