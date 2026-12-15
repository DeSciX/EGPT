-- EGPT — Electronic Graph Paper Theory
-- Copyright (C) 2026 Essam Abadir
-- Licensed under the DeSciX Community Source Code License (DCSL) v1.0.
-- See LICENSE and DeSciX_Community_License_v1.pdf in the repository root.
-- Provided WITHOUT ANY WARRANTY. See the DCSL for details.

module

public import LongWay.Further.StationMirror
public import LongWay.FromTheTop.StationPlanck
public import LongWay.FromTheTop.CavityIsStation

/-!
# A family that holds a record and its mirror weighs half the budget

Two facts of a station read from the top, put together. ONE: a family is a class and its records
are its indistinguishable instances: every record of a family of the lift weighs the family's one
weight (`lift_family_weight`). TWO: a record and its mirror split the window: their weights add to
the window's total (`weight_mirror`). So a family that holds a record and its mirror weighs, twice,
the whole budget. Nothing about the weights is assumed: the centre is forced, in any additive
currency.

(H1) THE MIRROR ACTS ON FAMILIES. `mirrorFam S Φ` is computed: for each family `F` of `S`, its size
less the entry of `Φ` at `F`. The mirror of a record has the mirrored profile (`box_mirror_fam`,
from `profile_mirror`), so the mirror of a family of the lift is a family of the lift
(`mirrorFam_mem`), and `mirrorFam` is an involution on them (`mirrorFam_mirrorFam`, from
`mirror_mirror`).

(H2) PAIRED FAMILIES SPLIT THE BUDGET (`fam_mirror_split`, internal: the station's uniformity
inline): the weight of a family of the lift plus the weight of its mirror family is the total.

(H3) THE SELF-MIRRORED FAMILY IS AT HALF (`fam_half`; record form `record_half`, through
`record_mirror_weight`): `2 • famWeight = total`. With cancellation, what the converse gives
(`fam_half_converse`): a family at half weighs what its mirror family weighs.

(H4) NO UNIFORMITY HYPOTHESIS: (H2) and (H3) at the finest reading of any station (`finest_*`,
by `finest_uniform`; for the station's own records through `finest_lift_window`,
`finest_lift_weight` and `finest_total`), at every level of the finest reading's tower
(`finest_tower_*`, by `finest_tower_family_weight`), at the cavity (`cavity_*`, by
`cavity_uniform`) and at every level of the cavity's tower (`cavity_tower_*`, by
`cavity_tower_family_weight`).

(H5) THE POPULATION FORM: on every record, with cancellation and no other hypothesis, `2 • weight =
total` exactly when the weight held equals the weight left (`half_iff_held_eq_left`, the two sides
of `weight_mirror` equal); a record at half sits at the population's mean, cleared of the division
(`half_at_mean`, by `weight_books`).

(H6)(iv) WEIGHTS AT LEVEL ONE, prices (`ConstructibleLog`): `log_add` of a self-mirrored family's
price with itself is the total's price (`price_fam_half`, `price_tower_fam_half`).

Lists, whole numbers and an additive (cancellative) commutative monoid of weights; identities
only; nothing divided.

## Main statements
* `Station.mirrorFam`, `box_mirror_fam`, `mirrorFam_mem`, `mirrorFam_mirrorFam` — (H1).
* `Station.fam_mirror_split`, `record_mirror_weight` — (H2), internal.
* `Station.fam_half`, `record_half`, `fam_half_converse` — (H3), internal.
* `Station.finest_fam_split`, `finest_fam_half`, `finest_total`, `finest_record_half`,
  `finest_tower_fam_split`, `finest_tower_fam_half`, `finest_tower_record_half`,
  `cavity_fam_split`, `cavity_fam_half`, `cavity_tower_fam_split`, `cavity_tower_fam_half` — (H4).
* `Station.half_iff_held_eq_left`, `half_at_mean` — (H5).
* `Station.price_fam_split`, `price_fam_half`, `price_tower_fam_half` — (H6)(iv).
-/

@[expose] public section

namespace InformationTheory
namespace Station

open TwoReadings (sum sum_map)
open Records (mem_records)
open Physics.CavityIsStation (cavity_uniform cavity_tower_family_weight)

variable {α : Type} {M : Type}

/-! ## (H1) The mirror acts on families -/

/-- (H1) THE MIRROR OF A FAMILY, computed from the station: for each family `F`, its size less the
entry of `Φ` at `F` -/
def mirrorFam (S : Station α M) (Φ : List ℕ) : List ℕ :=
  S.fams.map fun F => S.size F - S.entry Φ F

section Weight
variable [AddCommMonoid M]

