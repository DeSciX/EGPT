-- EGPT — Electronic Graph Paper Theory
-- Copyright (C) 2026 Essam Abadir
-- Licensed under the DeSciX Community Source Code License (DCSL) v1.0.
-- See LICENSE and DeSciX_Community_License_v1.pdf in the repository root.
-- Provided WITHOUT ANY WARRANTY. See the DCSL for details.

module

public import LongWay.FromTheTop.StationPlanck
public import LongWay.FromTheTop.CavityFromTop

/-!
# Planck's cavity is a case of the station law

The cavity's station `Station.cavity C n` (`n` slots for each mode of `C`, the family of a slot its
mode `[i]`, its weight the mode's label) is uniform by construction (`cavity_uniform`, a proof, no
hypothesis). So the station law of `Entropy/StationPlanck` holds for it and for every level of its
tower with nothing assumed (`cavity_pinned_iff`, `cavity_heldFam_slot`, `cavity_books`,
`cavity_tower_*`).

(G7) THE AGREEMENT with `CavityFromTop`, whose statements stay where they are: the station's budget,
pinned families and slots ARE the cavity's (`budget_eq`, `pinned_eq`, `heldFam_eq`, `rides_eq`; the
mode at `i` is the family `[i]`, its entry the profile's `i`-th entry, `entry_cavity`). Setting
`j + 1` slots of a mode aside leaves a station whose arrangements at the smaller budget number
`Ω(C, E)` (`drop_count`), a corollary of the general slot law and `CavityFromTop.heldFam_slot`.

Lists and whole numbers; identities only.
-/

@[expose] public section

namespace InformationTheory
namespace Physics
namespace CavityIsStation

open TwoReadings (sum sum_flatMap sum_congr_mem sum_perm)
open Station (cavity cavity_fams firsts_nodup count_block sum_range getD_map_range)
open PlanckLaw (single_lt)

/-- (U3b) THE CAVITY IS UNIFORM, by construction: two slots of one mode weigh its label -/
theorem cavity_uniform (C : List ℕ) (n : ℕ) :
    ∀ a ∈ (cavity C n).window, ∀ b ∈ (cavity C n).window,
      (cavity C n).box a = (cavity C n).box b → (cavity C n).weight a = (cavity C n).weight b :=
  fun a _ b _ e => by
    show C.getD a.1 0 = C.getD b.1 0
    rw [List.head_eq_of_cons_eq e]

theorem nat_beq_symm (a b : ℕ) : Nat.beq a b = Nat.beq b a := by
  cases h : Nat.beq b a
  · cases h2 : Nat.beq a b
    · rfl
    · rw [Nat.eq_of_beq_eq_true h2, Nat.beq_refl] at h; exact Bool.noConfusion h
  · rw [Nat.eq_of_beq_eq_true h, Nat.beq_refl]

