-- EGPT — Electronic Graph Paper Theory
-- Copyright (C) 2026 Essam Abadir
-- Licensed under the DeSciX Community Source Code License (DCSL) v1.0.
-- See LICENSE and DeSciX_Community_License_v1.pdf in the repository root.
-- Provided WITHOUT ANY WARRANTY. See the DCSL for details.

module

public import LongWay.Further.Counted

/-!
# One full turn: the law of the coincidences on one pair of records

`InverseSquare.law` counts the coincidences over the whole population of arrangements. Here the
same product of masses is the count for ONE pair of records followed through one period of the
ring: every unit of `p` meets every unit of `q` exactly once while `q` turns once around against
`p`.

* `full_turn`: for records `p`, `q` of length `A`,
  `Σ_{k < A} coin p (shiftN k q) = numOnes p × numOnes q`. A double sum exchanged: the turn sums
  each cell of `p` against every cell of `q` once (`window_const`, the turn's periodicity
  `head_period`).
* `full_turn_both`, `turn_relative`: both records turning (`shiftN a` on `p`, `shiftN b` on `q`);
  only the relative turn enters, and over a full period of it the total is the same product.
* `half_turn`: on a ring of `n + n` cells, the even relative turns `0, 2, …, 2n − 2` total
  `E p × E q + O p × O q` and the odd ones `E p × O q + O p × E q`, `E`, `O` the units on the even
  and the odd cells (`evenOnes`, `oddOnes`).
* THE WALLED WINDOW, its state its own placed units (the restriction of a field to the window).
  `walled_turn`: after `k` walled steps the head-on pairs of a window (the ring
  against its own reverse, `WalledWindow.head_on_after`) are the coincidences of the ring with its
  reverse turned by `2k`: the ring against its own reverse turns two cells a step
  (`HeadOnCount.tick_one`). `walled_turn_period`: the head-on pairs repeat after `m + 1` steps.
  So in its period one walled window realises exactly the even relative turns, each once in
  `m + 1` steps. `walled_half_period`: over those `m + 1` steps the head-on pairs total
  `E × E' + O × O'`, and since reversing a ring of even length exchanges its even and odd cells
  (`even_reverse`), `2 × E × O` (`walled_half_period_EO`). The odd relative turns are never
  realised by one window; their total is `half_turn`'s second identity.
* `walled_two_windows`: one walled window turning against the ring of a second window of the same
  length realises every relative turn in its period `2(m + 1)`, and the head-on count of the turn
  is the product of the two windows' counts on their axes.

No statement here uses `Classical.choice`.
-/

@[expose] public section

namespace InformationTheory
namespace Physics
namespace FullTurn

open ThermalTick TwoReadings InverseSquare ClosedWindow Window WalledWindow LatticeEquation
  LocalBalance Stress HeadOnCount Counted
open FieldLevel (Field placed)

/-! ## Sums over the cells `0, …, n − 1` -/

theorem sum_cells_front (F : ℕ → ℤ) (n : ℕ) :
    TwoReadings.sum F (cells (n + 1)) = F 0 + TwoReadings.sum (fun j => F (Nat.succ j)) (cells n) := by
  show F 0 + TwoReadings.sum F ((cells n).map Nat.succ) = _
  rw [sum_map]

theorem sum_cells_last : ∀ (n : ℕ) (F : ℕ → ℤ),
    TwoReadings.sum F (cells (n + 1)) = TwoReadings.sum F (cells n) + F n
  | 0, F => by show F 0 + 0 = 0 + F 0; ring
  | n + 1, F => by
      rw [sum_cells_front F (n + 1), sum_cells_last n (fun j => F (Nat.succ j)), sum_cells_front F n]
      show F 0 + (TwoReadings.sum (fun j => F (Nat.succ j)) (cells n) + F (n + 1))
        = F 0 + TwoReadings.sum (fun j => F (Nat.succ j)) (cells n) + F (n + 1)
      ring

theorem sum_cells_congr : ∀ (n : ℕ) (F G : ℕ → ℤ), (∀ i, i < n → F i = G i) →
    TwoReadings.sum F (cells n) = TwoReadings.sum G (cells n)
  | 0, _, _, _ => rfl
  | n + 1, F, G, h => by
      rw [sum_cells_front F n, sum_cells_front G n, h 0 (Nat.succ_pos n),
        sum_cells_congr n (fun j => F (Nat.succ j)) (fun j => G (Nat.succ j))
          (fun i hi => h (i + 1) (Nat.succ_lt_succ hi))]

