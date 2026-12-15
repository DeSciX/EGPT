-- EGPT — Electronic Graph Paper Theory
-- Copyright (C) 2026 Essam Abadir
-- Licensed under the DeSciX Community Source Code License (DCSL) v1.0.
-- See LICENSE and DeSciX_Community_License_v1.pdf in the repository root.
-- Provided WITHOUT ANY WARRANTY. See the DCSL for details.

module

public import LongWay.FromTheTop.StationHalf

/-!
# Symmetry Invariance: on one level, the same mass is the same state, and the budget is its code

The budget of a station is one object one level up: `Station.budget S E`, the flip on every record
of the lift that is on exactly when the record weighs `E`, and `Station.pinned S E`, the families it
pins. This module reads what that one object identifies, for every station, over the whole
population of the lift at once.

(S1) SAME MASS IS SAME STATE, records: two records weigh the same exactly when every budget treats
them alike (`same_mass_same_state`); a record's own mass, taken as the budget, pins exactly the
records of that mass (`budget_is_the_code`).

(S2) SAME MASS IS SAME STATE, families: two families of the lift weigh the same exactly when one
budget pins both (`fam_same_mass_same_state`, internal: the station's uniformity inline; at the
finest reading of any station, where it is proved, `finest_fam_same_mass_same_state`). From
`pinned_iff_lift_family`.

(S3) A THING AND ITS MIRROR: a record and its mirror are one state under one budget exactly at half
(`record_mirror_one_state_iff_half`, from (S1) and `half_iff_held_eq_left`); a family and its mirror
family likewise, at the finest reading (`finest_fam_mirror_one_state_iff_half`, from (S2),
`mirrorFam_mem`, `fam_mirror_split` and `fam_half_converse`).

(S4) THE WHOLE POPULATION: over the whole window of the lift, the records that are one state with
their mirror are exactly the records at half (`mirror_one_state_population`). Agreement with the
covariance the class already owns: `Station.mirror_covariance` (StationMirror, (M3)) is the same
pairing of a record with its mirror read over the whole population (covariance of the weight held
with the weight left is minus the variance of the weight held); it is cited here and nothing is
added to it.

(S5) ONE ARRANGEMENT: a budget that pins at most one family pins one (`pinned_one_arrangement`).

(S6) EVERY LEVEL, by instantiation at `S.tower n` (`tower_same_mass_same_state`,
`tower_record_mirror_one_state_iff_half`).

Lists, whole numbers and an additive (cancellative) commutative monoid of weights; identities and
iffs only; nothing divided.

## Main statements
* `Station.same_mass_same_state`, `budget_is_the_code` — (S1).
* `Station.fam_same_mass_same_state` (internal), `finest_fam_same_mass_same_state` — (S2).
* `Station.record_mirror_one_state_iff_half`, `finest_fam_mirror_one_state_iff_half` — (S3).
* `Station.mirror_one_state_population` — (S4).
* `Station.pinned_one_arrangement` — (S5).
* `Station.tower_same_mass_same_state`, `tower_record_mirror_one_state_iff_half` — (S6).
-/

@[expose] public section

namespace InformationTheory
namespace Station

variable {α : Type} {M : Type}

/-! ## (S1) Same mass is same state: records -/

section Budget
variable [AddCommMonoid M] [DecidableEq M]

/-- (S1) SAME MASS IS SAME STATE: two records weigh the same exactly when every budget one level up
treats them alike -/
theorem same_mass_same_state (S : Station α M) (p q : List Bool) :
    S.lift.weight p = S.lift.weight q ↔ ∀ E, S.budget E p = S.budget E q := by
  constructor
  · intro h E
    show decide (S.lift.weight p = E) = decide (S.lift.weight q = E)
    rw [h]
  · intro h
    have e : decide (S.lift.weight p = S.lift.weight q)
        = decide (S.lift.weight q = S.lift.weight q) := h (S.lift.weight q)
    exact of_decide_eq_true (e.trans (decide_eq_true rfl))

/-- (S1) THE BUDGET IS THE CODE: a record's own mass, taken as the budget, pins exactly the records
of that mass -/
theorem budget_is_the_code (S : Station α M) (p q : List Bool) :
    S.budget (S.lift.weight p) q = true ↔ S.lift.weight q = S.lift.weight p :=
  decide_eq_true_iff

/-! ## (S2) Same mass is same state: families -/

