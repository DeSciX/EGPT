-- EGPT — Electronic Graph Paper Theory
-- Copyright (C) 2026 Essam Abadir
-- Licensed under the DeSciX Community Source Code License (DCSL) v1.0.
-- See LICENSE and DeSciX_Community_License_v1.pdf in the repository root.
-- Provided WITHOUT ANY WARRANTY. See the DCSL for details.

module

public import LongWay.Source.OwnPrimesTies
public import LongWay.Further.RideCost

/-!
# The box is a reading of the prime families' label, on the source

The only data are a budget of `N` units and an atom `p` of the source (`EntropyNat.Atom p`).
Every count of `1..N` units gives its own record (`EntropyNat.ownRecord`, the owner
`givesItsOwnPrimes`). The bin of one bus (`RideCost.bin_rides`, `bin_law`) is read on those
records through the evaluator tie `factorListC_eq_ownRecord` (a count is unchanged by reversing a
list, and by reading it across the injective `toNat`) and the tie `atom_iff_prime`.

(C1) THE BIN ON THE SOURCE (`bin_rides_own`, `bin_law_own`): over the counts of `1..N` units, the
rides of an atom `p` in their own records add to the one-bus rides `busRides (toNat p) N`, and
`toNat p × (those rides) + busLeft (toNat p) N = N + (those rides)` (nothing subtracted).

(C2) THE BOX FROM THE LABEL (`box_from_label_bin`): at the two-unit atom, the leftovers are the
base-two digits of `N` (`busDigits 2 N`, each below two by `digits_below`): the ones of its binary
name, added. The ones plus the rides of the two-unit atom in the own records of the counts `1..N`
are `N`.

(C3) THE BOX OVER ALL COUNTS (`Physics.BoxFromLabel.box_from_label`): the records of all
counts of `1..m` units, joined (appended), hold the two-unit atom as many times as `m` less the
ones of `m`'s binary name; stated with nothing subtracted.

No definition is introduced. No statement here uses `Classical.choice`.
-/

@[expose] public section

namespace InformationTheory
namespace Physics
namespace BoxFromLabel

open EntropyNat
open TwoReadings (sum sum_congr_mem)
open RideCost (busRides busLeft busDigits bin_rides bin_law bus_digits costs_mem)

/-- a list's count of a count is its count read across `toNat` (`toNat` is injective) -/
theorem count_map_toNat (p : EntropyNat) : ∀ L : List EntropyNat,
    (L.map toNat).count (toNat p) = L.count p
  | [] => rfl
  | a :: L => by
    rw [List.map_cons, List.count_cons, List.count_cons, count_map_toNat p L]
    by_cases h : a = p
    · subst h
      simp
    · have h' : toNat a ≠ toNat p := fun e => h (eq_of_toNat_eq e)
      have h2 : ¬ a.1 = p.1 := fun e => h (Subtype.ext e)
      simp [h', h2]

/-- THE TICKET'S RIDES ARE ITS OWN RECORD'S: for a count of `n ≥ 1` units, the times `toNat p`
occurs in the trial-division list are the times `p` occurs in the count's own record -/
theorem count_factorListC (p : EntropyNat) (n : ℕ) (hn : 0 < n) :
    (factorListC n).count (toNat p) = (ownRecord (ofNat n)).count p := by
  rw [factorListC_eq_ownRecord n hn, List.count_reverse, count_map_toNat]

/-- (C1) THE BIN ON THE SOURCE: over the counts of `1..N` units, the rides of an atom `p` in their
own records add to the one-bus rides -/
theorem bin_rides_own (p : EntropyNat) (hp : Atom p) (N : ℕ) :
    sum (fun n => (ownRecord (ofNat n)).count p) ((List.range N).map Nat.succ) =
      busRides (toNat p) N := by
  rw [← bin_rides ((atom_iff_prime p).1 hp) N]
  exact sum_congr_mem _ _ _ (fun n hn => (count_factorListC p n (costs_mem hn).1).symm)

/-- (C1) THE BIN'S LAW ON THE SOURCE, nothing subtracted:
`toNat p × (the rides of p in the own records of 1..N) + busLeft (toNat p) N = N + (those rides)` -/
theorem bin_law_own (p : EntropyNat) (hp : Atom p) (N : ℕ) :
    toNat p * sum (fun n => (ownRecord (ofNat n)).count p) ((List.range N).map Nat.succ)
      + busLeft (toNat p) N =
      N + sum (fun n => (ownRecord (ofNat n)).count p) ((List.range N).map Nat.succ) := by
  have hpr := (atom_iff_prime p).1 hp
  have h := bin_law hpr N
  rw [RideCost.bin_rides hpr N, ← bin_rides_own p hp N] at h
  obtain ⟨k, hk⟩ : ∃ k, toNat p = k + 1 := ⟨toNat p - 1, by have := hpr.two_le; omega⟩
  rw [hk, Nat.add_sub_cancel] at h
  rw [hk, Nat.add_one_mul, Nat.add_right_comm, h]

/-- the two-unit count is an atom -/
theorem atom_two : Atom (ofNat 2) :=
  (atom_iff_prime (ofNat 2)).2 (by rw [ofNat_toNat]; exact prime_two_C)

/-- (C2) THE BOX FROM THE LABEL: the ones of the binary name of `N` (its base-two digits
`busDigits 2 N`, added) and the rides of the two-unit atom in the own records of the counts of
`1..N` units are `N` -/
theorem box_from_label_bin (N : ℕ) :
    sum (fun d => d) (busDigits 2 N)
      + sum (fun n => (ownRecord (ofNat n)).count (ofNat 2)) ((List.range N).map Nat.succ) = N := by
  have h := bin_law_own (ofNat 2) atom_two N
  rw [ofNat_toNat] at h
  rw [← bus_digits (Nat.le_refl 2) N]
  omega

/-- a count over records joined is the sum of the counts over each record -/
theorem count_flatMap (a : EntropyNat) (f : ℕ → List EntropyNat) : ∀ L : List ℕ,
    (L.flatMap f).count a = sum (fun n => (f n).count a) L
  | [] => rfl
  | x :: L => by
    rw [List.flatMap_cons, List.count_append, count_flatMap a f L]
    rfl

/-- (C3) `Physics.BoxFromLabel.box_from_label`, nothing subtracted: the ones of the binary
name of `m`, and the times the two-unit atom occurs in the records of all counts of `1..m` units
joined, are `m` -/
theorem box_from_label (m : ℕ) :
    sum (fun d => d) (busDigits 2 m)
      + (((List.range m).map Nat.succ).flatMap (fun n => ownRecord (ofNat n))).count (ofNat 2)
      = m := by
  rw [count_flatMap]
  exact box_from_label_bin m

end BoxFromLabel
end Physics
end InformationTheory