/-- a sum of `n` readings spaced `d` apart, of a reading of period `d × n`, does not change when
its start moves by `d` -/
theorem window_step (g : ℕ → ℤ) (d n : ℕ) (hg : ∀ t, g (t + d * n) = g t) (s : ℕ) :
    TwoReadings.sum (fun j => g (d * j + (s + d))) (cells n) = TwoReadings.sum (fun j => g (d * j + s)) (cells n) := by
  cases n with
  | zero => rfl
  | succ n =>
      have h1 := sum_cells_front (fun j => g (d * j + s)) (n + 1)
      have h2 := sum_cells_last (n + 1) (fun j => g (d * j + s))
      have e : (fun j => g (d * j + (s + d))) = (fun j => g (d * Nat.succ j + s)) :=
        funext fun j => congrArg g (by rw [Nat.mul_succ]; ring)
      have hn : g (d * (n + 1) + s) = g (d * 0 + s) := by
        rw [Nat.mul_zero, Nat.zero_add, Nat.add_comm (d * (n + 1)) s, hg s]
      have h3 : g (d * 0 + s) + TwoReadings.sum (fun j => g (d * Nat.succ j + s)) (cells (n + 1))
          = TwoReadings.sum (fun j => g (d * j + s)) (cells (n + 1)) + g (d * 0 + s) := by
        rw [hn] at h2; exact h1.symm.trans h2
      rw [e]
      exact add_left_cancel (h3.trans (add_comm _ _))

/-- the start may move by any multiple of `d` -/
theorem window_const (g : ℕ → ℤ) (d n : ℕ) (hg : ∀ t, g (t + d * n) = g t) :
    ∀ (a s : ℕ), TwoReadings.sum (fun j => g (d * j + (s + d * a))) (cells n)
      = TwoReadings.sum (fun j => g (d * j + s)) (cells n)
  | 0, s => by rw [Nat.mul_zero, Nat.add_zero]
  | a + 1, s => by
      rw [show s + d * (a + 1) = (s + d * a) + d by rw [Nat.mul_succ, Nat.add_assoc],
        window_step g d n hg (s + d * a), window_const g d n hg a s]

/-! ## A record read through its turns -/

/-- the cell read at position `0` after `t` turns of the ring -/
def head (q : List Bool) (t : ℕ) : ℤ := bit (occ (shiftN t q) 0)

/-- cell `i` after `k` turns is cell `0` after `k + i` turns -/
theorem occ_shiftN_cell (q : List Bool) (n : ℕ) (hq : q.length = n + 1) :
    ∀ (i : ℕ), i ≤ n → ∀ k : ℕ, occ (shiftN k q) i = occ (shiftN (k + i) q) 0
  | 0, _, _ => rfl
  | i + 1, hi, k => by
      have e : occ (shift (shiftN k q)) i = occ (shiftN k q) (i + 1) :=
        occ_shift_lt (by rw [length_shiftN, hq]) (Nat.lt_of_succ_le hi)
      have e' : occ (shiftN (k + 1) q) i = occ (shiftN k q) (i + 1) := e
      rw [← e', occ_shiftN_cell q n hq i (Nat.le_of_succ_le hi) (k + 1),
        show k + 1 + i = k + (i + 1) by omega]

/-- a full turn brings the record back -/
theorem shiftN_length (q : List Bool) : shiftN q.length q = q := by
  have h := shiftN_append q []
  rw [List.append_nil, List.nil_append] at h
  exact h

theorem head_period (q : List Bool) (t : ℕ) : head q (t + q.length) = head q t := by
  unfold head; rw [shiftN_add, shiftN_length]

theorem sum_cells_occ : ∀ (A : ℕ) (q : List Bool), q.length = A →
    TwoReadings.sum (fun i => bit (occ q i)) (cells A) = numOnes q
  | 0, [], _ => rfl
  | 0, _ :: _, h => absurd h (Nat.succ_ne_zero _)
  | _ + 1, [], h => absurd h (Nat.succ_ne_zero _).symm
  | A + 1, a :: q, h => by
      rw [sum_cells_front, numOnes_cons, ← sum_cells_occ A q (Nat.succ.inj h)]
      rfl

theorem numOnes_shiftN : ∀ (k : ℕ) (p : List Bool), numOnes (shiftN k p) = numOnes p
  | 0, _ => rfl
  | k + 1, p => by
      show numOnes (shift (shiftN k p)) = _
      rw [numOnes_shift, numOnes_shiftN k p]

/-- the same turn of both records keeps their coincidences -/
theorem coin_shiftN_both : ∀ (j : ℕ) (p q : List Bool), p.length = q.length →
    coin (shiftN j p) (shiftN j q) = coin p q
  | 0, _, _, _ => rfl
  | j + 1, p, q, h => by
      show coin (shift (shiftN j p)) (shift (shiftN j q)) = _
      rw [coin_shift _ _ (by rw [length_shiftN, length_shiftN, h]), coin_shiftN_both j p q h]

/-! ## One full turn -/