/-- (S2) SAME MASS IS SAME STATE, FAMILIES (internal: the station's uniformity inline): two
families of the lift weigh the same exactly when one budget pins both -/
theorem fam_same_mass_same_state (S : Station α M) :
    (∀ a ∈ S.window, ∀ b ∈ S.window, S.box a = S.box b → S.weight a = S.weight b) →
    ∀ Φ ∈ S.lift.fams, ∀ Ψ ∈ S.lift.fams,
      (S.lift.famWeight Φ = S.lift.famWeight Ψ ↔ ∃ e, Φ ∈ S.pinned e ∧ Ψ ∈ S.pinned e) := by
  intro hU Φ hΦ Ψ hΨ
  constructor
  · intro h
    exact ⟨S.lift.famWeight Φ,
      (S.pinned_iff_lift_family hU _ Φ).2 (List.mem_filter.2 ⟨hΦ, decide_eq_true rfl⟩),
      (S.pinned_iff_lift_family hU _ Ψ).2 (List.mem_filter.2 ⟨hΨ, decide_eq_true h.symm⟩)⟩
  · rintro ⟨e, h1, h2⟩
    exact (of_decide_eq_true (List.mem_filter.1 ((S.pinned_iff_lift_family hU e Φ).1 h1)).2).trans
      (of_decide_eq_true (List.mem_filter.1 ((S.pinned_iff_lift_family hU e Ψ).1 h2)).2).symm

/-- (S2) SAME MASS IS SAME STATE, FAMILIES, at the finest reading of any station (uniformity by
proof, `finest_uniform`) -/
theorem finest_fam_same_mass_same_state (S : Station α M) (Φ : List ℕ)
    (hΦ : Φ ∈ S.finest.lift.fams) (Ψ : List ℕ) (hΨ : Ψ ∈ S.finest.lift.fams) :
    S.finest.lift.famWeight Φ = S.finest.lift.famWeight Ψ
      ↔ ∃ e, Φ ∈ S.finest.pinned e ∧ Ψ ∈ S.finest.pinned e :=
  S.finest.fam_same_mass_same_state S.finest_uniform Φ hΦ Ψ hΨ

/-! ## (S5) One arrangement -/

/-- (S5) ONE ARRANGEMENT, on the class: a budget that pins at most one family pins one -/
theorem pinned_one_arrangement (S : Station α M) (E : M) (Φ Ψ : List ℕ) :
    (S.pinned E).length ≤ 1 → Φ ∈ S.pinned E → Ψ ∈ S.pinned E → Φ = Ψ := by
  intro hl h1 h2
  generalize S.pinned E = L at hl h1 h2
  match L, hl, h1, h2 with
  | [], _, h1, _ => exact absurd h1 List.not_mem_nil
  | [_], _, h1, h2 => exact (List.mem_singleton.1 h1).trans (List.mem_singleton.1 h2).symm
  | _ :: _ :: _, hl, _, _ =>
      rw [List.length_cons, List.length_cons] at hl
      omega

end Budget

/-! ## (S3), (S4), (S6) The mirror over the whole population -/

section Cancel
variable [AddCancelCommMonoid M] [DecidableEq M]

/-- (S3) A RECORD AND ITS MIRROR ARE ONE STATE under one budget exactly at half -/
theorem record_mirror_one_state_iff_half (S : Station α M) (p : List Bool)
    (hp : p ∈ S.lift.window) :
    (∃ E, S.budget E p = true ∧ S.budget E (mirror p) = true) ↔ 2 • S.lift.weight p = S.total := by
  rw [half_iff_held_eq_left S p hp]
  constructor
  · rintro ⟨E, h1, h2⟩
    exact (of_decide_eq_true h1).trans (of_decide_eq_true h2).symm
  · intro h
    exact ⟨S.lift.weight p, (S.budget_is_the_code p p).2 rfl,
      (S.budget_is_the_code p (mirror p)).2 h.symm⟩

/-- (S3) A FAMILY AND ITS MIRROR FAMILY ARE ONE STATE under one budget exactly at half, at the
finest reading of any station -/
theorem finest_fam_mirror_one_state_iff_half (S : Station α M) (Φ : List ℕ)
    (hΦ : Φ ∈ S.finest.lift.fams) :
    (∃ e, Φ ∈ S.finest.pinned e ∧ S.finest.mirrorFam Φ ∈ S.finest.pinned e)
      ↔ 2 • S.finest.lift.famWeight Φ = S.finest.total := by
  rw [← S.finest_fam_same_mass_same_state Φ hΦ (S.finest.mirrorFam Φ)
    (S.finest.mirrorFam_mem Φ hΦ)]
  constructor
  · intro h
    have e := S.finest_fam_split Φ hΦ
    rw [← h, ← two_nsmul] at e
    exact e
  · intro h
    exact (S.finest.fam_half_converse S.finest_uniform Φ hΦ h).symm

/-- (S4) THE WHOLE POPULATION: over the whole window of the lift, the records that are one state
with their mirror under their own budget are exactly the records at half -/
theorem mirror_one_state_population (S : Station α M) :
    S.lift.window.filter (fun p => S.budget (S.lift.weight p) (mirror p))
      = S.lift.window.filter (fun p => decide (2 • S.lift.weight p = S.total)) :=
  List.filter_congr (fun p hp => by
    show decide (S.lift.weight (mirror p) = S.lift.weight p) = decide (2 • S.lift.weight p = S.total)
    exact decide_eq_decide.2 ⟨fun h => (half_iff_held_eq_left S p hp).2 h.symm,
      fun h => ((half_iff_held_eq_left S p hp).1 h).symm⟩)

/-- (S6) (S1) AT EVERY LEVEL -/
theorem tower_same_mass_same_state (S : Station α M) (n : ℕ) (p q : List Bool) :
    (S.tower n).lift.weight p = (S.tower n).lift.weight q
      ↔ ∀ E, (S.tower n).budget E p = (S.tower n).budget E q :=
  (S.tower n).same_mass_same_state p q

/-- (S6) (S3), records, AT EVERY LEVEL -/
theorem tower_record_mirror_one_state_iff_half (S : Station α M) (n : ℕ) (p : List Bool)
    (hp : p ∈ (S.tower n).lift.window) :
    (∃ E, (S.tower n).budget E p = true ∧ (S.tower n).budget E (mirror p) = true)
      ↔ 2 • (S.tower n).lift.weight p = (S.tower n).total :=
  (S.tower n).record_mirror_one_state_iff_half p hp

end Cancel

end Station

end InformationTheory
