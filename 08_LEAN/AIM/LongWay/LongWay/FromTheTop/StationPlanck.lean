-- EGPT — Electronic Graph Paper Theory
-- Copyright (C) 2026 Essam Abadir
-- Licensed under the DeSciX Community Source Code License (DCSL) v1.0.
-- See LICENSE and DeSciX_Community_License_v1.pdf in the repository root.
-- Provided WITHOUT ANY WARRANTY. See the DCSL for details.

module

public import LongWay.FromTheTop.StationFromTop
public import LongWay.Further.StationInstances
public import LongWay.Source.CountPrice

/-!
# Planck's law from the top, for every station, at every level

The data are a station `S` and ONE budget `E` taken one level up: the flip on every record of the
window that is on exactly when the record weighs `E` (`budget`). Everything else is computed from
them: the families the budget pins (`pinned`, the distinct profiles of the records it occupies),
what it pins at slot `j` of a family `F` (`heldFam`), a family's rides (`rides`), and the station
with the first `k` units of `F` set aside (`drop`).

A NON-UNIFORM STATION IS NOT A SEPARATE CASE. It is read through its finest partition, every
position of the window its own family (`finest`), where uniformity holds by proof
(`finest_uniform`), and a coarser family is the sum of its parts (conditional additivity:
`StationFromTop.two_stages_family` for counts, `two_stages_family_weight` for weights). At the
finest reading the law is (U1) (`held_finest`): what the budget `E + w` pins at a position of weight
`w` is the count of the records of weight `E` with that position left out, for ANY station, with
nothing assumed; the books follow from `StationFromTop.two_stages`.