/-- (H1) the mirror of a record has the mirrored profile -/
theorem box_mirror_fam (S : Station α M) (p : List Bool) (hp : p ∈ S.lift.window) :
    S.lift.box (mirror p) = S.mirrorFam (S.lift.box p) := by
  show S.fams.map (fun F => S.count F (occ S.window (mirror p)))
    = S.fams.map (fun F => S.size F - S.entry (S.lift.box p) F)
  refine List.map_congr_left (fun F _ => ?_)
  rw [entry_box, ← profile_mirror S F p hp, Nat.add_sub_cancel_left]

/-- (H1) the mirror of a family of the lift is a family of the lift -/
theorem mirrorFam_mem (S : Station α M) (Φ : List ℕ) (hΦ : Φ ∈ S.lift.fams) :
    S.mirrorFam Φ ∈ S.lift.fams := by
  obtain ⟨p, hp, rfl⟩ := List.mem_map.1 (mem_firsts hΦ)
  exact firsts_mem (List.mem_map.2 ⟨mirror p, mirror_mem_lift S p hp, box_mirror_fam S p hp⟩)

/-- (H1) the mirror is an involution on the families of the lift -/
theorem mirrorFam_mirrorFam (S : Station α M) (Φ : List ℕ) (hΦ : Φ ∈ S.lift.fams) :
    S.mirrorFam (S.mirrorFam Φ) = Φ := by
  obtain ⟨p, hp, rfl⟩ := List.mem_map.1 (mem_firsts hΦ)
  rw [← box_mirror_fam S p hp, ← box_mirror_fam S (mirror p) (mirror_mem_lift S p hp),
    mirror_mirror]

/-! ## (H2), (H3) Paired families split the budget; the self-mirrored family is at half -/

