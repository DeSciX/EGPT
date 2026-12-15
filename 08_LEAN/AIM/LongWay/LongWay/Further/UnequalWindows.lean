-- EGPT — Electronic Graph Paper Theory
-- Copyright (C) 2026 Essam Abadir
-- Licensed under the DeSciX Community Source Code License (DCSL) v1.0.
-- See LICENSE and DeSciX_Community_License_v1.pdf in the repository root.
-- Provided WITHOUT ANY WARRANTY. See the DCSL for details.

module

public import LongWay.Further.FullTurn
public import LongWay.Further.Partition

/-!
# Two records of unequal lengths: refine to the common space, then count

Two records of lengths `a` and `b` (two rings, two windows) are laid on a common space of
`a × b` cells, each repeated end to end (`Partition.rep b p`, `Partition.rep a q`): the entropy proof's step for
unequal parts, refined to equal units. Nothing is divided: the area `a × b` stands on both sides.

* (K4a) `numOnes_rep` (with `Partition.rep`, `Partition.length_rep`); `shift_rep`, `shiftN_rep`: a turn of the repeated
  record is the repetition of the turned record (for every number of repetitions), so the
  repeated record's reading has period `length p`; `unshift_rep`, `unshiftN_rep` likewise.
* (K4b) `unequal_turn`: `Σ_{k < a·b} coin (rep b p) (shiftN k (rep a q)) = (b·m)·(a·n)`
  (`FullTurn.full_turn` as it stands); `unequal_turn_rep`: the same with the turn inside the
  repetition; `unequal_arrangement`: one arrangement with the carry,
  `(a·b) × coin (rep b p) (rep a q) = (b·m)(a·n) + cov` (`InverseSquare.one_arrangement`).
* (K4c) THE CUT FORM IS ALREADY UNEQUAL: `TwoReadings.cov_append`, `OneArrangement.window_cut` and
  `OneArrangement.window_cut_coin` are stated for parts of ANY two lengths `p₁.length`,
  `p₂.length` (the weights appear in the identity); nothing new is needed.
* (K4d) `unequal_rings`: rings of lengths `A₁`, `A₂`, the first turned `k` steps the other way
  (`unshiftN k`), repeated to the common length: over `k < A₁·A₂` the total is
  `(A₂·M₁)(A₁·M₂)`; `walled_unequal_windows`: two walled windows of `m + 1` and `m' + 1` cells,
  each its state the restriction of a field to it, the first stepping `k` walled steps
  (`WalledWindow.walled_ring`): the head-on total over the
  common period is the product of the two window counts times the two repetition numbers.

No statement here uses `Classical.choice`.
-/

@[expose] public section

namespace InformationTheory
namespace Physics
namespace UnequalWindows

open Records ThermalTick TwoReadings InverseSquare
open Partition (rep length_rep rep_nil rep_snoc)

/-! ## (K4a) Repetition -/

theorem numOnes_rep : ∀ (r : ℕ) (p : List Bool), numOnes (rep r p) = r * numOnes p
  | 0, _ => (Nat.zero_mul _).symm
  | r + 1, p => by
      show numOnes (p ++ rep r p) = (r + 1) * numOnes p
      rw [numOnes_append, numOnes_rep r p, Nat.succ_mul, Nat.add_comm]

/-- (K4a) one turn of the repeated record is the repetition of the turned record -/
theorem shift_rep (r : ℕ) : ∀ p : List Bool, shift (rep r p) = rep r (shift p)
  | [] => by show shift (rep r []) = rep r []; rw [rep_nil]; rfl
  | a :: q => by
      cases r with
      | zero => rfl
      | succ r =>
          show (q ++ rep r (a :: q)) ++ [a] = (q ++ [a]) ++ rep r (q ++ [a])
          rw [List.append_assoc, rep_snoc, List.append_assoc]
          rfl

