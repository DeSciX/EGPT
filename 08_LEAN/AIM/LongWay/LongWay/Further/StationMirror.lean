-- EGPT — Electronic Graph Paper Theory
-- Copyright (C) 2026 Essam Abadir
-- Licensed under the DeSciX Community Source Code License (DCSL) v1.0.
-- See LICENSE and DeSciX_Community_License_v1.pdf in the repository root.
-- Provided WITHOUT ANY WARRANTY. See the DCSL for details.

module

public import LongWay.Further.Station

/-!
# The mirror at every level

One level up, a unit is a record: a flip on every unit of the window below. It is told completely
by what it occupies, and equally by what it leaves. The MIRROR of a record flips every flip
(`mirror p = p.map not`): the units it occupies are the units the record leaves.

(M1) THE MIRROR IS AN INVOLUTION OF THE POPULATION. `mirror` is its own inverse
(`mirror_mirror`), keeps a record's length (`mirror_length`), maps the lift's window to itself
(`mirror_mem`), and the listing of all records is a rearrangement of its own mirror image
(`mirror_perm`, one induction over the two halves of `allAddr`: the mirror swaps them). So every sum
over the whole population is unchanged when each record is read through its mirror
(`sum_mirror`).

(M2) ONE UNIT. A record and its mirror split the window: the units the record occupies and the units
it leaves are, together, a rearrangement of the window (`occ_split`). So on every lifted unit the
weight held and the weight left add to the window's whole weight, in any additive currency
(`weight_mirror`: `w(p) + w(mirror p) = total`), and family by family the profile of a record plus
the profile of its mirror is the family's size (`profile_mirror`; entrywise on the profile list,
`box_mirror`).

(M3) THE POPULATION. With weights in a commutative ring, the lifted population read as the library's
board (`TwoReadings.board`: one entry per record, box weight one, reading the weight held) at the
budget `total` has as its modes' reading exactly the mirrors' weights (`mirror_board`), so
`Conservation.covariance_is_minus_variance` (through `TwoReadings.cov_left`) reads:
`N² × covariance(weight held, weight left) = −N² × variance(weight held)` (`mirror_covariance`), and
the same for each family's profile entry at the budget of the family's size
(`profile_covariance`). The mean, with nothing divided: by (M1) the weights left add to the same
sum as the weights held, and by (M2) the two sums add to `2^m • total`; that is `weight_books` read
through the mirror.

(M4) EVERY LEVEL. Level `n + 1` of the tower is the lift of level `n`, so (M2) and (M3) hold at
every level with the level below as the window (`tower_mirror`, `tower_profile_mirror`,
`tower_mirror_covariance`); level `0` is the lift law itself.

Lists, whole numbers, an additive commutative monoid or commutative ring of weights; identities
only. No statement here uses `Classical.choice`.

## Main statements
* `Station.mirror_mirror`, `mirror_length`, `mirror_mem`, `mirror_perm`, `sum_mirror` — (M1).
* `Station.occ_split`, `sum_occ_mirror`, `weight_mirror`, `profile_mirror`, `box_mirror` — (M2).
* `Station.mirror_board`, `mirror_covariance`, `profile_covariance` — (M3).
* `Station.tower_mirror`, `tower_profile_mirror`, `tower_mirror_covariance` — (M4).
-/

@[expose] public section

namespace InformationTheory
namespace Station

open TwoReadings (sum sum_append sum_map sum_perm sum_congr_mem cov var cov_symm cov_congr_mem
  cov_left board modes_board)
open TwoStages (allAddr)
open Records (mem_records records_complete_of_length)

variable {α : Type} {M : Type}

/-! ## (M1) The mirror -/

/-- THE MIRROR of a record: every flip flipped; it occupies exactly what the record leaves -/
def mirror (p : List Bool) : List Bool := p.map not

theorem mirror_mirror : ∀ p : List Bool, mirror (mirror p) = p
  | [] => rfl
  | b :: p => by
      show (!!b) :: mirror (mirror p) = b :: p
      rw [Bool.not_not, mirror_mirror p]

theorem mirror_length (p : List Bool) : (mirror p).length = p.length :=
  List.length_map _

/-- the mirror maps the records of depth `m` to records of depth `m` -/
theorem mirror_mem (m : ℕ) (p : List Bool) (hp : p ∈ allAddr m) : mirror p ∈ allAddr m :=
  records_complete_of_length _ _ ((mirror_length p).trans (mem_records _ p hp))