/-- the mode at `i` has `n` slots -/
theorem cavity_size (C : List ℕ) (n i : ℕ) (hi : i < C.length) : (cavity C n).size [i] = n := by
  show sum (fun a : ℕ × ℕ => cond ([a.1] == [i]) (1 : ℕ) 0)
    ((List.range C.length).flatMap fun i' => (List.range n).map fun j => (i', j)) = n
  rw [sum_flatMap]
  refine (sum_congr_mem _ (fun i' => cond (Nat.beq i i') n 0) _ (fun i' _ => ?_)).trans ?_
  · refine (count_block C n i i' _ (fun a ha => ?_)).trans ?_
    · obtain ⟨j, _, e⟩ := List.mem_map.mp ha
      rw [← e]
    · rw [List.length_map, List.length_range, nat_beq_symm]
  · rw [sum_range]
    exact single_lt i C.length hi n

/-- the mode at `i` weighs its label -/
theorem cavity_famWeight (C : List ℕ) (n i : ℕ) (hi : i < C.length) :
    (cavity C (n + 1)).famWeight [i] = C.getD i 0 :=
  (cavity C (n + 1)).famWeight_of_mem (cavity_uniform C (n + 1)) (a := (i, 0))
    (List.mem_flatMap.2 ⟨i, List.mem_range.2 hi, List.mem_map.2 ⟨0, List.mem_range.2 (Nat.succ_pos n), rfl⟩⟩)

/-! ## The law at the cavity and at every level of its tower, no hypothesis -/

/-- (G2) at the cavity -/
theorem cavity_pinned_iff (C : List ℕ) (n E : ℕ) (s : List ℕ) :
    s ∈ (cavity C n).pinned E ↔ s.length = (cavity C n).fams.length
      ∧ (∀ F ∈ (cavity C n).fams, (cavity C n).entry s F ≤ (cavity C n).size F)
      ∧ sum (fun F => (cavity C n).entry s F • (cavity C n).famWeight F) (cavity C n).fams = E :=
  (cavity C n).pinned_iff (cavity_uniform C n) E s

/-- (G3) at the cavity -/
theorem cavity_heldFam_slot (C : List ℕ) (n : ℕ) (F : List ℕ) (j : ℕ) (hj : j < (cavity C n).size F)
    (E : ℕ) :
    (cavity C n).heldFam (E + (j + 1) • (cavity C n).famWeight F) F j
      = (((cavity C n).drop F (j + 1)).pinned E).length :=
  (cavity C n).heldFam_slot (cavity_uniform C n) F j hj E

/-- (G5) at the cavity -/
theorem cavity_books (C : List ℕ) (n E : ℕ) :
    ((cavity C n).pinned E).length • E
      = sum (fun F => (cavity C n).rides E F • (cavity C n).famWeight F) (cavity C n).fams :=
  (cavity C n).books (cavity_uniform C n) E

/-- (G6')(i) at every level of the cavity's tower -/
theorem cavity_tower_family_weight (C : List ℕ) (n m : ℕ) :
    ∀ p ∈ ((cavity C n).tower m).window,
      ((cavity C n).tower m).weight p = ((cavity C n).tower m).famWeight (((cavity C n).tower m).box p) :=
  (cavity C n).tower_family_weight (cavity_uniform C n) m

/-- (G6')(ii) at every level of the cavity's tower: level `m + 1` read from above -/
theorem cavity_tower_family_pinned (C : List ℕ) (n m : ℕ) (Φ : List ℕ)
    (hΦ : Φ ∈ ((cavity C n).tower (m + 1)).fams) :
    Φ ∈ ((cavity C n).tower m).pinned (((cavity C n).tower (m + 1)).famWeight Φ) :=
  (cavity C n).tower_family_pinned (cavity_uniform C n) m Φ hΦ

/-- (G6')(iii) at every level of the cavity's tower -/
theorem cavity_tower_pinned_iff_family (C : List ℕ) (n m e : ℕ) (Φ : List ℕ) :
    Φ ∈ ((cavity C n).tower m).pinned e
      ↔ Φ ∈ ((cavity C n).tower (m + 1)).fams.filter
          (fun Ψ => decide (((cavity C n).tower (m + 1)).famWeight Ψ = e)) :=
  (cavity C n).tower_pinned_iff_family (cavity_uniform C n) m e Φ

/-- (G3) at every level of the cavity's tower -/
theorem cavity_tower_heldFam_slot (C : List ℕ) (n m : ℕ) (F : List ℕ) (j : ℕ)
    (hj : j < ((cavity C n).tower m).size F) (E : ℕ) :
    ((cavity C n).tower m).heldFam (E + (j + 1) • ((cavity C n).tower m).famWeight F) F j
      = ((((cavity C n).tower m).drop F (j + 1)).pinned E).length :=
  ((cavity C n).tower m).heldFam_slot
    (((cavity C n).tower m).uniform_of_family_weight (cavity_tower_family_weight C n m)) F j hj E

/-- (G5) at every level of the cavity's tower -/
theorem cavity_tower_books (C : List ℕ) (n m E : ℕ) :
    (((cavity C n).tower m).pinned E).length • E
      = sum (fun F => ((cavity C n).tower m).rides E F • ((cavity C n).tower m).famWeight F)
          ((cavity C n).tower m).fams :=
  ((cavity C n).tower m).books
    (((cavity C n).tower m).uniform_of_family_weight (cavity_tower_family_weight C n m)) E

/-! ## (G7) The agreement with `CavityFromTop` -/

/-- the station's budget is the cavity's budget -/
theorem budget_eq (C : List ℕ) (E : ℕ) : (cavity C (E + 1)).budget E = CavityFromTop.budget C E :=
  funext fun p => by
    show decide ((cavity C (E + 1)).lift.weight p = E) = ((cavity C (E + 1)).lift.weight p == E)
    cases h : ((cavity C (E + 1)).lift.weight p == E)
    · exact decide_eq_false (beq_eq_false_iff_ne.mp h)
    · exact decide_eq_true (beq_iff_eq.mp h)

/-- (G7) the station's pinned families are the cavity's -/
theorem pinned_eq (C : List ℕ) (E : ℕ) : (cavity C (E + 1)).pinned E = CavityFromTop.pinned C E :=
  congrArg (fun b => Station.firsts (((cavity C (E + 1)).lift.window.filter b).map
    (cavity C (E + 1)).lift.box)) (budget_eq C E)

/-- the entry of a profile at the mode `[i]` is its `i`-th entry -/
theorem entry_cavity (C : List ℕ) (n : ℕ) (s : List ℕ) (hs : s.length = C.length) (i : ℕ) :
    (cavity C (n + 1)).entry s [i] = s.getD i 0 := by
  have hf := cavity_fams C n
  have hm := Station.map_entryOn (cavity C (n + 1)).fams s (firsts_nodup _)
    (by rw [hf, List.length_map, List.length_range, hs])
  show Station.entryOn (cavity C (n + 1)).fams s [i] = s.getD i 0
  rcases Nat.lt_or_ge i C.length with hi | hi
  · have hl : (cavity C (n + 1)).fams.map (Station.entryOn (cavity C (n + 1)).fams s)
        = (List.range C.length).map (fun i => Station.entryOn (cavity C (n + 1)).fams s [i]) := by
      rw [hf, List.map_map]
      rfl
    rw [← getD_map_range (fun i => Station.entryOn (cavity C (n + 1)).fams s [i]) hi, ← hl, hm]
  · rw [Station.entryOn_not_mem _ _ _ (by
      rw [hf]
      intro h
      obtain ⟨k, hk, e⟩ := List.mem_map.1 h
      have : k = i := List.head_eq_of_cons_eq e
      rw [this] at hk
      exact absurd (List.mem_range.1 hk) (Nat.not_lt.2 hi)), List.getD_eq_getElem?_getD, List.getElem?_eq_none (by omega)]
    rfl

theorem pinned_length (C : List ℕ) (E : ℕ) (s : List ℕ) (hs : s ∈ (cavity C (E + 1)).pinned E) :
    s.length = C.length := by
  obtain ⟨p, _, rfl, _⟩ := ((cavity C (E + 1)).mem_pinned E s).1 hs
  exact Station.cavity_profile_length C E p

/-- (G7) the station's slots are the cavity's: at every mode `i` and slot `j` -/
theorem heldFam_eq (C : List ℕ) (E i j : ℕ) :
    (cavity C (E + 1)).heldFam E [i] j = CavityFromTop.heldFam C E i j := by
  show sum (fun s => cond (Nat.blt j ((cavity C (E + 1)).entry s [i])) (1 : ℕ) 0)
      ((cavity C (E + 1)).pinned E)
    = sum (fun s => cond (Nat.blt j (s.getD i 0)) (1 : ℕ) 0) (CavityFromTop.pinned C E)
  rw [← pinned_eq]
  exact sum_congr_mem _ _ _ (fun s hs => by rw [entry_cavity C E s (pinned_length C E s hs) i])

/-- (G7) the station's rides on the mode `[i]` are the cavity's rides (labels `≥ 1`) -/
theorem rides_eq (C : List ℕ) (hpos : ∀ f ∈ C, 1 ≤ f) (E i : ℕ) :
    (cavity C (E + 1)).rides E [i] = OneBudget.ridesOn i C E := by
  show sum (fun s => (cavity C (E + 1)).entry s [i]) ((cavity C (E + 1)).pinned E)
    = sum (fun s => s.getD i 0) (OneBudget.states C E)
  rw [sum_congr_mem _ (fun s => s.getD i 0) _ (fun s hs => entry_cavity C E s (pinned_length C E s hs) i),
    pinned_eq]
  exact sum_perm _ (CavityFromTop.pinned_perm C hpos E)

/-- (G7) SETTING SLOTS ASIDE: with `j + 1` slots of the mode at `i` (label `f`) set aside, the
cavity at the budget `E + (j + 1)·f` leaves a station whose arrangements at `E` number `Ω(C, E)` -/
theorem drop_count (C : List ℕ) (hpos : ∀ f ∈ C, 1 ≤ f) (i : ℕ) (hi : i < C.length) (E j : ℕ) :
    (((cavity C (E + (j + 1) * C.getD i 0 + 1)).drop [i] (j + 1)).pinned E).length
      = OneBudget.Omega C E := by
  have hf1 : 1 ≤ C.getD i 0 := by
    rw [List.getD_eq_getElem?_getD, List.getElem?_eq_getElem hi]
    exact hpos _ (List.getElem_mem hi)
  have hle : j + 1 ≤ (j + 1) * C.getD i 0 := Nat.le_mul_of_pos_right (j + 1) hf1
  have hsize : j < (cavity C (E + (j + 1) * C.getD i 0 + 1)).size [i] := by
    rw [cavity_size C _ i hi]; omega
  have h3 := cavity_heldFam_slot C (E + (j + 1) * C.getD i 0 + 1) [i] j hsize E
  rw [cavity_famWeight C _ i hi, smul_eq_mul, heldFam_eq,
    CavityFromTop.heldFam_slot C hpos i hi _ j (Nat.le_add_left _ _), Nat.add_sub_cancel] at h3
  exact h3.symm

end CavityIsStation
end Physics
end InformationTheory