/-- (K4a) `k` turns of the repeated record are the repetition of the record turned `k` times -/
theorem shiftN_rep (r : ℕ) : ∀ (k : ℕ) (p : List Bool), shiftN k (rep r p) = rep r (shiftN k p)
  | 0, _ => rfl
  | k + 1, p => by
      show shift (shiftN k (rep r p)) = rep r (shift (shiftN k p))
      rw [shiftN_rep r k p, shift_rep]

theorem unshift_rep (r : ℕ) (p : List Bool) : unshift (rep r p) = rep r (unshift p) := by
  have h := congrArg unshift (shift_rep r (unshift p))
  rw [shift_unshift, unshift_shift] at h
  exact h.symm

theorem unshiftN_rep (r : ℕ) : ∀ (k : ℕ) (p : List Bool),
    ClosedWindow.unshiftN k (rep r p) = rep r (ClosedWindow.unshiftN k p)
  | 0, _ => rfl
  | k + 1, p => by
      show unshift (ClosedWindow.unshiftN k (rep r p)) = rep r (unshift (ClosedWindow.unshiftN k p))
      rw [unshiftN_rep r k p, unshift_rep]

/-! ## (K4b) The law for unequal lengths -/

/-- (K4b) THE LAW FOR UNEQUAL LENGTHS. For `p` of length `a` and `q` of length `b`, each repeated
to the common length `a × b`: over every turn `k < a × b`, the coincidences total
`(b × numOnes p) × (a × numOnes q)`. -/
theorem unequal_turn (a b : ℕ) (p q : List Bool) (hp : p.length = a) (hq : q.length = b) :
    TwoReadings.sum (fun k => (coin (rep b p) (shiftN k (rep a q)) : ℤ)) (cells (a * b))
      = ((b : ℤ) * numOnes p) * ((a : ℤ) * numOnes q) := by
  rw [FullTurn.full_turn (a * b) (rep b p) (rep a q) (by rw [length_rep, hp, Nat.mul_comm])
    (by rw [length_rep, hq]), numOnes_rep, numOnes_rep, Nat.cast_mul, Nat.cast_mul]

/-- (K4b) the same with the turn inside the repetition: the repeated record turned is the turned
record repeated -/
theorem unequal_turn_rep (a b : ℕ) (p q : List Bool) (hp : p.length = a) (hq : q.length = b) :
    TwoReadings.sum (fun k => (coin (rep b p) (rep a (shiftN k q)) : ℤ)) (cells (a * b))
      = ((b : ℤ) * numOnes p) * ((a : ℤ) * numOnes q) := by
  rw [← unequal_turn a b p q hp hq]
  refine TwoReadings.sum_ext (fun k => ?_) _
  rw [shiftN_rep]

/-- (K4b) ONE ARRANGEMENT OF UNEQUAL LENGTHS, WITH THE CARRY:
`(a × b) × coin (rep b p) (rep a q) = (b × m)(a × n) + cov`, the covariance over the common
cells carried exactly. -/
theorem unequal_arrangement (a b : ℕ) (p q : List Bool) (hp : p.length = a) (hq : q.length = b) :
    ((a * b : ℕ) : ℤ) * coin (rep b p) (rep a q)
      = ((b : ℤ) * numOnes p) * ((a : ℤ) * numOnes q)
        + cov (fun x : Bool × Bool => bit x.1) (fun x => bit x.2) (List.zip (rep b p) (rep a q)) := by
  have o := one_arrangement (rep b p) (rep a q)
    (by rw [length_rep, length_rep, hp, hq, Nat.mul_comm])
  rw [length_rep, hp, Nat.mul_comm b a, numOnes_rep, numOnes_rep, Nat.cast_mul, Nat.cast_mul] at o
  exact o

/-! ## (K4d) Two rings, two walled windows, of unequal lengths -/