(G2) THE PINNED FAMILIES ARE THE ARRANGEMENTS (`pinned_iff`): a profile is pinned at `E` exactly when
each entry is at most its family's size and the entries times the families' weights add to `E`.
(G3) WHAT IS PINNED AT A SLOT (`heldFam_slot`, `heldFam_none`): the families holding more than `j`
units of `F` at the budget `E + (j + 1) • w` are the arrangements at `E` of the station with the first
`j + 1` units of `F` set aside. (G4) THE SLOTS ADD TO THE RIDES (`slots_rides`). (G5) THE BOOKS
(`books`). These carry the station's uniformity as an inline hypothesis and are the internal
lemmas; every main statement discharges it by proof: at the finest reading (`finest_*`), at the
cavity (`Physics.CavityIsStation`), and one level up through (G6').

(G6') EVERY FAMILY ONE LEVEL UP IS A BUDGET ONE LEVEL DOWN, read from the upper station `S.lift`:
every record weighs its family's weight (`lift_family_weight`), every family of `S.lift` is pinned
by its own weight one level down (`lift_family_pinned`), and the arrangements pinned at `e` are
exactly the families of `S.lift` of weight `e` (`pinned_iff_lift_family`, `pinned_length_lift`). So
the upper level's modes ARE the lower level's arrangements, each mode's label a lower budget, and
the law applies one level up (`lift_pinned_iff`, `lift_heldFam_slot`, `lift_books_from_top`). For the
tower each level is read from the level above it (`tower_family_weight`, the well-definedness of
the reading down, and `tower_family_pinned`, `tower_pinned_iff_family`).

(G8) WEIGHTS AT LEVEL ONE: the law at weights `ConstructibleLog`, prices of counts, whose values
are objects of `Nat_L 1` (`levelOne`, `levelOne_price`).

Lists, whole numbers and an additive (cancellative) commutative monoid of weights; identities
only; nothing divided.
-/

@[expose] public section

namespace InformationTheory
namespace Station

open TwoReadings (sum sum_append sum_map sum_add sum_ext sum_congr_mem sum_zero_mem sum_comm
  sum_const_nsmul)
open TwoStages (allAddr allAddr_length)
open Records (records_complete_of_length mem_records)
open Physics.GridRotation (sum_filter_cond)
open Physics.RideCost (sum_smul_const)

variable {α : Type} {M : Type}

/-! ## (G1) The budget and what it pins, all computed -/

/-- the entry at the family `F` of a profile read against the listing of families `L`: the entry
standing at `F`'s place, `0` when `F` is not listed -/
def entryOn : List (List ℕ) → List ℕ → List ℕ → ℕ
  | G :: Gs, k :: ks, F => cond (G == F) k (entryOn Gs ks F)
  | _, _, _ => 0

/-- (G1) the entry at the family `F` of a profile of the station (read by label, not by list
position) -/
def entry (S : Station α M) (s F : List ℕ) : ℕ := entryOn S.fams s F

/-- the weight of the family `F`: the weight of its first unit in the window (`0` if absent) -/
def famWeight [AddCommMonoid M] (S : Station α M) (F : List ℕ) : M :=
  sum S.weight ((S.window.filter fun a => S.box a == F).take 1)

/-- a window with its first `k` units of the family `F` left out -/
def dropFirst (box : α → List ℕ) (F : List ℕ) : List α → ℕ → List α
  | [], _ => []
  | a :: L, 0 => a :: L
  | a :: L, k + 1 => cond (box a == F) (dropFirst box F L k) (a :: dropFirst box F L (k + 1))

/-- (G1) the station with the first `k` units of the family `F` set aside -/
def drop (S : Station α M) (F : List ℕ) (k : ℕ) : Station α M :=
  S.on (dropFirst S.box F S.window k)

section Budget
variable [AddCommMonoid M] [DecidableEq M]

/-- (G1) THE BUDGET one level up: a flip on every record of the window, on exactly when the record
weighs `E` -/
def budget (S : Station α M) (E : M) : List Bool → Bool := fun p => decide (S.lift.weight p = E)

/-- (G1) the families the budget pins: the distinct profiles of the records it occupies -/
def pinned (S : Station α M) (E : M) : List (List ℕ) :=
  firsts ((S.lift.window.filter (S.budget E)).map S.lift.box)

/-- (G1) what the budget pins at slot `j` of the family `F`: the pinned families holding more than
`j` units of `F` -/
def heldFam (S : Station α M) (E : M) (F : List ℕ) (j : ℕ) : ℕ :=
  sum (fun s => cond (Nat.blt j (S.entry s F)) 1 0) (S.pinned E)

/-- (G1) the rides on the family `F`: the pinned families' entries at `F`, added -/
def rides (S : Station α M) (E : M) (F : List ℕ) : ℕ := sum (fun s => S.entry s F) (S.pinned E)

end Budget

/-! ## Reading a profile at a family -/

theorem entryOn_not_mem : ∀ (L : List (List ℕ)) (s F : List ℕ), F ∉ L → entryOn L s F = 0
  | [], _, _, _ => rfl
  | _ :: _, [], _, _ => rfl
  | G :: L, k :: s, F, h => by
      have hGF : (G == F) = false :=
        beq_eq_false_iff_ne.mpr (fun e => h (by rw [← e]; exact List.mem_cons_self ..))
      show cond (G == F) k (entryOn L s F) = 0
      rw [hGF]
      exact entryOn_not_mem L s F (fun h' => h (List.mem_cons_of_mem G h'))

theorem entryOn_map_mem (g : List ℕ → ℕ) : ∀ (L : List (List ℕ)) (F : List ℕ), F ∈ L →
    entryOn L (L.map g) F = g F
  | [], _, h => absurd h List.not_mem_nil
  | G :: L, F, h => by
      show cond (G == F) (g G) (entryOn L (L.map g) F) = g F
      cases e : (G == F)
      · have hne : G ≠ F := beq_eq_false_iff_ne.mp e
        have hF : F ∈ L := by
          rcases List.mem_cons.mp h with h' | h'
          · exact absurd h'.symm hne
          · exact h'
        exact entryOn_map_mem g L F hF
      · show g G = g F
        rw [beq_iff_eq.mp e]

/-- a profile listed against families without repeats is the listing of its entries -/
theorem map_entryOn : ∀ (L : List (List ℕ)) (s : List ℕ), L.Nodup → s.length = L.length →
    L.map (entryOn L s) = s
  | [], [], _, _ => rfl
  | [], _ :: _, _, h => absurd h (Nat.succ_ne_zero _)
  | _ :: _, [], _, h => absurd h.symm (Nat.succ_ne_zero _)
  | G :: L, k :: s, hL, h => by
      have hG := List.nodup_cons.mp hL
      show cond (G == G) k (entryOn L s G) :: L.map (fun F => cond (G == F) k (entryOn L s F))
        = k :: s
      rw [beq_self_list G]
      refine congrArg (k :: ·) ((List.map_congr_left (fun F hF => ?_)).trans
        (map_entryOn L s hG.2 (Nat.succ.inj h)))
      have hne : (G == F) = false :=
        beq_eq_false_iff_ne.mpr (fun e => hG.1 (by rw [e]; exact hF))
      show cond (G == F) k (entryOn L s F) = entryOn L s F
      rw [hne]; rfl

theorem beq_symm_list (x y : List ℕ) : (x == y) = (y == x) := by
  cases h : (y == x)
  · exact beq_eq_false_iff_ne.mpr (fun e => beq_eq_false_iff_ne.mp h e.symm)
  · exact beq_iff_eq.mpr (beq_iff_eq.mp h).symm

theorem mem_fams (S : Station α M) {a : α} (ha : a ∈ S.window) : S.box a ∈ S.fams :=
  firsts_mem (List.mem_map_of_mem ha)

theorem count_cons (S : Station α M) (G : List ℕ) (a : α) (l : List α) :
    S.count G (a :: l) = cond (S.box a == G) 1 0 + S.count G l := rfl

theorem count_zero_of_ne (S : Station α M) (F : List ℕ) (l : List α)
    (h : ∀ a ∈ l, S.box a ≠ F) : S.count F l = 0 := by
  show sum (fun a => cond (S.box a == F) (1 : ℕ) 0) l = 0
  exact sum_zero_mem _ l (fun a ha => by rw [beq_eq_false_iff_ne.mpr (h a ha)]; rfl)

theorem mem_fams_of_count_pos (S : Station α M) (F : List ℕ) (l : List α)
    (hl : ∀ a ∈ l, a ∈ S.window) (h : 0 < S.count F l) : F ∈ S.fams := by
  rw [count_eq_length] at h
  obtain ⟨a, ha⟩ := List.exists_mem_of_length_pos h
  have ha' := List.mem_filter.mp ha
  rw [← beq_iff_eq.mp ha'.2]
  exact S.mem_fams (hl a ha'.1)

theorem count_le_of_sublist (S : Station α M) (F : List ℕ) {l L : List α} (h : l.Sublist L) :
    S.count F l ≤ S.count F L := by
  rw [count_eq_length, count_eq_length]
  exact (h.filter _).length_le

/-- a lifted record's profile, read at the family `F`, is the count of the occupied units of `F` -/
theorem entry_box [AddCommMonoid M] (S : Station α M) (p : List Bool) (F : List ℕ) :
    S.entry (S.lift.box p) F = S.count F (occ S.window p) := by
  show entryOn S.fams (S.fams.map fun G => S.count G (occ S.window p)) F = _
  rcases Decidable.em (F ∈ S.fams) with hF | hF
  · exact entryOn_map_mem _ _ F hF
  · rw [entryOn_not_mem _ _ F hF]
    exact (count_zero_of_ne S F _ (fun a ha e =>
      hF (by rw [← e]; exact S.mem_fams (mem_occ _ _ a ha)))).symm

/-! ## The weight regrouped by family -/

theorem sum_miss_list {N : Type} [AddCommMonoid N] (w : List ℕ → N) (x : List ℕ)
    (L : List (List ℕ)) (h : x ∉ L) : sum (fun G => cond (x == G) (1 : ℕ) 0 • w G) L = 0 :=
  sum_zero_mem _ L (fun G hG => by
    rw [beq_eq_false_iff_ne.mpr (fun e => h (by rw [e]; exact hG))]
    exact zero_nsmul _)

theorem sum_hit_list {N : Type} [AddCommMonoid N] (w : List ℕ → N) (x : List ℕ) :
    ∀ L : List (List ℕ), L.Nodup → x ∈ L → sum (fun G => cond (x == G) (1 : ℕ) 0 • w G) L = w x
  | [], _, h => absurd h List.not_mem_nil
  | y :: L, hL, h => by
      have hL' := List.nodup_cons.mp hL
      show cond (x == y) 1 0 • w y + sum (fun G => cond (x == G) (1 : ℕ) 0 • w G) L = w x
      cases e : (x == y)
      · have hx : x ∈ L := by
          rcases List.mem_cons.mp h with h' | h'
          · exact absurd h' (beq_eq_false_iff_ne.mp e)
          · exact h'
        rw [sum_hit_list w x L hL'.2 hx]
        show (0 : ℕ) • w y + w x = w x
        rw [zero_nsmul, zero_add]
      · have hxy : x = y := beq_iff_eq.mp e
        subst hxy
        rw [sum_miss_list w x L hL'.1, add_zero]
        exact one_nsmul _

/-- THE WEIGHT REGROUPED BY FAMILY: over a listing `L` of labels without repeats that holds every
unit's family, and a reading `w` of a family that is each unit's weight, a list's weight is its
count in each family times that family's weight, added -/
theorem sum_weight_regroup [AddCommMonoid M] (S : Station α M) (L : List (List ℕ)) (hL : L.Nodup)
    (w : List ℕ → M) : ∀ l : List α, (∀ a ∈ l, S.box a ∈ L) →
    (∀ a ∈ l, S.weight a = w (S.box a)) → sum S.weight l = sum (fun G => S.count G l • w G) L
  | [], _, _ => by
      show (0 : M) = _
      exact (sum_zero_mem _ L (fun G _ => zero_nsmul (w G))).symm
  | a :: l, hc, hw => by
      have ih := sum_weight_regroup S L hL w l (fun b hb => hc b (List.mem_cons_of_mem a hb))
        (fun b hb => hw b (List.mem_cons_of_mem a hb))
      show S.weight a + sum S.weight l
        = sum (fun G => (cond (S.box a == G) 1 0 + S.count G l) • w G) L
      rw [show sum (fun G => (cond (S.box a == G) 1 0 + S.count G l) • w G) L
          = sum (fun G => cond (S.box a == G) 1 0 • w G + S.count G l • w G) L
          from sum_ext (fun G => add_nsmul (w G) _ _) L, sum_add, ← ih,
        sum_hit_list w (S.box a) L hL (hc a (List.mem_cons_self ..)),
        hw a (List.mem_cons_self ..)]

/-! ## The record that occupies the first entries of each family -/

/-- the record over a window that occupies, of each family `G`, its first `c G` units -/
def fill (box : α → List ℕ) : List α → (List ℕ → ℕ) → List Bool
  | [], _ => []
  | a :: L, c => Nat.blt 0 (c (box a)) :: fill box L (fun G => cond (G == box a) (c G - 1) (c G))

theorem fill_length (box : α → List ℕ) : ∀ (L : List α) (c : List ℕ → ℕ),
    (fill box L c).length = L.length
  | [], _ => rfl
  | _ :: L, _ => congrArg (· + 1) (fill_length box L _)

theorem occ_true (a : α) (L : List α) (p : List Bool) : occ (a :: L) (true :: p) = a :: occ L p :=
  rfl

theorem occ_false (a : α) (L : List α) (p : List Bool) : occ (a :: L) (false :: p) = occ L p :=
  rfl

theorem count_fill (S : Station α M) (G : List ℕ) : ∀ (L : List α) (c : List ℕ → ℕ),
    S.count G (occ L (fill S.box L c)) = min (c G) (S.count G L)
  | [], c => (Nat.min_zero (c G)).symm
  | a :: L, c => by
      have ih : S.count G (occ L (fill S.box L fun G' => cond (G' == S.box a) (c G' - 1) (c G')))
          = min (cond (G == S.box a) (c G - 1) (c G)) (S.count G L) := count_fill S G L _
      rw [show fill S.box (a :: L) c = Nat.blt 0 (c (S.box a))
          :: fill S.box L (fun G' => cond (G' == S.box a) (c G' - 1) (c G')) from rfl,
        count_cons S G a L, beq_symm_list (S.box a) G]
      cases hb : Nat.blt 0 (c (S.box a))
      · have h0 : ¬ 0 < c (S.box a) := fun hl => by
          rw [Nat.blt_eq.mpr hl] at hb; exact Bool.noConfusion hb
        rw [occ_false, ih]
        cases e : (G == S.box a)
        · show min (c G) (S.count G L) = min (c G) (0 + S.count G L)
          omega
        · rw [beq_iff_eq.mp e] at ⊢
          show min (c (S.box a) - 1) (S.count (S.box a) L) = min (c (S.box a)) (1 + S.count (S.box a) L)
          omega
      · have h1 : 0 < c (S.box a) := Nat.blt_eq.mp hb
        rw [occ_true, count_cons, ih, beq_symm_list (S.box a) G]
        cases e : (G == S.box a)
        · show 0 + min (c G) (S.count G L) = min (c G) (0 + S.count G L)
          omega
        · rw [beq_iff_eq.mp e] at ⊢
          show 1 + min (c (S.box a) - 1) (S.count (S.box a) L)
            = min (c (S.box a)) (1 + S.count (S.box a) L)
          omega

/-! ## (G2) The pinned families are the arrangements -/

section Pinned
variable [AddCommMonoid M] [DecidableEq M]

theorem mem_pinned (S : Station α M) (E : M) (s : List ℕ) :
    s ∈ S.pinned E ↔ ∃ p ∈ S.lift.window, S.lift.box p = s ∧ S.lift.weight p = E := by
  constructor
  · intro hs
    obtain ⟨p, hp, rfl⟩ := List.mem_map.1 (mem_firsts hs)
    obtain ⟨hp1, hp2⟩ := List.mem_filter.1 hp
    exact ⟨p, hp1, rfl, of_decide_eq_true (show decide (S.lift.weight p = E) = true from hp2)⟩
  · rintro ⟨p, hp, rfl, hw⟩
    exact firsts_mem (List.mem_map.2 ⟨p, List.mem_filter.2
      ⟨hp, show decide (S.lift.weight p = E) = true from decide_eq_true hw⟩, rfl⟩)

/-- a pinned family holds no more units of a family than the window has -/
theorem entry_le_size (S : Station α M) (E : M) (s : List ℕ) (hs : s ∈ S.pinned E) (F : List ℕ) :
    S.entry s F ≤ S.size F := by
  obtain ⟨p, _, rfl, _⟩ := (S.mem_pinned E s).1 hs
  rw [entry_box]
  exact S.count_le_of_sublist F (occ_sublist _ _)

/-- (G2), over any listing `L` of labels without repeats holding every family, with any reading `w`
of a family that is each unit's weight (the internal form) -/
theorem pinned_iff_on (S : Station α M) (L : List (List ℕ)) (hL : L.Nodup)
    (hcov : ∀ a ∈ S.window, S.box a ∈ L) (w : List ℕ → M)
    (hw : ∀ a ∈ S.window, S.weight a = w (S.box a)) (E : M) (s : List ℕ) :
    s ∈ S.pinned E ↔ s.length = S.fams.length ∧ (∀ F ∈ S.fams, S.entry s F ≤ S.size F)
      ∧ sum (fun F => S.entry s F • w F) L = E := by
  rw [mem_pinned]
  constructor
  · rintro ⟨p, _, rfl, hwt⟩
    refine ⟨List.length_map _, fun F _ => ?_, ?_⟩
    · rw [entry_box]; exact S.count_le_of_sublist F (occ_sublist _ _)
    · rw [← hwt]
      show _ = sum S.weight (occ S.window p)
      rw [sum_weight_regroup S L hL w _ (fun a ha => hcov a (mem_occ _ _ a ha))
        (fun a ha => hw a (mem_occ _ _ a ha))]
      exact sum_ext (fun F => by rw [entry_box]) L
  · rintro ⟨hlen, hle, hwt⟩
    refine ⟨fill S.box S.window (S.entry s),
      records_complete_of_length _ _ (fill_length _ _ _), ?_, ?_⟩
    · show S.fams.map (fun F => S.count F (occ S.window (fill S.box S.window (S.entry s)))) = s
      refine Eq.trans ?_ (map_entryOn S.fams s (firsts_nodup _) hlen)
      refine List.map_congr_left (fun F hF => ?_)
      rw [count_fill]; exact Nat.min_eq_left (hle F hF)
    · rw [← hwt]
      show sum S.weight (occ S.window (fill S.box S.window (S.entry s))) = _
      rw [sum_weight_regroup S L hL w _ (fun a ha => hcov a (mem_occ _ _ a ha))
        (fun a ha => hw a (mem_occ _ _ a ha))]
      refine sum_ext (fun F => ?_) L
      rw [count_fill]
      rcases Decidable.em (F ∈ S.fams) with hF | hF
      · rw [Nat.min_eq_left (show S.entry s F ≤ S.count F S.window from hle F hF)]
      · show min (entryOn S.fams s F) _ • w F = entryOn S.fams s F • w F
        rw [entryOn_not_mem _ _ F hF, Nat.zero_min]

end Pinned

/-- a family's weight is the weight of each of its units, when every unit of the family weighs the
same as the unit `a` -/
theorem famWeight_of_mem_of [AddCommMonoid M] (S : Station α M) {a : α} (ha : a ∈ S.window)
    (h : ∀ b ∈ S.window, S.box b = S.box a → S.weight b = S.weight a) :
    S.famWeight (S.box a) = S.weight a := by
  show sum S.weight ((S.window.filter fun x => S.box x == S.box a).take 1) = S.weight a
  have hmem : a ∈ S.window.filter (fun x => S.box x == S.box a) :=
    List.mem_filter.2 ⟨ha, beq_self_list _⟩
  generalize hl : S.window.filter (fun x => S.box x == S.box a) = l at hmem
  cases l with
  | nil => exact absurd hmem List.not_mem_nil
  | cons b rest =>
      have hb : b ∈ S.window.filter (fun x => S.box x == S.box a) := by
        rw [hl]; exact List.mem_cons_self ..
      obtain ⟨hbw, hbb⟩ := List.mem_filter.1 hb
      show S.weight b + 0 = S.weight a
      rw [add_zero]
      exact h b hbw (beq_iff_eq.mp hbb)

/-- under the station's uniformity, a unit weighs its family's weight -/
theorem famWeight_of_mem [AddCommMonoid M] (S : Station α M)
    (hU : ∀ a ∈ S.window, ∀ b ∈ S.window, S.box a = S.box b → S.weight a = S.weight b)
    {a : α} (ha : a ∈ S.window) : S.famWeight (S.box a) = S.weight a :=
  S.famWeight_of_mem_of ha (fun b hb e => hU b hb a ha e)

/-- every unit weighing its family's weight makes the station uniform -/
theorem uniform_of_family_weight [AddCommMonoid M] (S : Station α M)
    (h : ∀ a ∈ S.window, S.weight a = S.famWeight (S.box a)) :
    ∀ a ∈ S.window, ∀ b ∈ S.window, S.box a = S.box b → S.weight a = S.weight b :=
  fun a ha b hb e => by rw [h a ha, h b hb, e]

section Law
variable [AddCommMonoid M] [DecidableEq M]

/-- (G2) THE PINNED FAMILIES ARE THE ARRANGEMENTS (internal: the station's uniformity inline). A
profile is pinned at `E` exactly when it has one entry per family, each entry is at most its
family's size, and the entries times the families' weights add to `E`. -/
theorem pinned_iff (S : Station α M)
    (hU : ∀ a ∈ S.window, ∀ b ∈ S.window, S.box a = S.box b → S.weight a = S.weight b)
    (E : M) (s : List ℕ) :
    s ∈ S.pinned E ↔ s.length = S.fams.length ∧ (∀ F ∈ S.fams, S.entry s F ≤ S.size F)
      ∧ sum (fun F => S.entry s F • S.famWeight F) S.fams = E :=
  S.pinned_iff_on S.fams (firsts_nodup _) (fun _ ha => S.mem_fams ha) S.famWeight
    (fun _ ha => (S.famWeight_of_mem hU ha).symm) E s

/-! ## (G6') Every family one level up is a budget one level down -/

omit [DecidableEq M] in
/-- a record's weight is a function of its profile: the entries times the families' weights -/
theorem lift_weight_profile (S : Station α M)
    (hU : ∀ a ∈ S.window, ∀ b ∈ S.window, S.box a = S.box b → S.weight a = S.weight b)
    (p : List Bool) :
    S.lift.weight p = sum (fun F => S.entry (S.lift.box p) F • S.famWeight F) S.fams := by
  show sum S.weight (occ S.window p) = _
  rw [sum_weight_regroup S S.fams (firsts_nodup _) S.famWeight _
    (fun a ha => S.mem_fams (mem_occ _ _ a ha))
    (fun a ha => (S.famWeight_of_mem hU (mem_occ _ _ a ha)).symm)]
  exact sum_ext (fun F => by rw [entry_box]) _

omit [DecidableEq M] in
/-- (G6')(i) ONE WEIGHT A FAMILY ONE LEVEL UP: every record of the lift weighs its family's weight
(the weight of the first record of its family) -/
theorem lift_family_weight (S : Station α M)
    (hU : ∀ a ∈ S.window, ∀ b ∈ S.window, S.box a = S.box b → S.weight a = S.weight b) :
    ∀ p ∈ S.lift.window, S.lift.weight p = S.lift.famWeight (S.lift.box p) :=
  fun p hp => (S.lift.famWeight_of_mem_of hp (fun q _ e => by
    rw [S.lift_weight_profile hU q, S.lift_weight_profile hU p, e])).symm

/-- (G6')(ii) EVERY FAMILY ONE LEVEL UP IS PINNED by its own weight one level down -/
theorem lift_family_pinned (S : Station α M)
    (hU : ∀ a ∈ S.window, ∀ b ∈ S.window, S.box a = S.box b → S.weight a = S.weight b)
    (Φ : List ℕ) (hΦ : Φ ∈ S.lift.fams) : Φ ∈ S.pinned (S.lift.famWeight Φ) := by
  obtain ⟨p, hp, rfl⟩ := List.mem_map.1 (mem_firsts hΦ)
  exact (S.mem_pinned _ _).2 ⟨p, hp, rfl, S.lift_family_weight hU p hp⟩

/-- (G6')(iii) THE ARRANGEMENTS PINNED AT `e` ARE THE FAMILIES ONE LEVEL UP OF WEIGHT `e` -/
theorem pinned_iff_lift_family (S : Station α M)
    (hU : ∀ a ∈ S.window, ∀ b ∈ S.window, S.box a = S.box b → S.weight a = S.weight b)
    (e : M) (Φ : List ℕ) :
    Φ ∈ S.pinned e ↔ Φ ∈ S.lift.fams.filter (fun Ψ => decide (S.lift.famWeight Ψ = e)) := by
  rw [List.mem_filter]
  constructor
  · intro h
    obtain ⟨p, hp, rfl, hw⟩ := (S.mem_pinned e _).1 h
    exact ⟨firsts_mem (List.mem_map_of_mem hp),
      decide_eq_true ((S.lift_family_weight hU p hp).symm.trans hw)⟩
  · rintro ⟨hΦ, he⟩
    have h := S.lift_family_pinned hU Φ hΦ
    rwa [of_decide_eq_true he] at h

/-- (G6')(iii), counted: both sides are free of repeats, so the number of arrangements pinned at
`e` is the number of families one level up of weight `e` -/
theorem pinned_length_lift (S : Station α M)
    (hU : ∀ a ∈ S.window, ∀ b ∈ S.window, S.box a = S.box b → S.weight a = S.weight b) (e : M) :
    (S.pinned e).length
      = (S.lift.fams.filter (fun Ψ => decide (S.lift.famWeight Ψ = e))).length :=
  length_eq_of_mem_iff (firsts_nodup _) ((firsts_nodup _).filter _)
    (S.pinned_iff_lift_family hU e)

omit [DecidableEq M] in
/-- (G6') the uniformity of the lift, a consequence of (i) -/
theorem lift_uniform (S : Station α M)
    (hU : ∀ a ∈ S.window, ∀ b ∈ S.window, S.box a = S.box b → S.weight a = S.weight b) :
    ∀ p ∈ S.lift.window, ∀ q ∈ S.lift.window, S.lift.box p = S.lift.box q →
      S.lift.weight p = S.lift.weight q :=
  S.lift.uniform_of_family_weight (S.lift_family_weight hU)

/-- (G2) ONE LEVEL UP, in terms of the level below: the budget taken two levels up pins families
of `S.lift` (records' profiles), each of which is a budget of `S` that pins arrangements of `S` -/
theorem lift_pinned_iff (S : Station α M)
    (hU : ∀ a ∈ S.window, ∀ b ∈ S.window, S.box a = S.box b → S.weight a = S.weight b)
    (E : M) (s : List ℕ) :
    s ∈ S.lift.pinned E ↔ s.length = S.lift.fams.length
      ∧ (∀ Φ ∈ S.lift.fams, S.lift.entry s Φ ≤ S.lift.size Φ)
      ∧ sum (fun Φ => S.lift.entry s Φ • S.lift.famWeight Φ) S.lift.fams = E
      ∧ (∀ Φ ∈ S.lift.fams, Φ ∈ S.pinned (S.lift.famWeight Φ)) := by
  rw [S.lift.pinned_iff (S.lift_uniform hU)]
  exact ⟨fun ⟨a, b, c⟩ => ⟨a, b, c, S.lift_family_pinned hU⟩, fun ⟨a, b, c, _⟩ => ⟨a, b, c⟩⟩

end Law

/-! ## The station with units set aside -/

theorem dropFirst_sublist (box : α → List ℕ) (F : List ℕ) :
    ∀ (L : List α) (k : ℕ), (dropFirst box F L k).Sublist L
  | [], _ => List.Sublist.slnil
  | _ :: _, 0 => List.Sublist.refl _
  | a :: L, k + 1 => by
      show (cond (box a == F) (dropFirst box F L k) (a :: dropFirst box F L (k + 1))).Sublist (a :: L)
      cases box a == F
      · exact List.Sublist.cons_cons a (dropFirst_sublist box F L (k + 1))
      · exact List.Sublist.cons a (dropFirst_sublist box F L k)

/-- setting units of `F` aside leaves every other family's count -/
theorem count_dropFirst_ne (S : Station α M) (F G : List ℕ) (hGF : G ≠ F) :
    ∀ (L : List α) (k : ℕ), S.count G (dropFirst S.box F L k) = S.count G L
  | [], _ => rfl
  | _ :: _, 0 => rfl
  | a :: L, k + 1 => by
      show S.count G (cond (S.box a == F) (dropFirst S.box F L k) (a :: dropFirst S.box F L (k + 1)))
        = cond (S.box a == G) 1 0 + S.count G L
      cases h : (S.box a == F)
      · show cond (S.box a == G) 1 0 + S.count G (dropFirst S.box F L (k + 1)) = _
        rw [count_dropFirst_ne S F G hGF L (k + 1)]
      · have hG : (S.box a == G) = false :=
          beq_eq_false_iff_ne.mpr (fun e => hGF (e.symm.trans (beq_iff_eq.mp h)))
        show S.count G (dropFirst S.box F L k) = _
        rw [hG, count_dropFirst_ne S F G hGF L k]
        exact (Nat.zero_add _).symm

/-- setting `k` units of `F` aside removes `min k` of its count -/
theorem count_dropFirst_self (S : Station α M) (F : List ℕ) :
    ∀ (L : List α) (k : ℕ), S.count F (dropFirst S.box F L k) + min k (S.count F L) = S.count F L
  | [], k => by show 0 + min k 0 = 0; omega
  | a :: L, 0 => by show S.count F (a :: L) + min 0 (S.count F (a :: L)) = _; omega
  | a :: L, k + 1 => by
      have h1 := count_dropFirst_self S F L k
      have h2 := count_dropFirst_self S F L (k + 1)
      rw [count_cons S F a L]
      show S.count F (cond (S.box a == F) (dropFirst S.box F L k) (a :: dropFirst S.box F L (k + 1)))
        + _ = _
      cases h : (S.box a == F)
      · show cond (S.box a == F) 1 0 + S.count F (dropFirst S.box F L (k + 1))
          + min (k + 1) (0 + S.count F L) = 0 + S.count F L
        rw [h]
        show 0 + _ + _ = _
        omega
      · show S.count F (dropFirst S.box F L k) + min (k + 1) (1 + S.count F L) = 1 + S.count F L
        omega

/-- a set-aside profile, read from a profile of the station: the entries less `k` at `F` -/
def setAside (S : Station α M) (F : List ℕ) (k : ℕ) (s : List ℕ) : List ℕ :=
  (S.drop F k).fams.map fun G => S.entry s G - cond (G == F) k 0

/-- a profile of the set-aside station put back: the entries plus `k` at `F` -/
def putBack (S : Station α M) (F : List ℕ) (k : ℕ) (t : List ℕ) : List ℕ :=
  S.fams.map fun G => (S.drop F k).entry t G + cond (G == F) k 0

theorem sum_shift {N : Type} [AddCommMonoid N] (L : List (List ℕ)) (hL : L.Nodup) (F : List ℕ)
    (hF : F ∈ L) (f : List ℕ → ℕ) (k : ℕ) (w : List ℕ → N) :
    sum (fun G => (f G + cond (G == F) k 0) • w G) L = sum (fun G => f G • w G) L + k • w F := by
  have e : sum (fun G => (f G + cond (G == F) k 0) • w G) L
      = sum (fun G => f G • w G + cond (F == G) (1 : ℕ) 0 • (k • w G)) L :=
    sum_ext (fun G => by
      rw [add_nsmul, beq_symm_list F G]
      congr 1
      cases (G == F)
      · show (0 : ℕ) • w G = (0 : ℕ) • (k • w G)
        rw [zero_nsmul, zero_nsmul]
      · show k • w G = (1 : ℕ) • (k • w G)
        rw [one_nsmul]) L
  rw [e, sum_add, sum_hit_list (fun G => k • w G) F L hL hF]

/-! ## (G3) What is pinned at a slot -/

section Slot
variable [AddCancelCommMonoid M] [DecidableEq M]

/-- the pinned families holding more than `j` units of `F`, counted -/
theorem heldFam_length (S : Station α M) (E : M) (F : List ℕ) (j : ℕ) :
    S.heldFam E F j = ((S.pinned E).filter fun s => Nat.blt j (S.entry s F)).length := by
  show sum (fun s => cond (Nat.blt j (S.entry s F)) (1 : ℕ) 0) (S.pinned E) = _
  rw [← sum_filter_cond (fun _ => (1 : ℕ)) (fun s => Nat.blt j (S.entry s F)) (S.pinned E),
    sum_const_nsmul, smul_eq_mul, Nat.mul_one]

/-- (G3) A SLOT THE FAMILY DOES NOT HAVE is held by no pinned family -/
theorem heldFam_none (S : Station α M) (E : M) (F : List ℕ) (j : ℕ) (hj : S.size F ≤ j) :
    S.heldFam E F j = 0 := by
  show sum (fun s => cond (Nat.blt j (S.entry s F)) (1 : ℕ) 0) (S.pinned E) = 0
  refine sum_zero_mem _ _ (fun s hs => ?_)
  have hle := S.entry_le_size E s hs F
  have hb : Nat.blt j (S.entry s F) = false := by
    cases h : Nat.blt j (S.entry s F)
    · rfl
    · have := Nat.blt_eq.mp h; omega
  rw [hb]; rfl

/-- (G3) WHAT IS PINNED AT A SLOT (internal: the station's uniformity inline). For a family `F`
with more than `j` units, each of weight `w = S.famWeight F`: the families pinned at the budget
`E + (j + 1) • w` holding more than `j` units of `F` are as many as the arrangements at `E` of the
station with the first `j + 1` units of `F` set aside. The bijection: take `j + 1` from the entry
at `F` (`setAside`), put them back (`putBack`). -/
theorem heldFam_slot (S : Station α M)
    (hU : ∀ a ∈ S.window, ∀ b ∈ S.window, S.box a = S.box b → S.weight a = S.weight b)
    (F : List ℕ) (j : ℕ) (hj : j < S.size F) (E : M) :
    S.heldFam (E + (j + 1) • S.famWeight F) F j = ((S.drop F (j + 1)).pinned E).length := by
  have hsub : ∀ a ∈ (S.drop F (j + 1)).window, a ∈ S.window :=
    fun a ha => (dropFirst_sublist S.box F S.window (j + 1)).subset ha
  have hsizeG : ∀ G, G ≠ F → (S.drop F (j + 1)).size G = S.size G :=
    fun G hG => count_dropFirst_ne S F G hG S.window (j + 1)
  have hsizeF : (S.drop F (j + 1)).size F + (j + 1) = S.size F := by
    have h1 := count_dropFirst_self S F S.window (j + 1)
    have hm : min (j + 1) (S.count F S.window) = j + 1 := Nat.min_eq_left hj
    show S.count F (dropFirst S.box F S.window (j + 1)) + (j + 1) = S.count F S.window
    omega
  have hDfams : ∀ G ∈ (S.drop F (j + 1)).fams, G ∈ S.fams := fun G hG => by
    obtain ⟨a, ha, rfl⟩ := List.mem_map.1 (mem_firsts hG)
    exact S.mem_fams (hsub a ha)
  have hDpos : ∀ G, 0 < (S.drop F (j + 1)).size G → G ∈ (S.drop F (j + 1)).fams :=
    fun G h => (S.drop F (j + 1)).mem_fams_of_count_pos G _ (fun _ h => h) h
  have hFmem : F ∈ S.fams := S.mem_fams_of_count_pos F S.window (fun _ h => h) (by
    show 0 < S.size F; omega)
  have hD := (S.drop F (j + 1)).pinned_iff_on S.fams (firsts_nodup _)
    (fun a ha => S.mem_fams (hsub a ha)) S.famWeight
    (fun a ha => (S.famWeight_of_mem hU (hsub a ha)).symm) E
  have hS := S.pinned_iff hU (E + (j + 1) • S.famWeight F)
  -- the entries of the two maps
  have hB : ∀ t, ∀ G ∈ S.fams, S.entry (S.putBack F (j + 1) t) G
      = (S.drop F (j + 1)).entry t G + cond (G == F) (j + 1) 0 :=
    fun t G hG => entryOn_map_mem _ _ G hG
  have hC : ∀ x ∈ S.pinned (E + (j + 1) • S.famWeight F), j < S.entry x F → ∀ G ∈ S.fams,
      (S.drop F (j + 1)).entry (S.setAside F (j + 1) x) G = S.entry x G - cond (G == F) (j + 1) 0 := by
    intro x hx hjx G _
    rcases Decidable.em (G ∈ (S.drop F (j + 1)).fams) with hGD | hGD
    · exact entryOn_map_mem _ _ G hGD
    · show entryOn (S.drop F (j + 1)).fams (S.setAside F (j + 1) x) G = _
      rw [entryOn_not_mem _ _ G hGD]
      have h0 : (S.drop F (j + 1)).size G = 0 := by
        rcases Nat.eq_zero_or_pos ((S.drop F (j + 1)).size G) with h | h
        · exact h
        · exact absurd (hDpos G h) hGD
      have hle := S.entry_le_size _ x hx G
      cases e : (G == F)
      · rw [← hsizeG G (beq_eq_false_iff_ne.mp e)] at hle
        show 0 = S.entry x G - 0
        omega
      · have hGF := beq_iff_eq.mp e
        subst hGF
        show 0 = S.entry x G - (j + 1)
        omega
  have hsubadd : ∀ x, j < S.entry x F → ∀ G,
      S.entry x G - cond (G == F) (j + 1) 0 + cond (G == F) (j + 1) 0 = S.entry x G := by
    intro x hjx G
    cases e : (G == F)
    · show S.entry x G - 0 + 0 = S.entry x G
      omega
    · rw [beq_iff_eq.mp e]
      show S.entry x F - (j + 1) + (j + 1) = S.entry x F
      omega
  -- the length equality
  rw [heldFam_length]
  refine (length_eq_of_mem_iff ((firsts_nodup _).filter _)
    (List.Nodup.map_on (fun t ht t' ht' h => ?_) (firsts_nodup _)) (fun x => ⟨fun hx => ?_, fun hx => ?_⟩)).trans
    (List.length_map (S.putBack F (j + 1)))
  · -- `putBack` is one to one on the arrangements
    obtain ⟨hlt, _, _⟩ := (hD t).1 ht
    obtain ⟨hlt', _, _⟩ := (hD t').1 ht'
    rw [← map_entryOn _ t (firsts_nodup _) hlt, ← map_entryOn _ t' (firsts_nodup _) hlt']
    refine List.map_congr_left (fun G hG => ?_)
    have e : S.entry (S.putBack F (j + 1) t) G = S.entry (S.putBack F (j + 1) t') G := by rw [h]
    rw [hB t G (hDfams G hG), hB t' G (hDfams G hG)] at e
    exact Nat.add_right_cancel e
  · -- a pinned family holding more than `j` units of `F` is a put-back arrangement
    obtain ⟨hx, hjx⟩ := List.mem_filter.1 hx
    have hjx' : j < S.entry x F := Nat.blt_eq.mp hjx
    obtain ⟨hxl, hxle, hxw⟩ := (hS x).1 hx
    refine List.mem_map.2 ⟨S.setAside F (j + 1) x, (hD _).2 ⟨List.length_map _, fun G hG => ?_, ?_⟩, ?_⟩
    · show entryOn (S.drop F (j + 1)).fams ((S.drop F (j + 1)).fams.map
          fun G => S.entry x G - cond (G == F) (j + 1) 0) G ≤ _
      rw [entryOn_map_mem _ _ G hG]
      have hle := hxle G (hDfams G hG)
      cases e : (G == F)
      · rw [← hsizeG G (beq_eq_false_iff_ne.mp e)] at hle
        show S.entry x G - 0 ≤ _
        omega
      · have hGF := beq_iff_eq.mp e
        subst hGF
        show S.entry x G - (j + 1) ≤ _
        omega
    · apply add_right_cancel (b := (j + 1) • S.famWeight F)
      have e1 : sum (fun G => (S.drop F (j + 1)).entry (S.setAside F (j + 1) x) G • S.famWeight G)
          S.fams = sum (fun G => (S.entry x G - cond (G == F) (j + 1) 0) • S.famWeight G) S.fams :=
        sum_congr_mem _ _ S.fams (fun G hG => by rw [hC x hx hjx' G hG])
      have e2 : sum (fun G => (S.entry x G - cond (G == F) (j + 1) 0 + cond (G == F) (j + 1) 0)
          • S.famWeight G) S.fams = sum (fun G => S.entry x G • S.famWeight G) S.fams :=
        sum_ext (fun G => by rw [hsubadd x hjx' G]) S.fams
      rw [e1, ← sum_shift S.fams (firsts_nodup _) F hFmem
        (fun G => S.entry x G - cond (G == F) (j + 1) 0) (j + 1) S.famWeight, e2]
      exact hxw
    · show S.fams.map (fun G => (S.drop F (j + 1)).entry (S.setAside F (j + 1) x) G
          + cond (G == F) (j + 1) 0) = x
      refine Eq.trans (List.map_congr_left (fun G hG => ?_)) (map_entryOn S.fams x (firsts_nodup _) hxl)
      show (S.drop F (j + 1)).entry (S.setAside F (j + 1) x) G + cond (G == F) (j + 1) 0
        = entryOn S.fams x G
      rw [hC x hx hjx' G hG]
      exact hsubadd x hjx' G
  · -- a put-back arrangement is a pinned family holding more than `j` units of `F`
    obtain ⟨t, ht, rfl⟩ := List.mem_map.1 hx
    obtain ⟨_, htle, htw⟩ := (hD t).1 ht
    have htle' : ∀ G, (S.drop F (j + 1)).entry t G ≤ (S.drop F (j + 1)).size G :=
      S.drop F (j + 1) |>.entry_le_size E t ht
    refine List.mem_filter.2 ⟨(hS _).2 ⟨List.length_map _, fun G hG => ?_, ?_⟩, ?_⟩
    · rw [hB t G hG]
      have hle := htle' G
      cases e : (G == F)
      · rw [hsizeG G (beq_eq_false_iff_ne.mp e)] at hle
        show _ + 0 ≤ _
        omega
      · have hGF := beq_iff_eq.mp e
        subst hGF
        show _ + (j + 1) ≤ _
        omega
    · rw [sum_congr_mem _ (fun G => ((S.drop F (j + 1)).entry t G + cond (G == F) (j + 1) 0)
          • S.famWeight G) S.fams (fun G hG => by rw [hB t G hG]),
        sum_shift S.fams (firsts_nodup _) F hFmem _ (j + 1) S.famWeight, htw]
    · rw [hB t F hFmem, beq_self_list F]
      exact Nat.blt_eq.mpr (by show j < _ + (j + 1); omega)

end Slot

/-! ## (G4) The slots of a family add to its rides; (G5) the books -/

/-- a count `k ≤ n` is the number of slots below `n` under it -/
theorem slots_below (k n : ℕ) (h : k ≤ n) :
    sum (fun j => cond (Nat.blt j k) (1 : ℕ) 0) (List.range n) = k := by
  rw [← sum_filter_cond (fun _ => (1 : ℕ)) (fun j => Nat.blt j k) (List.range n), sum_const_nsmul,
    smul_eq_mul, Nat.mul_one, length_filter_blt]
  omega

/-- (G4) THE SLOTS OF A FAMILY ADD TO ITS RIDES, for any station: the rides on `F` are the pinned
families held at its slots `j < size F`, added -/
theorem slots_rides [AddCommMonoid M] [DecidableEq M] (S : Station α M) (E : M) (F : List ℕ) :
    S.rides E F = sum (fun j => S.heldFam E F j) (List.range (S.size F)) := by
  show sum (fun s => S.entry s F) (S.pinned E)
    = sum (fun j => sum (fun s => cond (Nat.blt j (S.entry s F)) (1 : ℕ) 0) (S.pinned E))
        (List.range (S.size F))
  rw [sum_comm (fun j s => cond (Nat.blt j (S.entry s F)) (1 : ℕ) 0) (S.pinned E)
    (List.range (S.size F))]
  exact sum_congr_mem _ _ _ (fun s hs => (slots_below _ _ (S.entry_le_size E s hs F)).symm)

/-- (G5) THE BOOKS (internal: the station's uniformity inline): the pinned families' number times
the budget is the rides on each family times its weight, added -/
theorem books [AddCommMonoid M] [DecidableEq M] (S : Station α M)
    (hU : ∀ a ∈ S.window, ∀ b ∈ S.window, S.box a = S.box b → S.weight a = S.weight b) (E : M) :
    (S.pinned E).length • E = sum (fun F => S.rides E F • S.famWeight F) S.fams := by
  rw [← sum_const_nsmul E (S.pinned E),
    sum_congr_mem (fun _ => E) (fun s => sum (fun F => S.entry s F • S.famWeight F) S.fams) _
      (fun s hs => ((S.pinned_iff hU E s).1 hs).2.2.symm),
    sum_comm (fun s F => S.entry s F • S.famWeight F) S.fams (S.pinned E)]
  exact sum_ext (fun F => sum_smul_const (fun s => S.entry s F) (S.famWeight F) (S.pinned E)) _

/-! ## (G6') The law one level up, and the tower read from the top -/

section Upper
variable [AddCancelCommMonoid M] [DecidableEq M]

/-- (G3) ONE LEVEL UP: what the budget two levels up pins at a slot of a family of `S.lift` (a
lower budget) -/
theorem lift_heldFam_slot (S : Station α M)
    (hU : ∀ a ∈ S.window, ∀ b ∈ S.window, S.box a = S.box b → S.weight a = S.weight b)
    (Φ : List ℕ) (j : ℕ) (hj : j < S.lift.size Φ) (E : M) :
    S.lift.heldFam (E + (j + 1) • S.lift.famWeight Φ) Φ j
      = ((S.lift.drop Φ (j + 1)).pinned E).length :=
  S.lift.heldFam_slot (S.lift_uniform hU) Φ j hj E

/-- (G5) ONE LEVEL UP -/
theorem lift_books_from_top (S : Station α M)
    (hU : ∀ a ∈ S.window, ∀ b ∈ S.window, S.box a = S.box b → S.weight a = S.weight b) (E : M) :
    (S.lift.pinned E).length • E = sum (fun Φ => S.lift.rides E Φ • S.lift.famWeight Φ) S.lift.fams :=
  S.lift.books (S.lift_uniform hU) E

omit [DecidableEq M] in
/-- (G6')(i) AT EVERY LEVEL: every record of every level weighs its family's weight. This is the
well-definedness of the reading down: level `n + 1` is the lift of level `n`, and the one recursion
on `n` is the one that unfolds `tower` -/
theorem tower_family_weight (S : Station α M)
    (hU : ∀ a ∈ S.window, ∀ b ∈ S.window, S.box a = S.box b → S.weight a = S.weight b) :
    ∀ n, ∀ p ∈ (S.tower n).window, (S.tower n).weight p = (S.tower n).famWeight ((S.tower n).box p)
  | 0 => S.lift_family_weight hU
  | n + 1 => (S.tower n).lift_family_weight
      ((S.tower n).uniform_of_family_weight (tower_family_weight S hU n))

/-- (G6')(ii) LEVEL `n + 1` READ FROM ABOVE: every family of level `n + 1` is pinned at level `n`
by its own weight -/
theorem tower_family_pinned (S : Station α M)
    (hU : ∀ a ∈ S.window, ∀ b ∈ S.window, S.box a = S.box b → S.weight a = S.weight b) (n : ℕ)
    (Φ : List ℕ) (hΦ : Φ ∈ (S.tower (n + 1)).fams) :
    Φ ∈ (S.tower n).pinned ((S.tower (n + 1)).famWeight Φ) :=
  (S.tower n).lift_family_pinned ((S.tower n).uniform_of_family_weight (S.tower_family_weight hU n))
    Φ hΦ

/-- (G6')(iii) LEVEL `n + 1` READ FROM ABOVE: the arrangements of level `n` pinned at `e` are the
families of level `n + 1` of weight `e` -/
theorem tower_pinned_iff_family (S : Station α M)
    (hU : ∀ a ∈ S.window, ∀ b ∈ S.window, S.box a = S.box b → S.weight a = S.weight b) (n : ℕ)
    (e : M) (Φ : List ℕ) :
    Φ ∈ (S.tower n).pinned e
      ↔ Φ ∈ (S.tower (n + 1)).fams.filter (fun Ψ => decide ((S.tower (n + 1)).famWeight Ψ = e)) :=
  (S.tower n).pinned_iff_lift_family
    ((S.tower n).uniform_of_family_weight (S.tower_family_weight hU n)) e Φ

end Upper

/-! ## (U1) The finest reading, for any station -/

/-- the station read with every position of the window its own family: the units are the
(position, unit) pairs, the family of a pair its position `[i]`, its weight the unit's -/
def finest (S : Station α M) : Station (ℕ × α) M :=
  ⟨(List.range S.window.length).zip S.window, fun x => [x.1], fun x => S.weight x.2⟩

/-- in the window paired with its positions, a pair's position reads its unit (constructive:
Mathlib's `List.nodup_range` prints `Classical.choice`) -/
theorem zip_range_get {β : Type} : ∀ (L : List β) (x : ℕ × β),
    x ∈ (List.range L.length).zip L → L[x.1]? = some x.2
  | [], _, h => absurd h List.not_mem_nil
  | a :: L, x, h => by
      have hz : (List.range (a :: L).length).zip (a :: L)
          = (0, a) :: ((List.range L.length).zip L).map (Prod.map Nat.succ id) := by
        rw [List.length_cons, List.range_succ_eq_map, List.zip_cons_cons, List.zip_map_left]
      rw [hz] at h
      rcases List.mem_cons.mp h with e | h'
      · rw [e]; rfl
      · obtain ⟨y, hy, rfl⟩ := List.mem_map.mp h'
        exact zip_range_get L y hy

/-- (U3a) THE FINEST READING IS UNIFORM, for every station: a family of one position is one unit -/
theorem finest_uniform (S : Station α M) :
    ∀ x ∈ S.finest.window, ∀ y ∈ S.finest.window, S.finest.box x = S.finest.box y →
      S.finest.weight x = S.finest.weight y :=
  fun x hx y hy e => by
    have h1 := zip_range_get S.window x hx
    have h2 := zip_range_get S.window y hy
    rw [List.head_eq_of_cons_eq e, h2] at h1
    show S.weight x.2 = S.weight y.2
    rw [Option.some.inj h1]

theorem occ_zip_snd {β : Type} : ∀ (R : List ℕ) (L : List β) (p : List Bool),
    R.length = L.length → (occ (R.zip L) p).map Prod.snd = occ L p
  | [], [], _, _ => rfl
  | [], _ :: _, _, h => absurd h (Nat.succ_ne_zero _).symm
  | _ :: _, [], _, h => absurd h (Nat.succ_ne_zero _)
  | _ :: _, _ :: _, [], _ => rfl
  | _ :: R, _ :: L, true :: p, h => congrArg (_ :: ·) (occ_zip_snd R L p (Nat.succ.inj h))
  | _ :: R, _ :: L, false :: p, h => occ_zip_snd R L p (Nat.succ.inj h)

section Finest
variable [AddCommMonoid M]

/-- the finest reading has the station's records -/
theorem finest_lift_window (S : Station α M) : S.finest.lift.window = S.lift.window := by
  show allAddr ((List.range S.window.length).zip S.window).length = allAddr S.window.length
  rw [List.length_zip, List.length_range, Nat.min_self]

/-- the finest reading weighs each record as the station does -/
theorem finest_lift_weight (S : Station α M) (p : List Bool) :
    S.finest.lift.weight p = S.lift.weight p := by
  show sum (fun x => S.weight x.2) (occ ((List.range S.window.length).zip S.window) p)
    = sum S.weight (occ S.window p)
  rw [← occ_zip_snd (List.range S.window.length) S.window p List.length_range, sum_map]

/-- the finest reading's budget is the station's budget: one level up they occupy the same
records -/
theorem finest_budget [DecidableEq M] (S : Station α M) (E : M) : S.finest.budget E = S.budget E :=
  funext fun p => by
    show decide (S.finest.lift.weight p = E) = decide (S.lift.weight p = E)
    rw [finest_lift_weight]

end Finest

/-- (U1) THE FINEST READING, FOR ANY STATION, NO HYPOTHESIS (on records, the internal induction
with an offset `b` carried in front) -/
theorem held_finest_aux [AddCancelCommMonoid M] [DecidableEq M] (w : α → M) (E : M) :
    ∀ (L : List α) (i : ℕ) (a : α) (b : M), L[i]? = some a →
    sum (fun p => cond (decide (b + sum w (occ L p) = E + w a) && p.getD i false) (1 : ℕ) 0)
        (allAddr L.length)
      = sum (fun q => cond (decide (b + sum w (occ (L.eraseIdx i) q) = E)) (1 : ℕ) 0)
          (allAddr (L.eraseIdx i).length)
  | [], _, _, _, h => by simp at h
  | a' :: L, 0, a, b, h => by
      have ha : a' = a := Option.some.inj h
      subst ha
      show sum (fun p => cond (decide (b + sum w (occ (a' :: L) p) = E + w a') && p.getD 0 false)
          (1 : ℕ) 0) ((allAddr L.length).map (List.cons true) ++ (allAddr L.length).map (List.cons false))
        = sum (fun q => cond (decide (b + sum w (occ L q) = E)) (1 : ℕ) 0) (allAddr L.length)
      rw [sum_append, sum_map, sum_map]
      have h0 : sum (fun q => cond (decide (b + sum w (occ (a' :: L) (false :: q)) = E + w a')
          && (false :: q).getD 0 false) (1 : ℕ) 0) (allAddr L.length) = 0 :=
        sum_zero_mem _ _ (fun q _ => by
          show cond (_ && false) 1 0 = 0
          rw [Bool.and_false]; rfl)
      rw [h0, Nat.add_zero]
      refine sum_ext (fun q => ?_) _
      show cond (decide (b + (w a' + sum w (occ L q)) = E + w a') && true) 1 0
        = cond (decide (b + sum w (occ L q) = E)) 1 0
      rw [Bool.and_true, show b + (w a' + sum w (occ L q)) = (b + sum w (occ L q)) + w a' by
        rw [add_left_comm, add_comm]]
      exact congrArg (fun t => cond t (1 : ℕ) 0) (decide_eq_decide.mpr (add_left_inj (w a')))
  | a' :: L, i + 1, a, b, h => by
      have h' : L[i]? = some a := by simpa using h
      have iht := held_finest_aux w E L i a (b + w a') h'
      have ihf := held_finest_aux w E L i a b h'
      simp only [add_assoc] at iht
      show sum (fun p => cond (decide (b + sum w (occ (a' :: L) p) = E + w a) && p.getD (i + 1) false)
          (1 : ℕ) 0) ((allAddr L.length).map (List.cons true) ++ (allAddr L.length).map (List.cons false))
        = sum (fun q => cond (decide (b + sum w (occ (a' :: L.eraseIdx i) q) = E)) (1 : ℕ) 0)
          ((allAddr (L.eraseIdx i).length).map (List.cons true)
            ++ (allAddr (L.eraseIdx i).length).map (List.cons false))
      rw [sum_append, sum_map, sum_map, sum_append, sum_map, sum_map]
      exact congr (congrArg (· + ·) iht) ihf

/-- (U1) THE FINEST READING, FOR ANY STATION, NO HYPOTHESIS. At the position `i` of the window,
holding the unit `a`: the records the budget `E + (the weight of a)` occupies and that hold
position `i` (`StationFromTop.held` at that budget) are as many as the records of weight `E` of the
station with position `i` left out. This is (G3) at a family of one unit and `j = 0`; the books
for any station follow from `StationFromTop.two_stages`. -/
theorem held_finest [AddCancelCommMonoid M] [DecidableEq M] (S : Station α M) (E : M) (i : ℕ)
    (a : α) (ha : S.window[i]? = some a) :
    S.held (S.budget (E + S.weight a)) i
      = ((S.on (S.window.eraseIdx i)).lift.window.filter ((S.on (S.window.eraseIdx i)).budget E)).length := by
  have h := held_finest_aux S.weight E S.window i a 0 ha
  simp only [zero_add] at h
  have hlen : ∀ L : List (List Bool), L.length = sum (fun _ => (1 : ℕ)) L := fun L => by
    rw [sum_const_nsmul, smul_eq_mul, Nat.mul_one]
  rw [hlen, sum_filter_cond]
  exact h

/-! ## (U2) A family is read through its refinement -/

/-- (U2) THE TWO STAGES, FAMILY BY FAMILY, IN WEIGHT, for any station and any family `F`, uniform
or not: the occupied records' weights on `F`, added, are the `held` numbers times the weights of
the positions of `F`, added. The count form is `StationFromTop.two_stages_family`. -/
theorem two_stages_family_weight [AddCommMonoid M] (S : Station α M) (Ψ : List Bool → Bool)
    (F : List ℕ) :
    sum (fun p => sum S.weight ((occ S.window p).filter fun a => S.box a == F))
        (S.lift.window.filter Ψ)
      = sum (fun x => cond (S.box x.2 == F) (S.held Ψ x.1 • S.weight x.2) 0)
          ((List.range S.window.length).zip S.window) := by
  rw [sum_filter_cond]
  refine Eq.trans ?_ ((two_stages_aux S (fun a => cond (S.box a == F) (S.weight a) 0) S.window Ψ).trans ?_)
  · refine sum_ext (fun p => ?_) _
    rw [sum_filter_cond]
  · refine sum_ext (fun x => ?_) _
    show (S.on S.window).held Ψ x.1 • cond (S.box x.2 == F) (S.weight x.2) 0 = _
    cases S.box x.2 == F
    · exact nsmul_zero _
    · rfl

/-! ## (U3a, U3c) The law at the finest reading and at every level above it, no hypothesis -/

section FinestLaw
variable [AddCancelCommMonoid M] [DecidableEq M]

/-- (G2) at the finest reading of any station -/
theorem finest_pinned_iff (S : Station α M) (E : M) (s : List ℕ) :
    s ∈ S.finest.pinned E ↔ s.length = S.finest.fams.length
      ∧ (∀ F ∈ S.finest.fams, S.finest.entry s F ≤ S.finest.size F)
      ∧ sum (fun F => S.finest.entry s F • S.finest.famWeight F) S.finest.fams = E :=
  S.finest.pinned_iff S.finest_uniform E s

/-- (G3) at the finest reading of any station -/
theorem finest_heldFam_slot (S : Station α M) (F : List ℕ) (j : ℕ) (hj : j < S.finest.size F)
    (E : M) :
    S.finest.heldFam (E + (j + 1) • S.finest.famWeight F) F j
      = ((S.finest.drop F (j + 1)).pinned E).length :=
  S.finest.heldFam_slot S.finest_uniform F j hj E

/-- (G5) at the finest reading of any station -/
theorem finest_books (S : Station α M) (E : M) :
    (S.finest.pinned E).length • E
      = sum (fun F => S.finest.rides E F • S.finest.famWeight F) S.finest.fams :=
  S.finest.books S.finest_uniform E

omit [DecidableEq M] in
/-- (G6')(i) at every level above the finest reading of any station -/
theorem finest_tower_family_weight (S : Station α M) (n : ℕ) :
    ∀ p ∈ (S.finest.tower n).window,
      (S.finest.tower n).weight p = (S.finest.tower n).famWeight ((S.finest.tower n).box p) :=
  S.finest.tower_family_weight S.finest_uniform n

/-- (G6')(ii) at every level above the finest reading: level `n + 1` read from above -/
theorem finest_tower_family_pinned (S : Station α M) (n : ℕ) (Φ : List ℕ)
    (hΦ : Φ ∈ (S.finest.tower (n + 1)).fams) :
    Φ ∈ (S.finest.tower n).pinned ((S.finest.tower (n + 1)).famWeight Φ) :=
  S.finest.tower_family_pinned S.finest_uniform n Φ hΦ

/-- (G6')(iii) at every level above the finest reading -/
theorem finest_tower_pinned_iff_family (S : Station α M) (n : ℕ) (e : M) (Φ : List ℕ) :
    Φ ∈ (S.finest.tower n).pinned e
      ↔ Φ ∈ (S.finest.tower (n + 1)).fams.filter
          (fun Ψ => decide ((S.finest.tower (n + 1)).famWeight Ψ = e)) :=
  S.finest.tower_pinned_iff_family S.finest_uniform n e Φ

/-- (G2) at every level above the finest reading -/
theorem finest_tower_pinned_iff (S : Station α M) (n : ℕ) (E : M) (s : List ℕ) :
    s ∈ (S.finest.tower n).pinned E ↔ s.length = (S.finest.tower n).fams.length
      ∧ (∀ F ∈ (S.finest.tower n).fams, (S.finest.tower n).entry s F ≤ (S.finest.tower n).size F)
      ∧ sum (fun F => (S.finest.tower n).entry s F • (S.finest.tower n).famWeight F)
          (S.finest.tower n).fams = E :=
  (S.finest.tower n).pinned_iff
    ((S.finest.tower n).uniform_of_family_weight (S.finest_tower_family_weight n)) E s

/-- (G3) at every level above the finest reading -/
theorem finest_tower_heldFam_slot (S : Station α M) (n : ℕ) (F : List ℕ) (j : ℕ)
    (hj : j < (S.finest.tower n).size F) (E : M) :
    (S.finest.tower n).heldFam (E + (j + 1) • (S.finest.tower n).famWeight F) F j
      = (((S.finest.tower n).drop F (j + 1)).pinned E).length :=
  (S.finest.tower n).heldFam_slot
    ((S.finest.tower n).uniform_of_family_weight (S.finest_tower_family_weight n)) F j hj E

/-- (G5) at every level above the finest reading -/
theorem finest_tower_books (S : Station α M) (n : ℕ) (E : M) :
    ((S.finest.tower n).pinned E).length • E
      = sum (fun F => (S.finest.tower n).rides E F • (S.finest.tower n).famWeight F)
          (S.finest.tower n).fams :=
  (S.finest.tower n).books
    ((S.finest.tower n).uniform_of_family_weight (S.finest_tower_family_weight n)) E

end FinestLaw

/-! ## (G8) Weights at level one: the prices of counts -/

/-- a price's value is an object of level one -/
def levelOne (a : ConstructibleLog) : Nat_L 1 := a.val

/-- the price of a count, read at level one, is the logarithm of the count's length -/
theorem levelOne_price (m : PosEntropyNat) :
    levelOne (EntropyNat.price m) = logb_C (EntropyNat.toNat m.1) :=
  EntropyNat.price_val m

/-- (G3) WITH PRICES, at the finest reading of any station weighed in prices -/
theorem price_heldFam_slot (S : Station α ConstructibleLog) (F : List ℕ) (j : ℕ)
    (hj : j < S.finest.size F) (E : ConstructibleLog) :
    S.finest.heldFam (E + (j + 1) • S.finest.famWeight F) F j
      = ((S.finest.drop F (j + 1)).pinned E).length :=
  S.finest_heldFam_slot F j hj E

/-- (G4) WITH PRICES -/
theorem price_slots_rides (S : Station α ConstructibleLog) (E : ConstructibleLog) (F : List ℕ) :
    S.finest.rides E F = sum (fun j => S.finest.heldFam E F j) (List.range (S.finest.size F)) :=
  S.finest.slots_rides E F

/-- (G5) WITH PRICES -/
theorem price_books (S : Station α ConstructibleLog) (E : ConstructibleLog) :
    (S.finest.pinned E).length • E
      = sum (fun F => S.finest.rides E F • S.finest.famWeight F) S.finest.fams :=
  S.finest_books E

/-- (U1) WITH PRICES, for any station weighed in prices -/
theorem price_held_finest (S : Station α ConstructibleLog) (E : ConstructibleLog) (i : ℕ) (a : α)
    (ha : S.window[i]? = some a) :
    S.held (S.budget (E + S.weight a)) i
      = ((S.on (S.window.eraseIdx i)).lift.window.filter ((S.on (S.window.eraseIdx i)).budget E)).length :=
  S.held_finest E i a ha

end Station
end InformationTheory
