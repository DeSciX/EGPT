-- EGPT — Electronic Graph Paper Theory
-- Copyright (C) 2026 Essam Abadir
-- Licensed under the DeSciX Community Source Code License (DCSL) v1.0.
-- See LICENSE and DeSciX_Community_License_v1.pdf in the repository root.
-- Provided WITHOUT ANY WARRANTY. See the DCSL for details.

module

public import LongWay.Further.StationInstances

/-!
# Planck's cavity read from the top: what one budget pins at each slot of a mode

The only data are the cavity's mode labels `C` (each `≥ 1`) and ONE budget `E`, taken at level
two over the cavity's station `Station.cavity C (E + 1)`: the flip on every record that is on
exactly when the record spends `E` (`budget`).

(C1) LEVEL ONE PINNED. The records the budget occupies are those of weight `E`; their distinct
profiles (`pinned`) are the families the budget pins, and they are the arrangements `states C E`
rearranged (`pinned_perm`); their number is `Ω(C, E)` (`Station.omega_station`, the owner of the
count). The records in one profile are that family's indistinguishable instances, so level zero is
read per family: for mode `i` and slot `j`, `heldFam C E i j` is the number of pinned families that
hold at least `j + 1` slots of mode `i`. It is computed from the budget; no representative record
is chosen.

(C2) WHAT IS PINNED AT A SLOT. For the mode at `i < C.length`, of label `f`:
`heldFam C E i j = Ω(C, E − (j + 1)·f)` when `(j + 1)·f ≤ E` (`heldFam_slot`), and `0` otherwise
(`heldFam_none`): the families holding at least `j + 1` slots of the mode are, with those `j + 1`
slots set aside, the arrangements of the budget `E − (j + 1)·f`. Proved from the count's own
recursion (`OneBudget.sum_states_cons`, `omega_rideSum`, `rideSum_step`, `aboveSum_step`,
`firstRides_step`), for the head mode by the rides above `j` shifted (`slot_head`), for a later mode
by the recursion on the cavity (`rideSum_shift`); `OneBudget.rides_any` is not used.

(C3) THE SLOTS OF A MODE ADD TO ITS RIDES: `ridesOn i C E = Σ_{j < E} heldFam C E i j`
(`slots_rides`; each family `s` is counted once for each slot below `s_i`, and `s_i ≤ E`: the two
stages again). With (C2) this agrees term by term with `OneBudget.rides_any`, which stays the owner
of its statement (`slots_agree`, a corollary of `slots_rides` and `rides_any`).

(C4) THE BOOKS FROM THE TOP: `E · Ω(C, E) = Σ_i fᵢ · Σ_{j < E} heldFam C E i j`
(`energy_from_top`, a corollary of `OneBudget.energy_books` and (C3)).

Whole numbers and lists; identities only; nothing divided.

## Main statements
* `CavityFromTop.budget`, `pinned`, `heldFam`, `pinned_perm`, `heldFam_states` — (C1);
  `perm_cons_erase_c`, `perm_of_nodup_of_mem_iff` (list helpers).
* `CavityFromTop.slot_head`, `rideSum_shift`, `slots_states`, `heldFam_slot`, `heldFam_none` —
  (C2).
* `CavityFromTop.slots_rides`, `slots_agree` — (C3).
* `CavityFromTop.energy_from_top` — (C4).
-/

@[expose] public section

namespace InformationTheory
namespace Physics
namespace CavityFromTop

open TwoReadings (sum sum_map sum_ext sum_perm sum_comm sum_congr_mem sum_const_nsmul)
open PlanckLaw (sumBelow)
open OneBudget (states Omega ridesOn firstRides posRides rideSum rideSum_eq rideSum_below
  rideSum_step aboveSum aboveSum_below aboveSum_step firstRides_below firstRides_step
  sum_states_cons omega_rideSum getD_mem rides_any energy_books states_nodup)
open Station (cavity firsts)

/-! ## (C1) The budget at level two and what it pins -/

/-- (C1) THE CAVITY'S BUDGET AT LEVEL TWO: a flip on every record of the cavity's station with
`E + 1` slots a mode, on exactly the records that spend `E` -/
def budget (C : List ℕ) (E : ℕ) : List Bool → Bool :=
  fun p => (cavity C (E + 1)).lift.weight p == E

