-- EGPT — Electronic Graph Paper Theory
-- Copyright (C) 2026 Essam Abadir
-- Licensed under the DeSciX Community Source Code License (DCSL) v1.0.
-- See LICENSE and DeSciX_Community_License_v1.pdf in the repository root.
-- Provided WITHOUT ANY WARRANTY. See the DCSL for details.

module

public import LongWay.Further.Partition
public import LongWay.Common.TwoStages
public import LongWay.Emc2.MassShell

/-!
# The tick and the board read the general partition laws

`Further/Partition.lean` states, for any population with two readings in any commutative ring,
what conditional additivity gives at any partition and down to one unit. Here two results read it.
The inverse square reads it in its own module: `Physics.OneArrangement.cov_eq_between` and
`down_to_one` are stated with `Partition.between`, and `OneArrangement` uses `Partition`'s
`cov_const_left` and `cov_halves`; `Physics.UnequalWindows` uses `Partition.rep`.

## Main statements
* (I2) THE TICK. `Inherit.within_is_var`: `within t = Σ_a var (comp a) t`;
  `within_eq_between`: for `2^s` hops, the rest mass is one square per join per axis;
  `within_zero_of_even`: equal drift in the halves at every join on every axis gives
  `within = 0`. The join law `within (t ++ u)` is `MassShell.within_append`.
* (I3) THE BOARD. `Inherit.board_cut`: at any cut, the modes `B − g` against the quanta `g`,
  the join's term minus a square; `board_down_to_one`: for `2^t` units,
  `cov (B − g) g L = − between t g g L`; `between_board`: the same, join by join;
  `budget_units`: the instance on the units of a budget, `TwoStages.allAddr t`.

No statement here uses `Classical.choice`.
-/

@[expose] public section

namespace InformationTheory
namespace Inherit

open TwoReadings

/-! ## (I2) The tick -/

section Tick
open Physics.MassShell

/-- the spread on axis `a` is the variance of the axis reading -/
theorem spread_is_var (a : Fin 3) (t : List Hop) : spread a t = var (comp a) t := by
  rw [var_eq_board]; rfl

/-- (I2) the rest mass of a tick is the variance of the hop, added over the three axes -/
theorem within_is_var (t : List Hop) :
    within t = var (comp 0) t + var (comp 1) t + var (comp 2) t := by
  show spread 0 t + spread 1 t + spread 2 t = _
  rw [spread_is_var, spread_is_var, spread_is_var]

/-- (I2 ii) for a tick of `2^s` hops, the rest mass is one square per join per axis -/
theorem within_eq_between (s : ℕ) (t : List Hop) (h : t.length = 2 ^ s) :
    within t = Partition.between s (comp 0) (comp 0) t + Partition.between s (comp 1) (comp 1) t
      + Partition.between s (comp 2) (comp 2) t := by
  rw [within_is_var, Partition.var_eq_between (comp 0) s t h,
    Partition.var_eq_between (comp 1) s t h, Partition.var_eq_between (comp 2) s t h]

/-- (I2 iii) a tick of `2^s` hops whose two halves have equal drift at every join, on every
axis, has no rest mass -/
theorem within_zero_of_even (s : ℕ) (t : List Hop) (h : t.length = 2 ^ s)
    (e0 : ∀ d ∈ Partition.halfGaps s (comp 0) t, d = 0)
    (e1 : ∀ d ∈ Partition.halfGaps s (comp 1) t, d = 0)
    (e2 : ∀ d ∈ Partition.halfGaps s (comp 2) t, d = 0) :
    within t = 0 := by
  rw [within_eq_between s t h, Partition.between_even_left _ _ s t e0,
    Partition.between_even_left _ _ s t e1, Partition.between_even_left _ _ s t e2]
  ring

end Tick

/-! ## (I3) The board -/

section Board
variable {R : Type} [CommRing R] {α : Type}

/-- (I3 i) THE BOARD AT ANY CUT. Modes `B − g` against quanta `g`: the join's term is minus a
square. -/
theorem board_cut (B : R) (g : α → R) (t u : List α) :
    cnt t * cnt u * cov (fun x => B - g x) g (t ++ u)
      = (cnt t + cnt u) * (cnt u * cov (fun x => B - g x) g t + cnt t * cov (fun x => B - g x) g u)
        - (cnt t * sum g u - cnt u * sum g t) ^ 2 := by
  rw [cov_append, sum_left, sum_left]; ring

/-- (I3 i) the same with each part's covariance read as minus its variance -/
theorem board_cut_var (B : R) (g : α → R) (t u : List α) :
    cnt t * cnt u * cov (fun x => B - g x) g (t ++ u)
      = -((cnt t + cnt u) * (cnt u * var g t + cnt t * var g u)
        + (cnt t * sum g u - cnt u * sum g t) ^ 2) := by
  rw [board_cut, cov_left, cov_left]; ring

/-- (I3 ii) THE BOARD DOWN TO ONE UNIT. For `2^t` units, modes against quanta is minus the
between total of the quanta, one square per join. -/
theorem board_down_to_one (B : R) (g : α → R) (t : ℕ) (L : List α) (hL : L.length = 2 ^ t) :
    cov (fun x => B - g x) g L = -Partition.between t g g L := by
  rw [cov_left, Partition.var_eq_between g t L hL]

/-- (I3 ii) join by join: the between total of modes and quanta is minus that of the quanta -/
theorem between_board (B : R) (g : α → R) (t : ℕ) (L : List α) (hL : L.length = 2 ^ t) :
    Partition.between t (fun x => B - g x) g L = -Partition.between t g g L := by
  rw [← Partition.cov_eq_between _ _ t L hL, board_down_to_one B g t L hL]

/-- (I3 ii) on the units of a budget of `2^t` flips (`TwoStages.allAddr t`), for any quantum
reading of the addresses -/
theorem budget_units (B : R) (g : List Bool → R) (t : ℕ) :
    cov (fun a => B - g a) g (TwoStages.allAddr t) = -Partition.between t g g (TwoStages.allAddr t) :=
  board_down_to_one B g t _ (TwoStages.allAddr_length t)

end Board

end Inherit
end InformationTheory