/-- (H2) PAIRED FAMILIES SPLIT THE BUDGET (internal: the station's uniformity inline) -/
theorem fam_mirror_split (S : Station α M)
    (hU : ∀ a ∈ S.window, ∀ b ∈ S.window, S.box a = S.box b → S.weight a = S.weight b)
    (Φ : List ℕ) (hΦ : Φ ∈ S.lift.fams) :
    S.lift.famWeight Φ + S.lift.famWeight (S.mirrorFam Φ) = S.total := by
  obtain ⟨p, hp, rfl⟩ := List.mem_map.1 (mem_firsts hΦ)
  rw [← box_mirror_fam S p hp, ← S.lift_family_weight hU p hp,
    ← S.lift_family_weight hU (mirror p) (mirror_mem_lift S p hp)]
  exact weight_mirror S p hp

/-- (H2), one record (internal): a record in the family of its mirror weighs what its mirror
weighs -/
theorem record_mirror_weight (S : Station α M)
    (hU : ∀ a ∈ S.window, ∀ b ∈ S.window, S.box a = S.box b → S.weight a = S.weight b)
    (p : List Bool) (hp : p ∈ S.lift.window) (h : S.lift.box (mirror p) = S.lift.box p) :
    S.lift.weight (mirror p) = S.lift.weight p := by
  rw [S.lift_family_weight hU (mirror p) (mirror_mem_lift S p hp), h,
    ← S.lift_family_weight hU p hp]

/-- (H3) THE SELF-MIRRORED FAMILY IS AT HALF (internal: the station's uniformity inline) -/
theorem fam_half (S : Station α M)
    (hU : ∀ a ∈ S.window, ∀ b ∈ S.window, S.box a = S.box b → S.weight a = S.weight b)
    (Φ : List ℕ) (hΦ : Φ ∈ S.lift.fams) (h : S.mirrorFam Φ = Φ) :
    2 • S.lift.famWeight Φ = S.total := by
  have e := S.fam_mirror_split hU Φ hΦ
  rw [h] at e
  rw [two_nsmul]
  exact e

/-- (H3) RECORD FORM (internal): a record in the family of its mirror weighs half the budget -/
theorem record_half (S : Station α M)
    (hU : ∀ a ∈ S.window, ∀ b ∈ S.window, S.box a = S.box b → S.weight a = S.weight b)
    (p : List Bool) (hp : p ∈ S.lift.window) (h : S.lift.box (mirror p) = S.lift.box p) :
    2 • S.lift.weight p = S.total := by
  have e := weight_mirror S p hp
  rw [S.record_mirror_weight hU p hp h] at e
  rw [two_nsmul]
  exact e

/-- (H5) a record at half sits at the population's mean: `2 • (N • weight) = 2 • Σ weight`, with
`N` the whole population (`weight_books`, nothing divided) -/
theorem half_at_mean (S : Station α M) (p : List Bool) (h : 2 • S.lift.weight p = S.total) :
    2 • (S.lift.window.length • S.lift.weight p) = 2 • sum S.lift.weight S.lift.window := by
  rw [weight_books, lift_books, ← h, smul_smul, smul_smul, Nat.mul_comm]

end Weight

section Cancel
variable [AddCancelCommMonoid M]

/-- (H3) THE CONVERSE, as far as cancellation gives it (internal): a family of the lift at half
weighs what its mirror family weighs -/
theorem fam_half_converse (S : Station α M)
    (hU : ∀ a ∈ S.window, ∀ b ∈ S.window, S.box a = S.box b → S.weight a = S.weight b)
    (Φ : List ℕ) (hΦ : Φ ∈ S.lift.fams) (h : 2 • S.lift.famWeight Φ = S.total) :
    S.lift.famWeight (S.mirrorFam Φ) = S.lift.famWeight Φ := by
  have e := S.fam_mirror_split hU Φ hΦ
  rw [← h, two_nsmul] at e
  exact add_left_cancel e

/-- (H5) THE POPULATION FORM, on every record, no hypothesis: a record weighs half the budget
exactly when the weight it holds equals the weight it leaves (the two sides of `weight_mirror`) -/
theorem half_iff_held_eq_left (S : Station α M) (p : List Bool) (hp : p ∈ S.lift.window) :
    2 • S.lift.weight p = S.total ↔ S.lift.weight p = S.lift.weight (mirror p) := by
  rw [← weight_mirror S p hp, two_nsmul]
  exact ⟨fun e => add_left_cancel e, fun e => congrArg (S.lift.weight p + ·) e⟩

end Cancel

/-! ## (H4) No uniformity hypothesis: the finest reading, its tower, the cavity, its tower -/

section Discharged
variable [AddCommMonoid M]

/-- (H2) at the finest reading of any station -/
theorem finest_fam_split (S : Station α M) (Φ : List ℕ) (hΦ : Φ ∈ S.finest.lift.fams) :
    S.finest.lift.famWeight Φ + S.finest.lift.famWeight (S.finest.mirrorFam Φ) = S.finest.total :=
  S.finest.fam_mirror_split S.finest_uniform Φ hΦ

/-- (H3) at the finest reading of any station -/
theorem finest_fam_half (S : Station α M) (Φ : List ℕ) (hΦ : Φ ∈ S.finest.lift.fams)
    (h : S.finest.mirrorFam Φ = Φ) : 2 • S.finest.lift.famWeight Φ = S.finest.total :=
  S.finest.fam_half S.finest_uniform Φ hΦ h

/-- the finest reading has the station's total -/
theorem finest_total (S : Station α M) : S.finest.total = S.total := by
  have h := List.map_snd_zip
    (show S.window.length ≤ (List.range S.window.length).length from
      Nat.le_of_eq List.length_range.symm)
  show sum (fun x => S.weight x.2) ((List.range S.window.length).zip S.window) = sum S.weight S.window
  rw [← sum_map S.weight Prod.snd, h]

/-- (H3) at the finest reading, for the station's own records: a record of `S` whose mirror is in
its family at the finest reading weighs half of `S`'s budget -/
theorem finest_record_half (S : Station α M) (p : List Bool) (hp : p ∈ S.lift.window)
    (h : S.finest.lift.box (mirror p) = S.finest.lift.box p) : 2 • S.lift.weight p = S.total := by
  have hp' : p ∈ S.finest.lift.window := by rw [finest_lift_window]; exact hp
  rw [← finest_lift_weight, ← finest_total]
  exact S.finest.record_half S.finest_uniform p hp' h

end Discharged

section DischargedTower
variable [AddCancelCommMonoid M]

/-- (H2) at every level of the finest reading's tower -/
theorem finest_tower_fam_split (S : Station α M) (n : ℕ) (Φ : List ℕ)
    (hΦ : Φ ∈ (S.finest.tower n).lift.fams) :
    (S.finest.tower n).lift.famWeight Φ
        + (S.finest.tower n).lift.famWeight ((S.finest.tower n).mirrorFam Φ)
      = (S.finest.tower n).total :=
  (S.finest.tower n).fam_mirror_split
    ((S.finest.tower n).uniform_of_family_weight (S.finest_tower_family_weight n)) Φ hΦ

/-- (H3) at every level of the finest reading's tower -/
theorem finest_tower_fam_half (S : Station α M) (n : ℕ) (Φ : List ℕ)
    (hΦ : Φ ∈ (S.finest.tower n).lift.fams) (h : (S.finest.tower n).mirrorFam Φ = Φ) :
    2 • (S.finest.tower n).lift.famWeight Φ = (S.finest.tower n).total :=
  (S.finest.tower n).fam_half
    ((S.finest.tower n).uniform_of_family_weight (S.finest_tower_family_weight n)) Φ hΦ h

/-- (H3) record form at every level of the finest reading's tower -/
theorem finest_tower_record_half (S : Station α M) (n : ℕ) (p : List Bool)
    (hp : p ∈ (S.finest.tower n).lift.window)
    (h : (S.finest.tower n).lift.box (mirror p) = (S.finest.tower n).lift.box p) :
    2 • (S.finest.tower n).lift.weight p = (S.finest.tower n).total :=
  (S.finest.tower n).record_half
    ((S.finest.tower n).uniform_of_family_weight (S.finest_tower_family_weight n)) p hp h

end DischargedTower

/-- (H2) at the cavity -/
theorem cavity_fam_split (C : List ℕ) (n : ℕ) (Φ : List ℕ) (hΦ : Φ ∈ (cavity C n).lift.fams) :
    (cavity C n).lift.famWeight Φ + (cavity C n).lift.famWeight ((cavity C n).mirrorFam Φ)
      = (cavity C n).total :=
  (cavity C n).fam_mirror_split (cavity_uniform C n) Φ hΦ

/-- (H3) at the cavity -/
theorem cavity_fam_half (C : List ℕ) (n : ℕ) (Φ : List ℕ) (hΦ : Φ ∈ (cavity C n).lift.fams)
    (h : (cavity C n).mirrorFam Φ = Φ) : 2 • (cavity C n).lift.famWeight Φ = (cavity C n).total :=
  (cavity C n).fam_half (cavity_uniform C n) Φ hΦ h

/-- (H2) at every level of the cavity's tower -/
theorem cavity_tower_fam_split (C : List ℕ) (n m : ℕ) (Φ : List ℕ)
    (hΦ : Φ ∈ ((cavity C n).tower m).lift.fams) :
    ((cavity C n).tower m).lift.famWeight Φ
        + ((cavity C n).tower m).lift.famWeight (((cavity C n).tower m).mirrorFam Φ)
      = ((cavity C n).tower m).total :=
  ((cavity C n).tower m).fam_mirror_split
    (((cavity C n).tower m).uniform_of_family_weight (cavity_tower_family_weight C n m)) Φ hΦ

/-- (H3) at every level of the cavity's tower -/
theorem cavity_tower_fam_half (C : List ℕ) (n m : ℕ) (Φ : List ℕ)
    (hΦ : Φ ∈ ((cavity C n).tower m).lift.fams) (h : ((cavity C n).tower m).mirrorFam Φ = Φ) :
    2 • ((cavity C n).tower m).lift.famWeight Φ = ((cavity C n).tower m).total :=
  ((cavity C n).tower m).fam_half
    (((cavity C n).tower m).uniform_of_family_weight (cavity_tower_family_weight C n m)) Φ hΦ h

/-! ## (H6)(iv) Weights at level one: prices -/

/-- (H2) WITH PRICES, at the finest reading of any station weighed in prices: `log_add` of a
family's price and its mirror family's price is the total's price -/
theorem price_fam_split (S : Station α ConstructibleLog) (Φ : List ℕ)
    (hΦ : Φ ∈ S.finest.lift.fams) :
    log_add (S.finest.lift.famWeight Φ) (S.finest.lift.famWeight (S.finest.mirrorFam Φ))
      = S.finest.total :=
  S.finest_fam_split Φ hΦ

/-- (H3) WITH PRICES, at the finest reading: `log_add` of a self-mirrored family's price with
itself is the total's price -/
theorem price_fam_half (S : Station α ConstructibleLog) (Φ : List ℕ)
    (hΦ : Φ ∈ S.finest.lift.fams) (h : S.finest.mirrorFam Φ = Φ) :
    log_add (S.finest.lift.famWeight Φ) (S.finest.lift.famWeight Φ) = S.finest.total :=
  (two_nsmul (S.finest.lift.famWeight Φ)).symm.trans (S.finest_fam_half Φ hΦ h)

/-- (H3) WITH PRICES, at every level of the finest reading's tower -/
theorem price_tower_fam_half (S : Station α ConstructibleLog) (n : ℕ) (Φ : List ℕ)
    (hΦ : Φ ∈ (S.finest.tower n).lift.fams) (h : (S.finest.tower n).mirrorFam Φ = Φ) :
    log_add ((S.finest.tower n).lift.famWeight Φ) ((S.finest.tower n).lift.famWeight Φ)
      = (S.finest.tower n).total :=
  (two_nsmul ((S.finest.tower n).lift.famWeight Φ)).symm.trans (S.finest_tower_fam_half n Φ hΦ h)

end Station
end InformationTheory