/-- (C1) LEVEL ONE PINNED, BY FAMILY: the distinct profiles of the records the budget occupies -/
def pinned (C : List ℕ) (E : ℕ) : List (List ℕ) :=
  firsts (((cavity C (E + 1)).lift.window.filter (budget C E)).map (cavity C (E + 1)).lift.box)

/-- (C1) LEVEL ZERO PINNED, BY FAMILY: for the mode at `i` and its slot `j`, the number of pinned
families that hold at least `j + 1` slots of the mode -/
def heldFam (C : List ℕ) (E i j : ℕ) : ℕ :=
  sum (fun s => cond (Nat.blt j (s.getD i 0)) 1 0) (pinned C E)

/-- a member of a list can be brought to its front (constructive) -/
theorem perm_cons_erase_c {α : Type} [DecidableEq α] (a : α) :
    ∀ M : List α, a ∈ M → M.Perm (a :: M.erase a)
  | [], h => absurd h List.not_mem_nil
  | b :: M, h => by
      cases e : (b == a)
      · rw [List.erase_cons_tail (by rw [e]; exact Bool.false_ne_true)]
        have hb : b ≠ a := beq_eq_false_iff_ne.mp e
        have hM : a ∈ M := by
          rcases List.mem_cons.mp h with h' | h'
          · exact absurd h'.symm hb
          · exact h'
        exact ((perm_cons_erase_c a M hM).cons b).trans (List.Perm.swap a b _)
      · have hb : b = a := beq_iff_eq.mp e
        subst hb
        rw [List.erase_cons_head]

