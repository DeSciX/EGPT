-- EGPT — Electronic Graph Paper Theory
-- Copyright (C) 2026 Essam Abadir
-- Licensed under the DeSciX Community Source Code License (DCSL) v1.0.
-- See LICENSE and DeSciX_Community_License_v1.pdf in the repository root.
-- Provided WITHOUT ANY WARRANTY. See the DCSL for details.

module

public import LongWay.RH.Conservation
public import LongWay.RH.LogRatio
public import Mathlib.Data.List.Range

/-!
# The board's covariance, for every cost that adds on products

A cost `c` on the positive whole numbers that adds on products (`c (a * b) = c a + c b`, the
property of an entropy function on independent events) reads a `LogRatio` as `c up − c down`.
On the board of `t` levels, box `k` weighs `C(t,k)` of the `2^t` units; its quantum's
information is `c (C(t,k))`, its mode's information is what is left of the budget's.
No statement here uses `Classical.choice`.

## Main statements
* `LogRatio.read_same` — the same number has the same reading.
* `LogRatio.read_mode` — the mode's information is the budget's less the quantum's.
* `Conservation.board_covariance_is_minus_variance` — on the board, for every such cost,
  `N² × covariance(quanta, modes) = − N² × variance(quanta)`.
* `Conservation.read_board_budget` — the budget's information is `t` times one flip's.
-/

@[expose] public section

namespace InformationTheory
namespace LogRatio

variable {R : Type} [CommRing R]

/-- the reading of a ratio under a cost `c` on the positive whole numbers: `c up − c down` -/
def read (c : PNat → R) (r : LogRatio) : R := c r.up.src - c r.down.src

theorem log_src (n : PNat) : (log n).src = n := by
  have h : logEquivPNat (logEquivPNat.symm n) = n := logEquivPNat.apply_symm_apply n
  exact h

/-- a cost that adds on products reads 1 as nothing -/
theorem cost_one (c : PNat → R) (hc : ∀ a b, c (a * b) = c a + c b) : c 1 = 0 := by
  have h := hc 1 1
  rw [mul_one] at h
  have h2 : c 1 + 0 = c 1 + c 1 := by rw [add_zero]; exact h
  exact (add_left_cancel h2).symm

theorem read_add (c : PNat → R) (hc : ∀ a b, c (a * b) = c a + c b) (a b : LogRatio) :
    read c (add a b) = read c a + read c b := by
  simp only [read, add_up, add_down, hc]; ring

theorem read_neg (c : PNat → R) (a : LogRatio) : read c (neg a) = - read c a := by
  simp only [read, neg]; ring

/-- the same number has the same reading -/
theorem read_same (c : PNat → R) (hc : ∀ a b, c (a * b) = c a + c b) {a b : LogRatio}
    (h : Same a b) : read c a = read c b := by
  have h2 : c (a.up.src * b.down.src) = c (b.up.src * a.down.src) := congrArg c h
  rw [hc, hc] at h2
  simp only [read]
  have : c a.up.src - c a.down.src - (c b.up.src - c b.down.src)
      = (c a.up.src + c b.down.src) - (c b.up.src + c a.down.src) := by ring
  rw [← sub_eq_zero, this, h2, sub_self]

theorem read_quantum (c : PNat → R) (hc : ∀ a b, c (a * b) = c a + c b) (Q : PNat) :
    read c (quantum Q) = c Q := by
  simp only [read, quantum, ofLog, log_src, cost_one c hc, sub_zero]

theorem read_budget (c : PNat → R) (hc : ∀ a b, c (a * b) = c a + c b) (B : PNat) :
    read c (budget B) = c B := read_quantum c hc B

/-- the mode's information is what is left of the budget's -/
theorem read_mode (c : PNat → R) (hc : ∀ a b, c (a * b) = c a + c b) (B Q : PNat) :
    read c (mode B Q) = read c (budget B) - read c (quantum Q) := by
  have h := read_same c hc (unit_conservation B Q)
  rw [read_add c hc] at h
  rw [← h]; ring

end LogRatio

namespace Conservation
open LogRatio

variable {R : Type} [CommRing R]

/-- the board of `t` levels under a cost `c`: box `k` weighs `C(t,k)` units, and its quantum's
information is the cost of `C(t,k)` -/
def board (c : PNat → R) (t : ℕ) : List (R × R) :=
  (List.finRange (t + 1)).map fun (k : Fin (t + 1)) =>
    ((Nat.choose t k.1 : R), LogRatio.read c (quantum (boxUnits t k.1 (Nat.le_of_lt_succ k.2))))

/-- ON THE BOARD, FOR EVERY COST THAT ADDS ON PRODUCTS: `N² × covariance(quanta, modes)
= − N² × variance(quanta)`, the budget's information being the cost of `2^t`. -/
theorem board_covariance_is_minus_variance (c : PNat → R) (t : ℕ) :
    units (board c t) * quantaModes (LogRatio.read c (budget (boardUnits t))) (board c t)
        - quanta (board c t) * modes (LogRatio.read c (budget (boardUnits t))) (board c t)
      = -(units (board c t) * quantaSq (board c t) - quanta (board c t) * quanta (board c t)) :=
  covariance_is_minus_variance _ _

/-- the budget's information is `t` times one flip's -/
theorem read_board_budget (c : PNat → R) (hc : ∀ a b, c (a * b) = c a + c b) :
    ∀ t : ℕ, LogRatio.read c (budget (boardUnits t)) = (t : R) * c 2
  | 0 => by
      rw [read_budget c hc]
      have : boardUnits 0 = 1 := rfl
      rw [this, cost_one c hc]; simp
  | t + 1 => by
      have ih := read_board_budget c hc t
      rw [read_budget c hc] at ih ⊢
      have : boardUnits (t + 1) = boardUnits t * 2 :=
        PNat.eq (show 2 ^ (t + 1) = 2 ^ t * 2 from pow_succ 2 t)
      rw [this, hc, ih]; push_cast; ring

end Conservation
end InformationTheory