/-- ONE FULL TURN. For two records of length `A`, the coincidences of `p` with `q` turned by
`k`, added over the `A` relative positions of one period, are the product of the masses: every
unit of `p` meets every unit of `q` exactly once in a full turn. One pair of records, one period,
no population. -/
theorem full_turn (A : ℕ) (p q : List Bool) (hp : p.length = A) (hq : q.length = A) :
    TwoReadings.sum (fun k => (coin p (shiftN k q) : ℤ)) (cells A) = (numOnes p : ℤ) * numOnes q := by
  cases A with
  | zero =>
      rw [List.eq_nil_of_length_eq_zero hp, List.eq_nil_of_length_eq_zero hq]; rfl
  | succ n =>
      have e1 : (fun k => (coin p (shiftN k q) : ℤ))
          = (fun k => TwoReadings.sum (fun i => bit (occ p i) * bit (occ (shiftN k q) i)) (cells (n + 1))) :=
        funext fun k => coin_cells (n + 1) p (shiftN k q) hp (by rw [length_shiftN, hq])
      have e2 : ∀ i, i < n + 1 →
          TwoReadings.sum (fun k => bit (occ (shiftN k q) i)) (cells (n + 1)) = numOnes q := by
        intro i hi
        have c1 : TwoReadings.sum (fun k => bit (occ (shiftN k q) i)) (cells (n + 1))
            = TwoReadings.sum (fun k => head q (1 * k + (0 + 1 * i))) (cells (n + 1)) := by
          apply congrArg (fun F => TwoReadings.sum F (cells (n + 1)))
          funext k
          rw [occ_shiftN_cell q n hq i (Nat.le_of_lt_succ hi) k]
          show bit (occ (shiftN (k + i) q) 0) = bit (occ (shiftN (1 * k + (0 + 1 * i)) q) 0)
          rw [Nat.one_mul, Nat.one_mul, Nat.zero_add]
        have c2 : TwoReadings.sum (fun k => head q (1 * k + 0)) (cells (n + 1))
            = TwoReadings.sum (fun k => bit (occ q k)) (cells (n + 1)) := by
          apply sum_cells_congr
          intro k hk
          show bit (occ (shiftN (1 * k + 0) q) 0) = bit (occ (shiftN 0 q) k)
          rw [occ_shiftN_cell q n hq k (Nat.le_of_lt_succ hk) 0, Nat.one_mul, Nat.add_zero, Nat.zero_add]
        rw [c1, window_const (head q) 1 (n + 1) (fun t => by rw [Nat.one_mul, ← hq]; exact head_period q t) i 0,
          c2, sum_cells_occ (n + 1) q hq]
      have e3 : TwoReadings.sum (fun i => TwoReadings.sum (fun k => bit (occ p i) * bit (occ (shiftN k q) i))
            (cells (n + 1))) (cells (n + 1))
          = TwoReadings.sum (fun i => bit (occ p i) * (numOnes q : ℤ)) (cells (n + 1)) :=
        sum_cells_congr (n + 1) _ _ (fun i hi => by
          show TwoReadings.sum (fun k => bit (occ p i) * bit (occ (shiftN k q) i)) (cells (n + 1))
            = bit (occ p i) * (numOnes q : ℤ)
          rw [sum_mul_left, e2 i hi])
      rw [e1, sum_comm, e3, sum_mul_right, sum_cells_occ (n + 1) p hp]

/-- ONLY THE RELATIVE TURN ENTERS: `p` turned by `a` against `q` turned by `a + k` is `p` against
`q` turned by `k`. -/
theorem turn_relative (a k : ℕ) (p q : List Bool) (h : p.length = q.length) :
    coin (shiftN a p) (shiftN (a + k) q) = coin p (shiftN k q) := by
  rw [shiftN_add, coin_shiftN_both a p (shiftN k q) (by rw [length_shiftN, h])]

/-- ONE FULL TURN WITH BOTH RECORDS TURNING. `p` turned by `a`, `q` turned by `b`, and the relative
turn `k` running over a full period: the total is the product of the masses. -/
theorem full_turn_both (A : ℕ) (p q : List Bool) (hp : p.length = A) (hq : q.length = A) (a b : ℕ) :
    TwoReadings.sum (fun k => (coin (shiftN a p) (shiftN k (shiftN b q)) : ℤ)) (cells A)
      = (numOnes p : ℤ) * numOnes q := by
  rw [full_turn A (shiftN a p) (shiftN b q) (by rw [length_shiftN, hp]) (by rw [length_shiftN, hq]),
    numOnes_shiftN, numOnes_shiftN]

/-! ## Half a turn: the even and the odd relative turns -/

/-- the units on the even cells `0, 2, …, 2n − 2` -/
def evenOnes (n : ℕ) (p : List Bool) : ℤ := TwoReadings.sum (fun j => bit (occ p (2 * j))) (cells n)

/-- the units on the odd cells `1, 3, …, 2n − 1` -/
def oddOnes (n : ℕ) (p : List Bool) : ℤ := TwoReadings.sum (fun j => bit (occ p (2 * j + 1))) (cells n)

/-- the readings at relative turns `s, s + 2, …, s + 2(n − 1)`, read at cell `0` -/
def stride (q : List Bool) (n s : ℕ) : ℤ := TwoReadings.sum (fun j => head q (2 * j + s)) (cells n)

/-- the cells `0, …, 2n − 1` are the even cells and the odd cells -/
theorem sum_cells_split (F : ℕ → ℤ) : ∀ n : ℕ,
    TwoReadings.sum F (cells (n + n))
      = TwoReadings.sum (fun j => F (2 * j)) (cells n) + TwoReadings.sum (fun j => F (2 * j + 1)) (cells n)
  | 0 => by show (0 : ℤ) = 0 + 0; ring
  | n + 1 => by
      rw [show n + 1 + (n + 1) = (n + n + 1) + 1 by omega, sum_cells_last (n + n + 1) F,
        sum_cells_last (n + n) F, sum_cells_split F n, sum_cells_last n (fun j => F (2 * j)),
        sum_cells_last n (fun j => F (2 * j + 1))]
      show TwoReadings.sum (fun j => F (2 * j)) (cells n) + TwoReadings.sum (fun j => F (2 * j + 1)) (cells n)
          + F (n + n) + F (n + n + 1)
        = TwoReadings.sum (fun j => F (2 * j)) (cells n) + F (2 * n)
          + (TwoReadings.sum (fun j => F (2 * j + 1)) (cells n) + F (2 * n + 1))
      rw [Nat.two_mul n]; ring