/-- two listings without repeats and with the same members are rearrangements of each other
(constructive: Mathlib's `List.perm_ext_iff_of_nodup` prints `Classical.choice`) -/
theorem perm_of_nodup_of_mem_iff {α : Type} [DecidableEq α] :
    ∀ (L M : List α), L.Nodup → M.Nodup → (∀ x, x ∈ L ↔ x ∈ M) → L.Perm M
  | [], [], _, _, _ => List.Perm.nil
  | [], b :: M, _, _, h => absurd ((h b).2 (List.mem_cons_self ..)) List.not_mem_nil
  | a :: L, M, hL, hM, h => by
      have haM : a ∈ M := (h a).1 (List.mem_cons_self ..)
      have hp := perm_cons_erase_c a M haM
      have hn : (a :: M.erase a).Nodup := hp.nodup_iff.mp hM
      have hnot : a ∉ M.erase a := (List.nodup_cons.mp hn).1
      have hL' := List.nodup_cons.mp hL
      refine ((perm_of_nodup_of_mem_iff L (M.erase a) hL'.2 (List.nodup_cons.mp hn).2
        (fun x => ⟨fun hx => ?_, fun hx => ?_⟩)).cons a).trans hp.symm
      · have hxM : x ∈ a :: M.erase a := hp.mem_iff.mp ((h x).1 (List.mem_cons_of_mem a hx))
        rcases List.mem_cons.mp hxM with e | e
        · subst e; exact absurd hx hL'.1
        · exact e
      · have hxL : x ∈ a :: L := (h x).2 (hp.mem_iff.mpr (List.mem_cons_of_mem a hx))
        rcases List.mem_cons.mp hxL with e | e
        · subst e; exact absurd hx hnot
        · exact e

/-- (C1) THE PINNED FAMILIES ARE THE ARRANGEMENTS: the distinct profiles of the records of weight
`E` are the listing `states C E`, rearranged (labels `≥ 1`). Their number is `Ω(C, E)`:
`Station.omega_station` owns that count. -/
theorem pinned_perm (C : List ℕ) (hpos : ∀ f ∈ C, 1 ≤ f) (E : ℕ) :
    (pinned C E).Perm (states C E) := by
  refine perm_of_nodup_of_mem_iff _ _ (Station.firsts_nodup _) (states_nodup C E)
    (fun s => ⟨fun hs => ?_, fun hs => ?_⟩)
  · obtain ⟨p, hp, rfl⟩ := List.mem_map.1 (Station.mem_firsts hs)
    have hw : (cavity C (E + 1)).lift.weight p = E := of_decide_eq_true (List.mem_filter.1 hp).2
    have := Station.cavity_profile_state C hpos E p
    rwa [hw] at this
  · obtain ⟨p, hp, hb, hw⟩ := Station.cavity_state_profile C E s hs
    exact Station.firsts_mem (List.mem_map.2
      ⟨p, List.mem_filter.2 ⟨hp, by
        show ((cavity C (E + 1)).lift.weight p == E) = true
        rw [hw]; exact decide_eq_true rfl⟩, hb⟩)

/-- (C1) the families held at a slot, read on the listing of the arrangements -/
theorem heldFam_states (C : List ℕ) (hpos : ∀ f ∈ C, 1 ≤ f) (E i j : ℕ) :
    heldFam C E i j = sum (fun s => cond (Nat.blt j (s.getD i 0)) 1 0) (states C E) :=
  sum_perm _ (pinned_perm C hpos E)

/-! ## (C2) What is pinned at a slot -/

theorem cond_blt_if (j k a : ℕ) : cond (Nat.blt j k) a 0 = if j < k then a else 0 := by
  cases h : Nat.blt j k
  · have hn : ¬ j < k := fun hl => by rw [Nat.blt_eq.mpr hl] at h; exact Bool.noConfusion h
    rw [if_neg hn]; rfl
  · rw [if_pos (Nat.blt_eq.mp h)]; rfl

theorem pos_of_mem_posRides {f E k : ℕ} (h : k ∈ posRides f E) : 0 < k := by
  obtain ⟨j, _, e⟩ := List.mem_map.1 (List.mem_filter.1 h).1
  rw [← e]; exact Nat.succ_pos j

/-- (C2) THE HEAD MODE: over the rides `k` of a mode of label `f` at budget `E`, the terms with
`k > j` are the rides of the budget `E − (j + 1)·f`, shifted -/
theorem slot_head {f : ℕ} (hf : 1 ≤ f) (h : ℕ → ℕ) : ∀ j E,
    sum (fun k => if j < k then h (E - k * f) else 0) (firstRides f E)
      = if (j + 1) * f ≤ E then rideSum f h (E - (j + 1) * f) else 0 := by
  intro j
  induction j with
  | zero =>
      intro E
      have hA : sum (fun k => if 0 < k then h (E - k * f) else 0) (firstRides f E)
          = aboveSum f h E := by
        show (if 0 < 0 then h (E - 0 * f) else 0)
            + sum (fun k => if 0 < k then h (E - k * f) else 0) (posRides f E) = _
        rw [if_neg (Nat.lt_irrefl 0), Nat.zero_add]
        exact sum_congr_mem _ _ _ (fun k hk => if_pos (pos_of_mem_posRides hk))
      rw [hA]
      rcases Nat.lt_or_ge E f with hE | hE
      · rw [aboveSum_below h hE, if_neg (by omega)]
      · obtain ⟨e, rfl⟩ := Nat.exists_eq_add_of_le' hE
        rw [aboveSum_step hf, if_pos (by omega), show e + f - (0 + 1) * f = e by omega, rideSum_eq]
  | succ j ih =>
      intro E
      rcases Nat.lt_or_ge E f with hE | hE
      · rw [firstRides_below hE, if_neg (by
          intro hc
          have : f ≤ (j + 1 + 1) * f := Nat.le_mul_of_pos_left f (Nat.succ_pos _)
          omega)]
        show (if j + 1 < 0 then h (E - 0 * f) else 0) + 0 = 0
        rw [if_neg (Nat.not_lt_zero _)]
      · obtain ⟨e, rfl⟩ := Nat.exists_eq_add_of_le' hE
        rw [firstRides_step hf]
        show (if j + 1 < 0 then h (e + f - 0 * f) else 0)
            + sum (fun k => if j + 1 < k then h (e + f - k * f) else 0)
                ((firstRides f e).map Nat.succ) = _
        rw [sum_map, if_neg (Nat.not_lt_zero _), Nat.zero_add]
        have hs : ∀ k, (if j + 1 < k + 1 then h (e + f - (k + 1) * f) else 0)
            = (if j < k then h (e - k * f) else 0) := by
          intro k
          rw [Nat.succ_mul, Nat.add_sub_add_right]
          rcases Nat.lt_or_ge j k with hk | hk
          · rw [if_pos (Nat.succ_lt_succ hk), if_pos hk]
          · rw [if_neg (by omega), if_neg (by omega)]
        rw [sum_ext hs, ih e, Nat.succ_mul (j + 1) f, Nat.add_sub_add_right]
        rcases Nat.lt_or_ge e ((j + 1) * f) with hc | hc
        · rw [if_neg (by omega), if_neg (by omega)]
        · rw [if_pos hc, if_pos (by omega)]

/-- (C2) A LATER MODE: summing over the rides of a mode of label `g` commutes with setting aside
`n` units of the budget -/
theorem rideSum_shift {g : ℕ} (hg : 1 ≤ g) (n : ℕ) (h : ℕ → ℕ) : ∀ E,
    rideSum g (fun e => if n ≤ e then h (e - n) else 0) E
      = if n ≤ E then rideSum g h (E - n) else 0 := by
  intro E
  induction E using Nat.strong_induction_on with
  | _ E ih =>
    rcases Nat.lt_or_ge E g with hE | hE
    · rw [rideSum_below _ hE]
      beta_reduce
      rcases Nat.lt_or_ge E n with hn | hn
      · rw [if_neg (Nat.not_le_of_lt hn), if_neg (Nat.not_le_of_lt hn)]
      · rw [if_pos hn, if_pos hn, rideSum_below _ (by omega : E - n < g)]
    · obtain ⟨e, rfl⟩ := Nat.exists_eq_add_of_le' hE
      rw [rideSum_step hg, ih e (by omega)]
      beta_reduce
      rcases Nat.lt_or_ge e n with hn | hn
      · rw [if_neg (Nat.not_le_of_lt hn), Nat.add_zero]
        rcases Nat.lt_or_ge (e + g) n with hn2 | hn2
        · rw [if_neg (Nat.not_le_of_lt hn2), if_neg (Nat.not_le_of_lt hn2)]
        · rw [if_pos hn2, if_pos hn2, rideSum_below _ (by omega : e + g - n < g)]
      · rw [if_pos (by omega : n ≤ e + g), if_pos hn, if_pos (by omega : n ≤ e + g),
          show e + g - n = (e - n) + g by omega, rideSum_step hg]

/-- (C2) on the listing of the arrangements: the arrangements holding at least `j + 1` slots of the
mode at `i` (label `f`) number `Ω(C, E − (j + 1)·f)` when `(j + 1)·f ≤ E`, and none otherwise -/
theorem slots_states : ∀ (C : List ℕ), (∀ f ∈ C, 1 ≤ f) → ∀ (i : ℕ), i < C.length → ∀ (E j : ℕ),
    sum (fun s => cond (Nat.blt j (s.getD i 0)) 1 0) (states C E)
      = if (j + 1) * C.getD i 0 ≤ E then Omega C (E - (j + 1) * C.getD i 0) else 0
  | [], _, _, h, _, _ => absurd h (Nat.not_lt_zero _)
  | f :: rest, hpos, 0, _, E, j => by
      rw [sum_states_cons]
      refine (sum_ext (g := fun k => if j < k then Omega rest (E - k * f) else 0)
        (fun k => ?_) _).trans ?_
      · show sum (fun _ => cond (Nat.blt j k) (1 : ℕ) 0) (states rest (E - k * f)) = _
        rw [sum_const_nsmul, smul_eq_mul, ← cond_blt_if]
        cases Nat.blt j k
        · exact Nat.mul_zero _
        · exact Nat.mul_one _
      · rw [slot_head (hpos f (List.Mem.head _)) (Omega rest) j E]
        show _ = if (j + 1) * f ≤ E then Omega (f :: rest) (E - (j + 1) * f) else 0
        rw [omega_rideSum]
  | g :: rest, hpos, i + 1, hi, E, j => by
      have hpos' : ∀ x ∈ rest, 1 ≤ x := fun x hx => hpos x (List.Mem.tail g hx)
      have hi' : i < rest.length := Nat.lt_of_succ_lt_succ hi
      rw [sum_states_cons]
      refine (sum_ext (g := fun k => if (j + 1) * rest.getD i 0 ≤ E - k * g
          then Omega rest (E - k * g - (j + 1) * rest.getD i 0) else 0)
        (fun k => slots_states rest hpos' i hi' (E - k * g) j) _).trans ?_
      show rideSum g (fun e => if (j + 1) * rest.getD i 0 ≤ e
          then Omega rest (e - (j + 1) * rest.getD i 0) else 0) E
        = if (j + 1) * rest.getD i 0 ≤ E
          then Omega (g :: rest) (E - (j + 1) * rest.getD i 0) else 0
      rw [rideSum_shift (hpos g (List.Mem.head _)), omega_rideSum]

/-- (C2) WHAT IS PINNED AT A SLOT: for the mode at `i` (label `f`) and `(j + 1)·f ≤ E`, the pinned
families holding at least `j + 1` slots of the mode number `Ω(C, E − (j + 1)·f)` -/
theorem heldFam_slot (C : List ℕ) (hpos : ∀ f ∈ C, 1 ≤ f) (i : ℕ) (hi : i < C.length) (E j : ℕ)
    (h : (j + 1) * C.getD i 0 ≤ E) :
    heldFam C E i j = Omega C (E - (j + 1) * C.getD i 0) := by
  rw [heldFam_states C hpos, slots_states C hpos i hi E j, if_pos h]

/-- (C2) a slot the budget cannot reach is held by no pinned family -/
theorem heldFam_none (C : List ℕ) (hpos : ∀ f ∈ C, 1 ≤ f) (i : ℕ) (hi : i < C.length) (E j : ℕ)
    (h : E < (j + 1) * C.getD i 0) :
    heldFam C E i j = 0 := by
  rw [heldFam_states C hpos, slots_states C hpos i hi E j, if_neg (Nat.not_le_of_lt h)]

/-! ## (C3) The slots of a mode add to its rides -/

theorem sum_cond_length {β : Type} (q : β → Bool) :
    ∀ L : List β, sum (fun x => cond (q x) (1 : ℕ) 0) L = (L.filter q).length
  | [] => rfl
  | x :: L => by
      show cond (q x) 1 0 + sum (fun x => cond (q x) (1 : ℕ) 0) L = _
      cases h : q x
      · rw [List.filter_cons_of_neg (by rw [h]; exact Bool.false_ne_true), sum_cond_length q L]
        exact Nat.zero_add _
      · rw [List.filter_cons_of_pos h, List.length_cons, sum_cond_length q L]
        exact Nat.add_comm _ _

/-- a ride count `k ≤ E` is the number of slots `j < E` below it -/
theorem slots_count (k E : ℕ) (hk : k ≤ E) :
    sum (fun j => cond (Nat.blt j k) (1 : ℕ) 0) (List.range E) = k := by
  rw [sum_cond_length, Station.length_filter_blt]
  omega

/-- (C3) THE SLOTS OF A MODE ADD TO ITS RIDES: the rides on the mode at `i`, added over the
arrangements, are the pinned families held at its slots `j < E`, added -/
theorem slots_rides (C : List ℕ) (hpos : ∀ f ∈ C, 1 ≤ f) (i E : ℕ) :
    ridesOn i C E = sum (fun j => heldFam C E i j) (List.range E) := by
  show sum (fun s => s.getD i 0) (states C E) = sum (fun j => heldFam C E i j) (List.range E)
  refine Eq.trans ?_ (sum_ext (fun j => (heldFam_states C hpos E i j).symm) _)
  refine Eq.trans ?_
    (sum_comm (fun j s => cond (Nat.blt j (s.getD i 0)) (1 : ℕ) 0) (states C E) (List.range E)).symm
  exact sum_congr_mem _ _ _ (fun s hs => (slots_count _ E (Station.states_rides_le C E s hs i)).symm)

/-- (C3) THE AGREEMENT with the owner `OneBudget.rides_any`: the slots of the mode at `i`, added,
are `Σ_{k ≥ 1, k·f ≤ E} Ω(C, E − k·f)`; a corollary of `slots_rides` and `rides_any` -/
theorem slots_agree (C : List ℕ) (hpos : ∀ f ∈ C, 1 ≤ f) (i : ℕ) (hi : i < C.length) (E : ℕ) :
    sum (fun j => heldFam C E i j) (List.range E)
      = sum (fun k => Omega C (E - k * C.getD i 0)) (posRides (C.getD i 0) E) :=
  (slots_rides C hpos i E).symm.trans (rides_any C hpos i hi E)

/-! ## (C4) The books from the top -/

/-- (C4) THE BOOKS FROM THE TOP: `E · Ω(C, E) = Σ_i fᵢ · Σ_{j < E} heldFam C E i j`; a corollary of
`OneBudget.energy_books` and (C3) -/
theorem energy_from_top (C : List ℕ) (hpos : ∀ f ∈ C, 1 ≤ f) (E : ℕ) :
    E * Omega C E
      = sumBelow (fun i => C.getD i 0 * sum (fun j => heldFam C E i j) (List.range E)) C.length :=
  (energy_books C E).symm.trans (congrArg (fun F => sumBelow F C.length)
    (funext fun i => congrArg (C.getD i 0 * ·) (slots_rides C hpos i E)))

end CavityFromTop
end Physics
end InformationTheory
