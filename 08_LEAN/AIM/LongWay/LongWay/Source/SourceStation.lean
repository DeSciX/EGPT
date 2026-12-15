-- EGPT — Electronic Graph Paper Theory
-- Copyright (C) 2026 Essam Abadir
-- Licensed under the DeSciX Community Source Code License (DCSL) v1.0.
-- See LICENSE and DeSciX_Community_License_v1.pdf in the repository root.
-- Provided WITHOUT ANY WARRANTY. See the DCSL for details.

module

public import LongWay.Source.Source
public import LongWay.FromTheTop.StationSymmetry

/-!
# Every station stands on the abstract source

The abstract source (`IIDParticleSource`) is the root. Its own station is its `t` flips
(`IIDParticleSource.station`), and one level up its units are the `2^t` records. A station
(`Station`) is a window of units with a family and a weight on each unit; one level up its units
are ALL the records over the window. Those records are the source's records at the budget of the
window's length: a station is a labelling of the source's population, and not a second root.

* `Station.records_are_source`: the lifted units of any station are the records of the source of
  the budget `2^(window's length)`.
* On an instance, consumed from the class's members and the station's theorems read at the
  source's own station: `IIDParticleSource.half_iff_held_eq_left` (a record weighs half the budget
  exactly when what it holds equals what its mirror holds), `mirror_one_state_iff_half` (a record
  and its mirror are one state under one budget exactly at half), `mirror_covariance` (over the
  records, covariance of held and left is minus the variance of held).

No statement here uses `Classical.choice`.
-/

@[expose] public section

namespace InformationTheory

/-- **EVERY STATION'S POPULATION IS THE SOURCE'S**: one level up, the units of any station are the
records of the source of the budget `2^(the window's length)` -/
theorem Station.records_are_source {β M : Type} [AddCommMonoid M] (S : Station β M) (α : Type)
    [IIDParticleSource α S.window.length] :
    S.lift.window = (IIDParticleSource.station α S.window.length).lift.window := by
  show TwoStages.allAddr S.window.length = TwoStages.allAddr (List.range S.window.length).length
  rw [List.length_range]

namespace IIDParticleSource

variable (α : Type) (t : ℕ) [inst : IIDParticleSource α t]

/-- on an instance, a record weighs half the budget's window exactly when what it holds equals
what its mirror holds (the class's `mirrorBooks`, its two sides equal) -/
theorem half_iff_held_eq_left (p : List Bool) (hp : p ∈ (station α t).lift.window) :
    2 • (station α t).lift.weight p = (station α t).total
      ↔ (station α t).lift.weight p = (station α t).lift.weight (Station.mirror p) := by
  have h := inst.mirrorBooks p hp
  show 2 • (Station.positions t).lift.weight p = (Station.positions t).total
      ↔ (Station.positions t).lift.weight p = (Station.positions t).lift.weight (Station.mirror p)
  constructor
  · intro e
    rw [two_nsmul, ← h] at e
    exact Nat.add_left_cancel e
  · intro e
    rw [two_nsmul, ← h, ← e]

/-- on an instance, a record and its mirror are one state under one budget exactly at half -/
theorem mirror_one_state_iff_half (p : List Bool) (hp : p ∈ (station α t).lift.window) :
    (∃ E, (station α t).budget E p = true ∧ (station α t).budget E (Station.mirror p) = true)
      ↔ 2 • (station α t).lift.weight p = (station α t).total :=
  Station.record_mirror_one_state_iff_half (station α t) p hp

/-- **A RECORD'S MASS PINS ITS STATE, AT EVERY LEVEL**: on the source's own station, at every level
of its tower, two records weigh the same exactly when every budget one level up treats them alike
(`Station.tower_same_mass_same_state`, the owner) -/
theorem mass_pins_state (n : ℕ) (p q : List Bool) :
    ((station α t).tower n).lift.weight p = ((station α t).tower n).lift.weight q
      ↔ ∀ E, ((station α t).tower n).budget E p = ((station α t).tower n).budget E q :=
  Station.tower_same_mass_same_state (station α t) n p q

end IIDParticleSource
end InformationTheory