theorem stride_even (q : List Bool) (n : ℕ) (hq : q.length = n + n) (s a : ℕ) :
    stride q n (s + 2 * a) = stride q n s :=
  window_const (head q) 2 n (fun t => by rw [Nat.two_mul, ← hq]; exact head_period q t) a s

theorem stride_zero (q : List Bool) (n : ℕ) (hq : q.length = n + n) : stride q n 0 = evenOnes n q := by
  cases n with
  | zero => rfl
  | succ n =>
      have hq' : q.length = (n + 1 + n) + 1 := by omega
      unfold stride evenOnes
      apply sum_cells_congr
      intro j hj
      show bit (occ (shiftN (2 * j + 0) q) 0) = bit (occ (shiftN 0 q) (2 * j))
      rw [occ_shiftN_cell q (n + 1 + n) hq' (2 * j) (by omega) 0, Nat.zero_add, Nat.add_zero]

theorem stride_one (q : List Bool) (n : ℕ) (hq : q.length = n + n) : stride q n 1 = oddOnes n q := by
  cases n with
  | zero => rfl
  | succ n =>
      have hq' : q.length = (n + 1 + n) + 1 := by omega
      unfold stride oddOnes
      apply sum_cells_congr
      intro j hj
      show bit (occ (shiftN (2 * j + 1) q) 0) = bit (occ (shiftN 0 q) (2 * j + 1))
      rw [occ_shiftN_cell q (n + 1 + n) hq' (2 * j + 1) (by omega) 0, Nat.zero_add]

/-- the turns `c, c + 2, …` cell by cell -/
theorem stride_cells (n : ℕ) (p q : List Bool) (hp : p.length = n + n) (hq : q.length = n + n) (c : ℕ) :
    TwoReadings.sum (fun j => (coin p (shiftN (2 * j + c) q) : ℤ)) (cells n)
      = TwoReadings.sum (fun i => bit (occ p i) * stride q n (c + i)) (cells (n + n)) := by
  cases n with
  | zero => rfl
  | succ n =>
      have hq' : q.length = (n + 1 + n) + 1 := by omega
      have e1 : (fun j => (coin p (shiftN (2 * j + c) q) : ℤ))
          = (fun j => TwoReadings.sum (fun i => bit (occ p i) * bit (occ (shiftN (2 * j + c) q) i))
              (cells (n + 1 + (n + 1)))) :=
        funext fun j => coin_cells _ p _ hp (by rw [length_shiftN, hq])
      rw [e1, sum_comm]
      apply sum_cells_congr
      intro i hi
      show TwoReadings.sum (fun j => bit (occ p i) * bit (occ (shiftN (2 * j + c) q) i)) (cells (n + 1))
        = bit (occ p i) * stride q (n + 1) (c + i)
      have e2 : (fun j => bit (occ (shiftN (2 * j + c) q) i)) = (fun j => bit (occ (shiftN (2 * j + (c + i)) q) 0)) :=
        funext fun j => by rw [occ_shiftN_cell q (n + 1 + n) hq' i (by omega) (2 * j + c), Nat.add_assoc]
      rw [sum_mul_left, e2]
      rfl

/-- the turns `c, c + 2, …` split over the even and the odd cells of `p` -/
theorem stride_split (n : ℕ) (p q : List Bool) (hp : p.length = n + n) (hq : q.length = n + n) (c : ℕ) :
    TwoReadings.sum (fun j => (coin p (shiftN (2 * j + c) q) : ℤ)) (cells n)
      = TwoReadings.sum (fun j => bit (occ p (2 * j)) * stride q n (c + 2 * j)) (cells n)
        + TwoReadings.sum (fun j => bit (occ p (2 * j + 1)) * stride q n (c + (2 * j + 1))) (cells n) :=
  (stride_cells n p q hp hq c).trans (sum_cells_split (fun i => bit (occ p i) * stride q n (c + i)) n)

/-- HALF A TURN. On a ring of `n + n` cells, the even relative turns `0, 2, …, 2n − 2` total
`E p × E q + O p × O q`, the odd ones `E p × O q + O p × E q`. -/
theorem half_turn (n : ℕ) (p q : List Bool) (hp : p.length = n + n) (hq : q.length = n + n) :
    TwoReadings.sum (fun j => (coin p (shiftN (2 * j) q) : ℤ)) (cells n)
      = evenOnes n p * evenOnes n q + oddOnes n p * oddOnes n q
    ∧ TwoReadings.sum (fun j => (coin p (shiftN (2 * j + 1) q) : ℤ)) (cells n)
      = evenOnes n p * oddOnes n q + oddOnes n p * evenOnes n q := by
  have a0 : TwoReadings.sum (fun j => bit (occ p (2 * j)) * stride q n (0 + 2 * j)) (cells n)
      = evenOnes n p * evenOnes n q := by
    rw [show (fun j => bit (occ p (2 * j)) * stride q n (0 + 2 * j))
        = (fun j => bit (occ p (2 * j)) * stride q n 0) from funext fun j => by rw [stride_even q n hq 0 j],
      sum_mul_right, ← stride_zero q n hq]
    rfl
  have a1 : TwoReadings.sum (fun j => bit (occ p (2 * j + 1)) * stride q n (0 + (2 * j + 1))) (cells n)
      = oddOnes n p * oddOnes n q := by
    rw [show (fun j => bit (occ p (2 * j + 1)) * stride q n (0 + (2 * j + 1)))
        = (fun j => bit (occ p (2 * j + 1)) * stride q n 1) from funext fun j => by
          rw [show 0 + (2 * j + 1) = 1 + 2 * j by omega, stride_even q n hq 1 j],
      sum_mul_right, ← stride_one q n hq]
    rfl
  have b0 : TwoReadings.sum (fun j => bit (occ p (2 * j)) * stride q n (1 + 2 * j)) (cells n)
      = evenOnes n p * oddOnes n q := by
    rw [show (fun j => bit (occ p (2 * j)) * stride q n (1 + 2 * j))
        = (fun j => bit (occ p (2 * j)) * stride q n 1) from funext fun j => by rw [stride_even q n hq 1 j],
      sum_mul_right, ← stride_one q n hq]
    rfl
  have b1 : TwoReadings.sum (fun j => bit (occ p (2 * j + 1)) * stride q n (1 + (2 * j + 1))) (cells n)
      = oddOnes n p * evenOnes n q := by
    rw [show (fun j => bit (occ p (2 * j + 1)) * stride q n (1 + (2 * j + 1)))
        = (fun j => bit (occ p (2 * j + 1)) * stride q n 0) from funext fun j => by
          rw [show 1 + (2 * j + 1) = 0 + 2 * (j + 1) by omega, stride_even q n hq 0 (j + 1)],
      sum_mul_right, ← stride_zero q n hq]
    rfl
  exact ⟨(stride_split n p q hp hq 0).trans (by rw [a0, a1]), (stride_split n p q hp hq 1).trans (by rw [b0, b1])⟩

/-! ## Reversing a ring of even length exchanges its even and odd cells -/

theorem occ_snoc2_lt (X : List Bool) (d c : Bool) (i : ℕ) (hi : i < X.length) :
    occ ((X ++ [d]) ++ [c]) i = occ X i := by
  rw [occ_append_lt (X ++ [d]) c i (by rw [List.length_append, List.length_singleton]; omega),
    occ_append_lt X d i hi]

theorem occ_snoc2_d (X : List Bool) (d c : Bool) : occ ((X ++ [d]) ++ [c]) X.length = d := by
  rw [occ_append_lt (X ++ [d]) c X.length (by rw [List.length_append, List.length_singleton]; omega),
    occ_append_len]

theorem occ_snoc2_c (X : List Bool) (d c : Bool) : occ ((X ++ [d]) ++ [c]) (X.length + 1) = c := by
  have e : (X ++ [d]).length = X.length + 1 := by rw [List.length_append, List.length_singleton]
  rw [← e, occ_append_len]

/-- REVERSAL EXCHANGES THE EVEN AND THE ODD CELLS of a record of even length `n + n` -/
theorem even_reverse : ∀ (n : ℕ) (p : List Bool), p.length = n + n →
    evenOnes n p.reverse = oddOnes n p ∧ oddOnes n p.reverse = evenOnes n p
  | 0, _, _ => ⟨rfl, rfl⟩
  | n + 1, [], h => by exfalso; rw [List.length_nil] at h; omega
  | n + 1, [_], h => by exfalso; rw [List.length_singleton] at h; omega
  | n + 1, c :: d :: rest, h => by
      have hr : rest.length = n + n := by rw [List.length_cons, List.length_cons] at h; omega
      have hX : rest.reverse.length = n + n := by rw [List.length_reverse, hr]
      obtain ⟨ih1, ih2⟩ := even_reverse n rest hr
      have rv : (c :: d :: rest).reverse = (rest.reverse ++ [d]) ++ [c] := by
        rw [List.reverse_cons, List.reverse_cons]
      have sE : TwoReadings.sum (fun j => bit (occ ((rest.reverse ++ [d]) ++ [c]) (2 * j))) (cells n)
          = evenOnes n rest.reverse :=
        sum_cells_congr n _ _ (fun j hj => by
          show bit (occ ((rest.reverse ++ [d]) ++ [c]) (2 * j)) = bit (occ rest.reverse (2 * j))
          rw [occ_snoc2_lt rest.reverse d c (2 * j) (by omega)])
      have sO : TwoReadings.sum (fun j => bit (occ ((rest.reverse ++ [d]) ++ [c]) (2 * j + 1))) (cells n)
          = oddOnes n rest.reverse :=
        sum_cells_congr n _ _ (fun j hj => by
          show bit (occ ((rest.reverse ++ [d]) ++ [c]) (2 * j + 1)) = bit (occ rest.reverse (2 * j + 1))
          rw [occ_snoc2_lt rest.reverse d c (2 * j + 1) (by omega)])
      have lastE : occ ((rest.reverse ++ [d]) ++ [c]) (2 * n) = d := by
        rw [show 2 * n = rest.reverse.length by omega, occ_snoc2_d]
      have lastO : occ ((rest.reverse ++ [d]) ++ [c]) (2 * n + 1) = c := by
        rw [show 2 * n = rest.reverse.length by omega, occ_snoc2_c]
      have frontO : oddOnes (n + 1) (c :: d :: rest) = bit d + oddOnes n rest := by
        show TwoReadings.sum (fun j => bit (occ (c :: d :: rest) (2 * j + 1))) (cells (n + 1)) = _
        rw [sum_cells_front]
        have e : (fun j => bit (occ (c :: d :: rest) (2 * Nat.succ j + 1)))
            = (fun j => bit (occ rest (2 * j + 1))) :=
          funext fun j => by rw [show 2 * Nat.succ j + 1 = (2 * j + 1) + 1 + 1 by omega]; rfl
        rw [e]
        rfl
      have frontE : evenOnes (n + 1) (c :: d :: rest) = bit c + evenOnes n rest := by
        show TwoReadings.sum (fun j => bit (occ (c :: d :: rest) (2 * j))) (cells (n + 1)) = _
        rw [sum_cells_front]
        have e : (fun j => bit (occ (c :: d :: rest) (2 * Nat.succ j)))
            = (fun j => bit (occ rest (2 * j))) :=
          funext fun j => by rw [show 2 * Nat.succ j = 2 * j + 1 + 1 by omega]; rfl
        rw [e]
        rfl
      refine ⟨?_, ?_⟩
      · rw [rv, frontO, ← ih1]
        show TwoReadings.sum (fun j => bit (occ ((rest.reverse ++ [d]) ++ [c]) (2 * j))) (cells (n + 1)) = _
        rw [sum_cells_last n (fun j => bit (occ ((rest.reverse ++ [d]) ++ [c]) (2 * j)))]
        show _ + bit (occ ((rest.reverse ++ [d]) ++ [c]) (2 * n)) = _
        rw [sE, lastE, add_comm]
      · rw [rv, frontE, ← ih2]
        show TwoReadings.sum (fun j => bit (occ ((rest.reverse ++ [d]) ++ [c]) (2 * j + 1))) (cells (n + 1)) = _
        rw [sum_cells_last n (fun j => bit (occ ((rest.reverse ++ [d]) ++ [c]) (2 * j + 1)))]
        show _ + bit (occ ((rest.reverse ++ [d]) ++ [c]) (2 * n + 1)) = _
        rw [sO, lastO, add_comm]

/-! ## The ring against its own reverse turns two cells a step -/

theorem reverse_unshift : ∀ r : List Bool, (unshift r).reverse = shift r.reverse
  | [] => rfl
  | a :: p => by
      show ((lastInit a p).1 :: (lastInit a p).2).reverse = shift (a :: p).reverse
      rw [← lastInit_append a p, List.reverse_append, List.reverse_cons]
      rfl

theorem reverse_unshiftN : ∀ (k : ℕ) (r : List Bool), (unshiftN k r).reverse = shiftN k r.reverse
  | 0, _ => rfl
  | k + 1, r => by
      show (unshift (unshiftN k r)).reverse = shift (shiftN k r.reverse)
      rw [reverse_unshift, reverse_unshiftN k r]

theorem shiftN_unshiftN : ∀ (k : ℕ) (r : List Bool), shiftN k (unshiftN k r) = r
  | 0, _ => rfl
  | k + 1, r => by
      show shiftN (k + 1) (unshift (unshiftN k r)) = r
      rw [shiftN_succ', shift_unshift, shiftN_unshiftN k r]

/-- `k` rotations of the ring against its own reverse are the ring against its reverse turned by
`2k` -/
theorem coin_unshiftN_rev (k : ℕ) (r : List Bool) :
    coin (unshiftN k r) (unshiftN k r).reverse = coin r (shiftN (2 * k) r.reverse) := by
  rw [reverse_unshiftN, ← coin_shiftN_both k (unshiftN k r) (shiftN k r.reverse)
      (by rw [length_unshiftN, length_shiftN, List.length_reverse]),
    shiftN_unshiftN, ← shiftN_add, Nat.two_mul]

/-- `k` rotations of one ring against a second ring are the first against the second turned by `k` -/
theorem coin_unshiftN_left (k : ℕ) (r r' : List Bool) (h : r.length = r'.length) :
    coin (unshiftN k r) r' = coin r (shiftN k r') := by
  rw [← coin_shiftN_both k (unshiftN k r) r' (by rw [length_unshiftN, h]), shiftN_unshiftN]

/-- the ring's mass is the window's count on the axis: on the restriction of a field `φ` to a
window `v` of distinct cells, read over any window `w` -/
theorem ring_flux (b : Fin 3) (φ : Field) (v : List (Fin 3 → ℤ)) (hv : v.Nodup) (w : List (Fin 3 → ℤ)) :
    (numOnes (ring (record (b, true) w (placed φ v)) (record (b, false) w (placed φ v))) : ℤ)
      = windowFlux b w (placed φ v) := by
  rw [ring_mass, Nat.cast_add, numOnes_record _ φ v hv, numOnes_record _ φ v hv, WalledWindow.flux_split]
  rfl

/-- THE RELATIVE TURN OF ONE WALLED WINDOW AFTER `k` STEPS IS `2k`. For the window's own placed
units (the restriction of a field `φ` to the window), twice the head-on pairs of the window after
`k` walled steps are the coincidences of its ring `R` with `R.reverse` turned by `2k`. -/
theorem walled_turn (b : Fin 3) (m : ℕ) (x : Fin 3 → ℤ) (φ : Field) (k : ℕ) :
    2 * TwoReadings.sum (fun y => fwd b y (wallStepN b (x b) (x b + m) k (placed φ (run b (m + 1) x)))
        * bwd b y (wallStepN b (x b) (x b + m) k (placed φ (run b (m + 1) x)))) (run b (m + 1) x)
      = (coin (ring (record (b, true) (run b (m + 1) x) (placed φ (run b (m + 1) x))) (record (b, false) (run b (m + 1) x) (placed φ (run b (m + 1) x))))
          (shiftN (2 * k) (ring (record (b, true) (run b (m + 1) x) (placed φ (run b (m + 1) x))) (record (b, false) (run b (m + 1) x) (placed φ (run b (m + 1) x)))).reverse) : ℤ) := by
  rw [head_on_after b m x φ k, coin_unshiftN_rev]

/-- THE HEAD-ON PAIRS OF ONE WALLED WINDOW REPEAT AFTER `m + 1` STEPS: the relative turn `2k` is
read modulo the ring's `(m + 1) + (m + 1)` cells. The state is the window's own placed units, the
restriction of a field `φ` to the window. -/
theorem walled_turn_period (b : Fin 3) (m : ℕ) (x : Fin 3 → ℤ) (φ : Field) (k : ℕ) :
    TwoReadings.sum (fun y => fwd b y (wallStepN b (x b) (x b + m) (k + (m + 1)) (placed φ (run b (m + 1) x)))
        * bwd b y (wallStepN b (x b) (x b + m) (k + (m + 1)) (placed φ (run b (m + 1) x)))) (run b (m + 1) x)
      = TwoReadings.sum (fun y => fwd b y (wallStepN b (x b) (x b + m) k (placed φ (run b (m + 1) x)))
        * bwd b y (wallStepN b (x b) (x b + m) k (placed φ (run b (m + 1) x)))) (run b (m + 1) x) := by
  have hl := (walled_ring b m x φ 0).2.1
  have key : ∀ r : List Bool, r.length = (m + 1) + (m + 1) →
      shiftN (2 * (k + (m + 1))) r.reverse = shiftN (2 * k) r.reverse := by
    intro r hr
    rw [show 2 * (k + (m + 1)) = 2 * k + r.reverse.length by rw [List.length_reverse, hr]; ring,
      shiftN_add, shiftN_length]
  have t := walled_turn b m x φ (k + (m + 1))
  rw [key _ hl, ← walled_turn b m x φ k] at t
  exact Int.eq_of_mul_eq_mul_left (by decide) t

/-- HALF A PERIOD OF ONE WALLED WINDOW. For the window's own placed units (the restriction of a
field `φ` to the window): over `m + 1` walled steps the window realises the even relative turns
`0, 2, …, 2m` of its ring `R` against `R.reverse`, each once; twice its head-on pairs, added over
those steps, are `E R × E R' + O R × O R'`, `R' = R.reverse`. -/
theorem walled_half_period (b : Fin 3) (m : ℕ) (x : Fin 3 → ℤ) (φ : Field) :
    TwoReadings.sum (fun k => 2 * TwoReadings.sum (fun y => fwd b y (wallStepN b (x b) (x b + m) k (placed φ (run b (m + 1) x)))
        * bwd b y (wallStepN b (x b) (x b + m) k (placed φ (run b (m + 1) x)))) (run b (m + 1) x)) (cells (m + 1))
      = evenOnes (m + 1) (ring (record (b, true) (run b (m + 1) x) (placed φ (run b (m + 1) x))) (record (b, false) (run b (m + 1) x) (placed φ (run b (m + 1) x))))
          * evenOnes (m + 1) (ring (record (b, true) (run b (m + 1) x) (placed φ (run b (m + 1) x))) (record (b, false) (run b (m + 1) x) (placed φ (run b (m + 1) x)))).reverse
        + oddOnes (m + 1) (ring (record (b, true) (run b (m + 1) x) (placed φ (run b (m + 1) x))) (record (b, false) (run b (m + 1) x) (placed φ (run b (m + 1) x))))
          * oddOnes (m + 1) (ring (record (b, true) (run b (m + 1) x) (placed φ (run b (m + 1) x))) (record (b, false) (run b (m + 1) x) (placed φ (run b (m + 1) x)))).reverse := by
  have hl := (walled_ring b m x φ 0).2.1
  rw [show (fun k => 2 * TwoReadings.sum (fun y => fwd b y (wallStepN b (x b) (x b + m) k (placed φ (run b (m + 1) x)))
        * bwd b y (wallStepN b (x b) (x b + m) k (placed φ (run b (m + 1) x)))) (run b (m + 1) x))
      = (fun k => (coin (ring (record (b, true) (run b (m + 1) x) (placed φ (run b (m + 1) x))) (record (b, false) (run b (m + 1) x) (placed φ (run b (m + 1) x))))
          (shiftN (2 * k) (ring (record (b, true) (run b (m + 1) x) (placed φ (run b (m + 1) x))) (record (b, false) (run b (m + 1) x) (placed φ (run b (m + 1) x)))).reverse) : ℤ))
      from funext (walled_turn b m x φ)]
  exact (half_turn (m + 1) _ _ hl (by rw [List.length_reverse, hl])).1

/-- the same, with the reversal exchanging the even and odd cells of the ring:
`Σ_{k ≤ m} 2 × (head-on pairs after k steps) = 2 × E R × O R` -/
theorem walled_half_period_EO (b : Fin 3) (m : ℕ) (x : Fin 3 → ℤ) (φ : Field) :
    TwoReadings.sum (fun k => 2 * TwoReadings.sum (fun y => fwd b y (wallStepN b (x b) (x b + m) k (placed φ (run b (m + 1) x)))
        * bwd b y (wallStepN b (x b) (x b + m) k (placed φ (run b (m + 1) x)))) (run b (m + 1) x)) (cells (m + 1))
      = 2 * (evenOnes (m + 1) (ring (record (b, true) (run b (m + 1) x) (placed φ (run b (m + 1) x))) (record (b, false) (run b (m + 1) x) (placed φ (run b (m + 1) x))))
          * oddOnes (m + 1) (ring (record (b, true) (run b (m + 1) x) (placed φ (run b (m + 1) x))) (record (b, false) (run b (m + 1) x) (placed φ (run b (m + 1) x))))) := by
  have hl := (walled_ring b m x φ 0).2.1
  obtain ⟨r1, r2⟩ := even_reverse (m + 1) _ hl
  rw [walled_half_period b m x φ, r1, r2]
  ring

/-- TWO WALLED WINDOWS: EVERY RELATIVE TURN IN ONE PERIOD. A walled window of `m + 1` cells on axis
`b`, its state the restriction of a field `φ` to it, turning `k` steps against the ring of a second
window of `m + 1` cells on axis `b'`, its state the restriction of a field `φ'` to it: over the
first ring's period `(m + 1) + (m + 1)`, every relative turn is realised once, and the
coincidences total the product of the two windows' counts on their axes. -/
theorem walled_two_windows (b b' : Fin 3) (m : ℕ) (x x' : Fin 3 → ℤ) (φ φ' : Field) :
    TwoReadings.sum (fun k => (coin (ring (record (b, true) (run b (m + 1) x) (wallStepN b (x b) (x b + m) k (placed φ (run b (m + 1) x))))
          (record (b, false) (run b (m + 1) x) (wallStepN b (x b) (x b + m) k (placed φ (run b (m + 1) x)))))
        (ring (record (b', true) (run b' (m + 1) x') (placed φ' (run b' (m + 1) x'))) (record (b', false) (run b' (m + 1) x') (placed φ' (run b' (m + 1) x')))) : ℤ))
        (cells ((m + 1) + (m + 1)))
      = windowFlux b (run b (m + 1) x) (placed φ (run b (m + 1) x)) * windowFlux b' (run b' (m + 1) x') (placed φ' (run b' (m + 1) x')) := by
  have hl := (walled_ring b m x φ 0).2.1
  have hl' : (ring (record (b', true) (run b' (m + 1) x') (placed φ' (run b' (m + 1) x'))) (record (b', false) (run b' (m + 1) x') (placed φ' (run b' (m + 1) x')))).length
      = (m + 1) + (m + 1) := by
    rw [ring, List.length_append, List.length_reverse, length_record, length_record, length_run]
  rw [show (fun k => (coin (ring (record (b, true) (run b (m + 1) x) (wallStepN b (x b) (x b + m) k (placed φ (run b (m + 1) x))))
          (record (b, false) (run b (m + 1) x) (wallStepN b (x b) (x b + m) k (placed φ (run b (m + 1) x)))))
        (ring (record (b', true) (run b' (m + 1) x') (placed φ' (run b' (m + 1) x'))) (record (b', false) (run b' (m + 1) x') (placed φ' (run b' (m + 1) x')))) : ℤ))
      = (fun k => (coin (ring (record (b, true) (run b (m + 1) x) (placed φ (run b (m + 1) x))) (record (b, false) (run b (m + 1) x) (placed φ (run b (m + 1) x))))
          (shiftN k (ring (record (b', true) (run b' (m + 1) x') (placed φ' (run b' (m + 1) x'))) (record (b', false) (run b' (m + 1) x') (placed φ' (run b' (m + 1) x'))))) : ℤ))
      from funext fun k => by
        rw [(walled_ring b m x φ k).1, coin_unshiftN_left k _ _ (hl.trans hl'.symm)],
    full_turn _ _ _ hl hl', ring_flux b φ _ (run_nodup b (m + 1) x),
    ring_flux b' φ' _ (run_nodup b' (m + 1) x')]

end FullTurn
end Physics
end InformationTheory