/-- (M1) THE POPULATION IS A REARRANGEMENT OF ITS MIRROR IMAGE: the mirror swaps the two halves of
the listing -/
theorem mirror_perm : ∀ m : ℕ, ((allAddr m).map mirror).Perm (allAddr m)
  | 0 => List.Perm.refl _
  | m + 1 => by
      show (((allAddr m).map (List.cons true) ++ (allAddr m).map (List.cons false)).map mirror).Perm
        ((allAddr m).map (List.cons true) ++ (allAddr m).map (List.cons false))
      have e1 : ((allAddr m).map (List.cons true)).map mirror
          = ((allAddr m).map mirror).map (List.cons false) := by
        rw [List.map_map, List.map_map]; rfl
      have e0 : ((allAddr m).map (List.cons false)).map mirror
          = ((allAddr m).map mirror).map (List.cons true) := by
        rw [List.map_map, List.map_map]; rfl
      rw [List.map_append, e1, e0]
      exact List.perm_append_comm.trans
        (List.Perm.append ((mirror_perm m).map _) ((mirror_perm m).map _))

/-- (M1) every sum over the whole population is unchanged when each record is read through its
mirror -/
theorem sum_mirror {R : Type} [AddCommMonoid R] (f : List Bool → R) (m : ℕ) :
    sum (fun p => f (mirror p)) (allAddr m) = sum f (allAddr m) :=
  (sum_map f mirror _).symm.trans (sum_perm f (mirror_perm m))

/-! ## (M2) One unit -/

/-- (M2) A RECORD AND ITS MIRROR SPLIT THE WINDOW: the units occupied, then the units left, are a
rearrangement of the window -/
theorem occ_split : ∀ (L : List α) (p : List Bool), p.length = L.length →
    (occ L p ++ occ L (mirror p)).Perm L
  | [], [], _ => List.Perm.refl _
  | [], _ :: _, h => absurd h (Nat.succ_ne_zero _)
  | _ :: _, [], h => absurd h.symm (Nat.succ_ne_zero _)
  | a :: L, true :: p, h => by
      show ((a :: occ L p) ++ occ L (mirror p)).Perm (a :: L)
      exact (occ_split L p (Nat.succ.inj h)).cons a
  | a :: L, false :: p, h => by
      show (occ L p ++ (a :: occ L (mirror p))).Perm (a :: L)
      exact List.perm_middle.trans ((occ_split L p (Nat.succ.inj h)).cons a)

/-- (M2) any reading added over the occupied units and over the units left is the reading added
over the window -/
theorem sum_occ_mirror {R : Type} [AddCommMonoid R] (w : α → R) (L : List α) (p : List Bool)
    (h : p.length = L.length) :
    sum w (occ L p) + sum w (occ L (mirror p)) = sum w L :=
  (sum_append w _ _).symm.trans (sum_perm w (occ_split L p h))

section Weight
variable [AddCommMonoid M]

/-- the mirror of a lifted unit is a lifted unit -/
theorem mirror_mem_lift (S : Station α M) (p : List Bool) (hp : p ∈ S.lift.window) :
    mirror p ∈ S.lift.window :=
  mirror_mem _ p hp

/-- (M2) ONE UNIT: the weight a record holds plus the weight it leaves is the window's whole
weight -/
theorem weight_mirror (S : Station α M) (p : List Bool) (hp : p ∈ S.lift.window) :
    S.lift.weight p + S.lift.weight (mirror p) = S.total :=
  sum_occ_mirror S.weight S.window p (mem_records _ p hp)

/-- (M2) ONE UNIT, FAMILY BY FAMILY: the profile of a record plus the profile of its mirror is the
family's size -/
theorem profile_mirror (S : Station α M) (F : List ℕ) (p : List Bool) (hp : p ∈ S.lift.window) :
    S.count F (occ S.window p) + S.count F (occ S.window (mirror p)) = S.size F :=
  sum_occ_mirror (fun a => cond (S.box a == F) 1 0) S.window p (mem_records _ p hp)

/-- (M2) the profile lists, entry by entry: a record's profile plus its mirror's is the list of the
family sizes -/
theorem box_mirror (S : Station α M) (p : List Bool) (hp : p ∈ S.lift.window) :
    List.zipWith (· + ·) (S.lift.box p) (S.lift.box (mirror p)) = S.fams.map fun F => S.size F := by
  show List.zipWith (· + ·) (S.fams.map fun F => S.count F (occ S.window p))
      (S.fams.map fun F => S.count F (occ S.window (mirror p))) = _
  rw [zipWith_add_map]
  exact congrArg (fun g => List.map g S.fams) (funext fun F => profile_mirror S F p hp)