/-- (K4d) TWO RINGS OF UNEQUAL LENGTH. The first turned `k` steps the other way (`unshiftN k`),
both repeated to the common length `A₁ × A₂`: over `k < A₁ × A₂` the coincidences total
`(A₂ × M₁) × (A₁ × M₂)`. -/
theorem unequal_rings (A₁ A₂ : ℕ) (r₁ r₂ : List Bool) (h₁ : r₁.length = A₁) (h₂ : r₂.length = A₂) :
    TwoReadings.sum (fun k => (coin (rep A₂ (ClosedWindow.unshiftN k r₁)) (rep A₁ r₂) : ℤ))
        (cells (A₁ * A₂))
      = ((A₂ : ℤ) * numOnes r₁) * ((A₁ : ℤ) * numOnes r₂) := by
  have hl : (rep A₂ r₁).length = (rep A₁ r₂).length := by
    rw [length_rep, length_rep, h₁, h₂, Nat.mul_comm]
  have ft := FullTurn.full_turn (A₁ * A₂) (rep A₂ r₁) (rep A₁ r₂) (by rw [length_rep, h₁, Nat.mul_comm])
    (by rw [length_rep, h₂])
  rw [numOnes_rep, numOnes_rep, Nat.cast_mul, Nat.cast_mul] at ft
  rw [← ft]
  refine TwoReadings.sum_ext (fun k => ?_) _
  rw [← unshiftN_rep, FullTurn.coin_unshiftN_left k _ _ hl]

open ClosedWindow Window WalledWindow LatticeEquation LocalBalance Stress FieldLevel in
/-- (K4d) TWO WALLED WINDOWS OF UNEQUAL LENGTH. Window 1 of `m + 1` cells on axis `b` (ring of
`A₁ = (m+1)+(m+1)` cells), its state the restriction of a field `φ` to it, stepping `k` walled
steps; window 2 of `m' + 1` cells on axis `b'` (ring of `A₂ = (m'+1)+(m'+1)` cells), its state the
restriction of a field `φ'` to it: the rings repeated to the common length, over the common period
`k < A₁ × A₂`, the head-on total is `(A₂ × count₁) × (A₁ × count₂)`. -/
theorem walled_unequal_windows (b b' : Fin 3) (m m' : ℕ) (x x' : Fin 3 → ℤ) (φ φ' : Field) :
    TwoReadings.sum (fun k => (coin
        (rep ((m' + 1) + (m' + 1)) (ring (record (b, true) (run b (m + 1) x) (wallStepN b (x b) (x b + m) k (placed φ (run b (m + 1) x))))
          (record (b, false) (run b (m + 1) x) (wallStepN b (x b) (x b + m) k (placed φ (run b (m + 1) x))))))
        (rep ((m + 1) + (m + 1)) (ring (record (b', true) (run b' (m' + 1) x') (placed φ' (run b' (m' + 1) x')))
          (record (b', false) (run b' (m' + 1) x') (placed φ' (run b' (m' + 1) x'))))) : ℤ))
        (cells (((m + 1) + (m + 1)) * ((m' + 1) + (m' + 1))))
      = (((m' + 1) + (m' + 1) : ℕ) : ℤ) * windowFlux b (run b (m + 1) x) (placed φ (run b (m + 1) x))
        * ((((m + 1) + (m + 1) : ℕ) : ℤ) * windowFlux b' (run b' (m' + 1) x') (placed φ' (run b' (m' + 1) x'))) := by
  obtain ⟨_, hl, hn⟩ := walled_ring b m x φ 0
  have hl' : (ring (record (b', true) (run b' (m' + 1) x') (placed φ' (run b' (m' + 1) x')))
      (record (b', false) (run b' (m' + 1) x') (placed φ' (run b' (m' + 1) x')))).length = (m' + 1) + (m' + 1) := by
    rw [ring, List.length_append, List.length_reverse, length_record, length_record, length_run]
  have u := unequal_rings _ _ _ _ hl hl'
  rw [hn, FullTurn.ring_flux b' φ' _ (run_nodup b' (m' + 1) x')] at u
  rw [← u]
  refine TwoReadings.sum_ext (fun k => ?_) _
  rw [(walled_ring b m x φ k).1]

end UnequalWindows
end Physics
end InformationTheory
