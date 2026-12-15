-- EGPT — Electronic Graph Paper Theory
-- Copyright (C) 2026 Essam Abadir
-- Licensed under the DeSciX Community Source Code License (DCSL) v1.0.
-- See LICENSE and DeSciX_Community_License_v1.pdf in the repository root.
-- Provided WITHOUT ANY WARRANTY. See the DCSL for details.

module

public import LongWay.Further.RideCost
public import LongWay.Further.FullTurn

/-!
# The rotation of the grid, and the full turn of a closed window

THE RULE OF THIS FILE (as in `OneBudget` and `RideCost`). The only data of a statement are the
budget (`N`, a closed window's state) and what is computed from it.

THE ROTATION. A ticket `n = k × f` is one budget; `k` masses of `f` and `f` masses of `k` are two
partitions of it, and a price depends on the budget alone. Over the whole cavity (labels `1..N`)
the pair `(f, k)` is in the population exactly when `(k, f)` is, so a double sum over the pairs is
unchanged when the two readings are exchanged (`rotation`); for a cost that adds on products, the
modes' reading summed twice is the tickets' reading (`half`, by `rotation` and
`RideCost.regroup_cost`).

THE FULL TURN. Over the `n + n` steps of one turn of a closed window's ring the forward counts
total `n × (the mass)` (`turn_forward`), and the back counts likewise (`turn_back`), by
`FullTurn.full_turn` read against the path of `n` trues then `n` falses, which is the form of the
source's own symmetric path (`CanonicalIIDParticleSource.toCanonical` in `Basic.lean`).

No clock: nothing here is defined by recursion on a tick. No limit, no real number, no division.
No statement uses `Classical.choice`.

## Main statements
* `GridRotation.rotation`, `half`.
* `GridRotation.turn_forward`, `turn_back`.
-/

@[expose] public section

namespace InformationTheory
namespace Physics
namespace GridRotation

open TwoReadings (sum sum_add sum_map sum_comm sum_congr_mem sum_ext sum_filter_cons)
open OneBudget (posRides posRides_range)
open RideCost (rides_length one_mode waysC waysC_eq waysC_record busLabels busLabels_pos
  pow_dvd_record coprime_of_ne regroup_cost whole_pos posRides_pos)
open Station (map_getD_range)

/-! ## The rotation of the grid -/

section Rotation
variable {M : Type} [AddCommMonoid M]

/-- a sum over the members of a filter is the sum of the reading kept where the filter holds -/
theorem sum_filter_cond {α : Type} (E : α → M) (p : α → Bool) : ∀ L : List α,
    sum E (L.filter p) = sum (fun x => cond (p x) (E x) 0) L
  | [] => rfl
  | x :: L => by
      rw [sum_filter_cons, sum_filter_cond E p L]
      rfl

/-- THE ROTATION OF THE GRID: over the whole cavity (labels `1..N`), the pair `(f, k)` is a
(mode, ride) pair exactly when `(k, f)` is, so exchanging the two readings of a pair leaves the
double sum unchanged. The tick `n = k × f` is one budget; `k` masses of `f` and `f` masses of `k`
are two partitions of it, and a price depends on the budget alone -/
theorem rotation (N : ℕ) (F : ℕ → ℕ → M) :
    sum (fun f => sum (fun k => F f k) (posRides f N)) ((List.range N).map Nat.succ)
      = sum (fun f => sum (fun k => F k f) (posRides f N)) ((List.range N).map Nat.succ) := by
  have h : ∀ G : ℕ → ℕ → M,
      sum (fun f => sum (fun k => G f k) (posRides f N)) ((List.range N).map Nat.succ)
        = sum (fun f => sum (fun k => cond (Nat.ble (k * f) N) (G f k) 0)
            ((List.range N).map Nat.succ)) ((List.range N).map Nat.succ) :=
    fun G => sum_ext (fun f => sum_filter_cond (G f) (fun k => Nat.ble (k * f) N) _) _
  calc sum (fun f => sum (fun k => F f k) (posRides f N)) ((List.range N).map Nat.succ)
      = sum (fun f => sum (fun k => cond (Nat.ble (k * f) N) (F f k) 0)
          ((List.range N).map Nat.succ)) ((List.range N).map Nat.succ) := h F
    _ = sum (fun k => sum (fun f => cond (Nat.ble (k * f) N) (F f k) 0)
          ((List.range N).map Nat.succ)) ((List.range N).map Nat.succ) :=
        sum_comm (fun f k => cond (Nat.ble (k * f) N) (F f k) 0) _ _
    _ = sum (fun f => sum (fun k => cond (Nat.ble (k * f) N) (F k f) 0)
          ((List.range N).map Nat.succ)) ((List.range N).map Nat.succ) :=
        sum_ext (fun a => sum_ext (fun b => by
          show cond (Nat.ble (a * b) N) (F b a) 0 = cond (Nat.ble (b * a) N) (F b a) 0
          rw [Nat.mul_comm]) _) _
    _ = sum (fun f => sum (fun k => F k f) (posRides f N)) ((List.range N).map Nat.succ) :=
        (h (fun f k => F k f)).symm

/-- THE HALF, nothing divided: for a cost `c` that adds on products, the modes' reading summed
over the whole cavity's pairs, twice, is the tickets' reading `Σ_{n=1..N} waysC • c n`; by
`rotation` and `RideCost.regroup_cost` -/
theorem half (N : ℕ) (c : ℕ → M) (hc : ∀ a b, 0 < a → 0 < b → c (a * b) = c a + c b) :
    sum (fun f => sum (fun _ => c f) (posRides f N)) ((List.range N).map Nat.succ)
        + sum (fun f => sum (fun _ => c f) (posRides f N)) ((List.range N).map Nat.succ)
      = sum (fun n => waysC ((List.range N).map Nat.succ) n • c n) ((List.range N).map Nat.succ) := by
  have hrot := rotation N (fun f _ => c f)
  have hreg := regroup_cost ((List.range N).map Nat.succ) (whole_pos N) N c
  rw [← sum_map (fun f => sum (fun k => c (k * f)) (posRides f N))
    (fun i => ((List.range N).map Nat.succ).getD i 0)
    (List.range ((List.range N).map Nat.succ).length), map_getD_range] at hreg
  refine (congrArg (fun x => sum (fun f => sum (fun _ => c f) (posRides f N))
    ((List.range N).map Nat.succ) + x) hrot).trans (Eq.trans ?_ hreg)
  refine (sum_add (fun f => sum (fun _ => c f) (posRides f N))
    (fun f => sum (fun k => c k) (posRides f N)) _).symm.trans
    (sum_congr_mem _ _ _ (fun f hf => ?_))
  refine (sum_add (fun _ => c f) (fun k => c k) (posRides f N)).symm.trans
    (sum_congr_mem _ _ _ (fun k hk => ?_))
  show c f + c k = c (k * f)
  rw [hc k f (posRides_pos hk) (whole_pos N f hf), add_comm]

end Rotation

/-! ## The full turn of a closed window -/

section Turn
open InverseSquare (coin cells shiftN)
open ClosedWindow (ring stepN unshiftN stepN_is_unshiftN ring_mass)
open FullTurn (full_turn coin_unshiftN_left)
open WindowLaw (coin_append)
open Records (numOnes_true numOnes_false numOnes_append numOnes_reverse)

theorem coin_all (a : List Bool) : ∀ n, a.length = n → coin a (List.replicate n true) = numOnes a := by
  induction a with
  | nil => intro n h; subst h; rfl
  | cons x a ih =>
      intro n h
      subst h
      show cond (x && true) 1 0 + coin a (List.replicate a.length true) = numOnes (x :: a)
      rw [ih a.length rfl, Bool.and_true]
      cases x
      · rw [numOnes_false]; exact Nat.zero_add _
      · rw [numOnes_true]; exact Nat.add_comm 1 _

theorem coin_none (a : List Bool) : ∀ n, a.length = n → coin a (List.replicate n false) = 0 := by
  induction a with
  | nil => intro n h; subst h; rfl
  | cons x a ih =>
      intro n h
      subst h
      show cond (x && false) 1 0 + coin a (List.replicate a.length false) = 0
      rw [ih a.length rfl, Bool.and_false]
      rfl

theorem numOnes_replicate_true : ∀ n, numOnes (List.replicate n true) = n
  | 0 => rfl
  | n + 1 => by rw [List.replicate_succ, numOnes_true, numOnes_replicate_true n]

theorem numOnes_replicate_false : ∀ n, numOnes (List.replicate n false) = 0
  | 0 => rfl
  | n + 1 => by rw [List.replicate_succ, numOnes_false, numOnes_replicate_false n]

/-- the ring after `k` steps read against an indicator `ind` of `n + n` cells, turned once more:
the full turn of `full_turn`, the indicator in the place of the second record -/
theorem turn_against (n : ℕ) (fw bk ind : List Bool) (hf : fw.length = n) (hb : bk.length = n)
    (hi : ind.length = n + n) :
    TwoReadings.sum (fun k => (coin (unshiftN k (ring fw bk)) ind : ℤ)) (cells (n + n))
      = ((numOnes fw + numOnes bk : ℕ) : ℤ) * numOnes ind := by
  have hr : (ring fw bk).length = n + n := by
    rw [ring, List.length_append, List.length_reverse, hf, hb]
  rw [← ring_mass, ← full_turn (n + n) (ring fw bk) ind hr hi]
  exact sum_ext (fun k => by
    show (coin (unshiftN k (ring fw bk)) ind : ℤ) = (coin (ring fw bk) (shiftN k ind) : ℤ)
    rw [coin_unshiftN_left k (ring fw bk) ind (hr.trans hi.symm)]) _

/-- THE FULL TURN, FORWARD: for a closed window of `n` cells in the state `(fw, bk)`, over the
`n + n` steps of one turn of its ring the forward counts total `n × (numOnes fw + numOnes bk)`:
every unit is forward for exactly half of the turn. By `FullTurn.full_turn` with the first-half
indicator of the ring, and `ClosedWindow.stepN_is_unshiftN` -/
theorem turn_forward (n : ℕ) (fw bk : List Bool) (hf : fw.length = n) (hb : bk.length = n) :
    TwoReadings.sum (fun k => (numOnes (stepN k (fw, bk)).1 : ℤ)) (cells (n + n))
      = (n : ℤ) * ((numOnes fw : ℤ) + numOnes bk) := by
  have key : ∀ k, numOnes (stepN k (fw, bk)).1
      = coin (unshiftN k (ring fw bk)) (List.replicate n true ++ List.replicate n false) := by
    intro k
    obtain ⟨e, h1, h2⟩ := stepN_is_unshiftN fw bk (hf.trans hb.symm) k
    rw [← e, ring, coin_append (stepN k (fw, bk)).1 (List.replicate n true)
        (stepN k (fw, bk)).2.reverse (List.replicate n false)
        (by rw [List.length_replicate]; exact h1.trans hf),
      coin_all _ n (h1.trans hf), coin_none _ n (by rw [List.length_reverse]; exact h2.trans hb)]
    rfl
  have hi : (List.replicate n true ++ List.replicate n false).length = n + n := by
    rw [List.length_append, List.length_replicate, List.length_replicate]
  rw [show TwoReadings.sum (fun k => (numOnes (stepN k (fw, bk)).1 : ℤ)) (cells (n + n))
      = TwoReadings.sum (fun k => (coin (unshiftN k (ring fw bk))
          (List.replicate n true ++ List.replicate n false) : ℤ)) (cells (n + n))
      from sum_ext (fun k => by rw [key k]) _, turn_against n fw bk _ hf hb hi,
    numOnes_append, numOnes_replicate_true, numOnes_replicate_false, Nat.add_zero, Nat.cast_add,
    mul_comm]

/-- THE FULL TURN, BACK: over the same `n + n` steps the back counts total
`n × (numOnes fw + numOnes bk)`, by the second-half indicator of the ring -/
theorem turn_back (n : ℕ) (fw bk : List Bool) (hf : fw.length = n) (hb : bk.length = n) :
    TwoReadings.sum (fun k => (numOnes (stepN k (fw, bk)).2 : ℤ)) (cells (n + n))
      = (n : ℤ) * ((numOnes fw : ℤ) + numOnes bk) := by
  have key : ∀ k, numOnes (stepN k (fw, bk)).2
      = coin (unshiftN k (ring fw bk)) (List.replicate n false ++ List.replicate n true) := by
    intro k
    obtain ⟨e, h1, h2⟩ := stepN_is_unshiftN fw bk (hf.trans hb.symm) k
    rw [← e, ring, coin_append (stepN k (fw, bk)).1 (List.replicate n false)
        (stepN k (fw, bk)).2.reverse (List.replicate n true)
        (by rw [List.length_replicate]; exact h1.trans hf),
      coin_none _ n (h1.trans hf), coin_all _ n (by rw [List.length_reverse]; exact h2.trans hb),
      numOnes_reverse, Nat.zero_add]
  have hi : (List.replicate n false ++ List.replicate n true).length = n + n := by
    rw [List.length_append, List.length_replicate, List.length_replicate]
  rw [show TwoReadings.sum (fun k => (numOnes (stepN k (fw, bk)).2 : ℤ)) (cells (n + n))
      = TwoReadings.sum (fun k => (coin (unshiftN k (ring fw bk))
          (List.replicate n false ++ List.replicate n true) : ℤ)) (cells (n + n))
      from sum_ext (fun k => by rw [key k]) _, turn_against n fw bk _ hf hb hi,
    numOnes_append, numOnes_replicate_true, numOnes_replicate_false, Nat.zero_add, Nat.cast_add,
    mul_comm]

end Turn

end GridRotation
end Physics
end InformationTheory