end Weight

/-! ## (M3) The population -/

section Ring
variable {R : Type} [CommRing R]

/-- the weight left by a record is the budget less the weight it holds -/
theorem weight_left (S : Station α R) (p : List Bool) (hp : p ∈ S.lift.window) :
    S.lift.weight (mirror p) = S.total - S.lift.weight p :=
  eq_sub_of_add_eq' (weight_mirror S p hp)

/-- (M3) THE BOARD OF THE LIFTED POPULATION at the budget `total`: its modes' reading is exactly the
mirrors' weights, the weight each record leaves -/
theorem mirror_board (S : Station α R) :
    Conservation.modes S.total (board S.lift.weight S.lift.window)
      = sum (fun p => S.lift.weight (mirror p)) S.lift.window := by
  rw [modes_board]
  exact sum_congr_mem _ _ _ (fun p hp => (weight_left S p hp).symm)

/-- (M3) THE POPULATION: `N² × covariance(weight held, weight left) = −N² × variance(weight held)`
over all the records of the lift; `Conservation.covariance_is_minus_variance` on the board, through
`TwoReadings.cov_left` -/
theorem mirror_covariance (S : Station α R) :
    cov S.lift.weight (fun p => S.lift.weight (mirror p)) S.lift.window
      = -var S.lift.weight S.lift.window := by
  rw [cov_symm, cov_congr_mem (fun p => S.lift.weight (mirror p)) (fun p => S.total - S.lift.weight p)
    S.lift.weight S.lift.weight S.lift.window (fun p hp => weight_left S p hp) (fun _ _ => rfl)]
  exact cov_left S.total S.lift.weight S.lift.window

/-- (M3) THE POPULATION, FAMILY BY FAMILY: the count of the family a record occupies against the
count it leaves, at the budget of the family's size; the same theorem -/
theorem profile_covariance (S : Station α R) (F : List ℕ) :
    cov (fun p => (S.count F (occ S.window p) : R)) (fun p => (S.count F (occ S.window (mirror p)) : R))
        S.lift.window
      = -var (fun p => (S.count F (occ S.window p) : R)) S.lift.window := by
  have hl : ∀ p ∈ S.lift.window,
      (S.count F (occ S.window (mirror p)) : R) = (S.size F : R) - S.count F (occ S.window p) := by
    intro p hp
    have h := congrArg (Nat.cast : ℕ → R) (profile_mirror S F p hp)
    rw [Nat.cast_add] at h
    exact eq_sub_of_add_eq' h
  rw [cov_symm, cov_congr_mem _ (fun p => (S.size F : R) - S.count F (occ S.window p)) _ _
    S.lift.window hl (fun _ _ => rfl)]
  exact cov_left _ _ _

end Ring

/-! ## (M4) Every level -/

/-- (M4) ONE UNIT AT EVERY LEVEL: on the units of level `n + 1`, weight held + weight left = the
whole weight of level `n` -/
theorem tower_mirror [AddCommMonoid M] (S : Station α M) (n : ℕ) (p : List Bool)
    (hp : p ∈ (S.tower (n + 1)).window) :
    (S.tower (n + 1)).weight p + (S.tower (n + 1)).weight (mirror p) = (S.tower n).total :=
  weight_mirror (S.tower n) p hp

/-- (M4) the profile at every level: a record's count of a family of level `n` plus its mirror's
is that family's size at level `n` -/
theorem tower_profile_mirror [AddCommMonoid M] (S : Station α M) (n : ℕ) (F : List ℕ)
    (p : List Bool) (hp : p ∈ (S.tower (n + 1)).window) :
    (S.tower n).count F (occ (S.tower n).window p)
        + (S.tower n).count F (occ (S.tower n).window (mirror p))
      = (S.tower n).size F :=
  profile_mirror (S.tower n) F p hp

/-- (M4) THE POPULATION AT EVERY LEVEL: covariance(weight held, weight left) = −variance(weight
held) over the units of level `n + 1` -/
theorem tower_mirror_covariance {R : Type} [CommRing R] (S : Station α R) (n : ℕ) :
    cov (S.tower (n + 1)).weight (fun p => (S.tower (n + 1)).weight (mirror p))
        (S.tower (n + 1)).window
      = -var (S.tower (n + 1)).weight (S.tower (n + 1)).window :=
  mirror_covariance (S.tower n)

end Station
end InformationTheory
