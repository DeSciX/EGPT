-- EGPT — Electronic Graph Paper Theory
-- Copyright (C) 2026 Essam Abadir
-- Licensed under the DeSciX Community Source Code License (DCSL) v1.0.
-- See LICENSE and DeSciX_Community_License_v1.pdf in the repository root.
-- Provided WITHOUT ANY WARRANTY. See the DCSL for details.

module

public import LongWay.Further.Station
public import LongWay.Further.OneBudget
public import LongWay.Fluid.Channels
public import InformationTheory.EntropyNumber.LFTA
public import LongWay.Source.Order

/-!
# The library's objects as stations

Each statement says that an existing object IS a station or its lift; the only data are the
existing object (a window of cells and a field on it, a list of mode labels, a number and a cost
that adds on products).

(ii) THE FIELD. The station of the channels of a window `w` (every cell of `w` with each of the six
hops; one family in all, weight one: `Station.field`). A field `φ` is a flip on every channel; its
restriction is a lifted unit (`field_restrict_mem`) whose occupied units are exactly the placed
units of `φ` on `w` (`field_occ`), so its weight is their count (`field_weight`), its profile is
that count (`field_box`), and on a window of distinct cells that count is the window's density
added over its cells (`field_density`).

(iii) THE CAVITY AT ONE BUDGET. The station of `n + 1` slots for each mode of `C`, the family of a
slot its mode `[i]`, its weight the mode's label (`Station.cavity`). Its families are the modes in
order (`cavity_fams`); every record's profile has one entry per mode (`cavity_profile_length`) and
spends exactly the record's weight (`cavity_spend`), so with labels `≥ 1` it is an arrangement of
`OneBudget.states C (weight)` (`cavity_profile_state`); conversely every arrangement at budget `E`
is the profile of a record of weight `E` when each mode has `E + 1` slots
(`cavity_state_profile`). So `Ω(C, E)` counts the families of weight `E` one level up
(`omega_station`: it is the number of distinct profiles of the records of weight `E`), and the
records in one family are its indistinguishable instances.

(iv) A NUMBER'S PRIME FAMILIES. The station of a number's prime atoms with multiplicity
(`factorListC`), the family of an atom its prime, its weight a cost `c` valued in any additive
currency (`Station.number`). The occupied atoms of any record are a prime record (`number_record`),
through `boseEquivC` a number whose cost is the record's weight when `c` adds on products of
positive numbers (`number_equiv`, in a cancellative additive commutative monoid); the all-ones
record occupies the number's own prime record and weighs `c n` (`number_full`), and its profile
lists each prime family's rides (`number_full_box`). Weighed in the constructive logarithm
(`LogRatio.log` of each atom), the station's sum is the `log_add` fold (`sum_logCost`), so the
full record weighs `logEquivPNat.symm n` (`number_lfta`: `lfta_C` as a weight statement) and every
record weighs the constructive logarithm of its occupied product (`number_log_equiv`).

No statement here uses `Classical.choice`.
-/

@[expose] public section

namespace InformationTheory
namespace Station

open TwoReadings (sum sum_append sum_map sum_comm sum_congr_mem sum_ext sum_const sum_mul_left
  sum_flatMap cnt cnt_eq_length)
open Physics.FieldLevel (Field placed unitsAt mem_placed onCell_eq cellInd_ne sum_cell_in)
open Physics.LocalBalance (density cellInd onCell onCell_self)
open Physics.Stress (Placed)
open Physics.MassShell (Hop)
open Physics.OneBudget (states spend spend_eq states_complete states_books sumBelow_sum firstRides)
open Physics.PlanckLaw (sumBelow single_lt)

/-! ## (ii) The field read through a window -/

/-- the station of the channels of a window: every cell of `w` with each of the six hops, one
family in all, weight one -/
def field (w : List (Fin 3 → ℤ)) : Station Placed ℕ :=
  oneFamily (w.flatMap fun y => Physics.CubicSample.hops.map fun h => (y, h))

theorem unitsAt_filter (φ : Field) (y : Fin 3 → ℤ) : ∀ hs : List Hop,
    unitsAt φ y hs = (hs.map fun h => (y, h)).filter (fun c : Placed => φ c.1 c.2)
  | [] => rfl
  | h :: hs => by
      rw [List.map_cons]
      cases e : φ y h
      · rw [List.filter_cons_of_neg (p := fun c : Placed => φ c.1 c.2) (a := (y, h))
          (l := hs.map fun h => (y, h)) (show ¬ (φ y h = true) by rw [e]; exact Bool.false_ne_true),
          ← unitsAt_filter φ y hs]
        show cond (φ y h) _ _ = _
        rw [e]; rfl
      · rw [List.filter_cons_of_pos (p := fun c : Placed => φ c.1 c.2) (a := (y, h))
          (l := hs.map fun h => (y, h)) (show φ y h = true from e), ← unitsAt_filter φ y hs]
        show cond (φ y h) _ _ = _
        rw [e]; rfl

theorem placed_filter (φ : Field) : ∀ w : List (Fin 3 → ℤ),
    placed φ w = (w.flatMap fun y => Physics.CubicSample.hops.map fun h => (y, h)).filter
      (fun c : Placed => φ c.1 c.2)
  | [] => rfl
  | y :: w => by
      rw [List.flatMap_cons, List.filter_append, ← unitsAt_filter, ← placed_filter φ w]
      rfl

/-- the field's restriction occupies exactly the placed units of the field on the window -/
theorem field_occ (φ : Field) (w : List (Fin 3 → ℤ)) :
    occ (field w).window ((field w).restrict fun c => φ c.1 c.2) = placed φ w := by
  show occ (field w).window ((field w).window.map fun c => φ c.1 c.2) = _
  rw [occ_map, placed_filter]; rfl

/-- a field on the grid restricts to a lifted unit -/
theorem field_restrict_mem (φ : Field) (w : List (Fin 3 → ℤ)) :
    (field w).restrict (fun c => φ c.1 c.2) ∈ (field w).lift.window :=
  restrict_mem _ _

/-- the restriction's weight is the count of the placed units -/
theorem field_weight (φ : Field) (w : List (Fin 3 → ℤ)) :
    (field w).lift.weight ((field w).restrict fun c => φ c.1 c.2) = (placed φ w).length := by
  show sum (fun _ => (1 : ℕ)) (occ (field w).window ((field w).restrict fun c => φ c.1 c.2)) = _
  rw [field_occ, sum_const, Nat.one_mul, cnt_eq_length, Nat.cast_id]

/-- the restriction's profile is the count of the placed units -/
theorem field_box (φ : Field) (y : Fin 3 → ℤ) (w : List (Fin 3 → ℤ)) :
    (field (y :: w)).lift.box ((field (y :: w)).restrict fun c => φ c.1 c.2)
      = [(placed φ (y :: w)).length] := by
  obtain ⟨a, W, hW⟩ : ∃ a W, (field (y :: w)).window = a :: W := ⟨_, _, rfl⟩
  have hf : field (y :: w) = oneFamily (a :: W) := by rw [← hW]; rfl
  have hn : numOnes ((field (y :: w)).restrict fun c => φ c.1 c.2) = (placed φ (y :: w)).length := by
    rw [← occ_length (field (y :: w)).window ((field (y :: w)).restrict fun c => φ c.1 c.2)
      (List.length_map _), field_occ]
  have hp := field_restrict_mem φ (y :: w)
  rw [hf] at hp ⊢
  rw [oneFamily_box a W _ hp, ← hf, hn]

theorem cellInd_comm (x z : Fin 3 → ℤ) : cellInd x z = cellInd z x := by
  cases e : onCell x z
  · have hne : z ≠ x := fun h => by rw [h, onCell_self] at e; exact Bool.noConfusion e
    rw [cellInd_ne hne, cellInd_ne hne.symm]
  · rw [onCell_eq e]

/-- THE FIELD'S COUNT: on a window of distinct cells, the restriction's weight is the window's
density added over its cells -/
theorem field_density (φ : Field) (w : List (Fin 3 → ℤ)) (hw : w.Nodup) :
    sum (fun x => density x (placed φ w)) w
      = (((field w).lift.weight ((field w).restrict fun c => φ c.1 c.2) : ℕ) : ℤ) := by
  rw [field_weight]
  have h1 : sum (fun x => density x (placed φ w)) w
      = sum (fun p : Placed => sum (fun x => cellInd x p.1) w) (placed φ w) :=
    sum_comm (fun x (p : Placed) => cellInd x p.1) (placed φ w) w
  refine h1.trans ((sum_congr_mem _ (fun _ => (1 : ℤ)) _ (fun p hp => ?_)).trans ?_)
  · have e : sum (fun x => cellInd x p.1) w = sum (fun x => cellInd p.1 x * 1) w :=
      sum_ext (fun x => by rw [cellInd_comm, mul_one]) w
    rw [e]
    exact sum_cell_in (fun _ => 1) p.1 w hw (mem_placed φ w p hp)
  · exact (sum_const (1 : ℤ) _).trans ((one_mul _).trans (cnt_eq_length _))

/-! ## (iii) The cavity at one budget -/

/-- the cavity's slots: `n` slots for each mode of `C`; the family of a slot is its mode `[i]`, its
weight the mode's label -/
def cavity (C : List ℕ) (n : ℕ) : Station (ℕ × ℕ) ℕ where
  window := (List.range C.length).flatMap fun i => (List.range n).map fun j => (i, j)
  box a := [a.1]
  weight a := C.getD a.1 0

theorem firsts_replicate (x : List ℕ) (k : ℕ) : firsts (List.replicate (k + 1) x) = [x] := by
  show x :: (firsts (List.replicate k x)).filter (fun G => !(G == x)) = [x]
  rw [filter_nil_of_all _ _ (fun G hG => ?_)]
  rw [List.eq_of_mem_replicate (mem_firsts hG), beq_self_eq_true]; rfl

theorem firsts_modes (n : ℕ) : ∀ r : ℕ,
    firsts ((List.range r).flatMap fun i => List.replicate (n + 1) [i])
      = (List.range r).map fun i => [i]
  | 0 => rfl
  | r + 1 => by
      rw [List.range_succ, List.flatMap_append, List.flatMap_singleton, firsts_append,
        firsts_modes n r, firsts_replicate, List.map_append]
      generalize hA : (List.range r).flatMap (fun i => List.replicate (n + 1) [i]) = A
      have hc : A.contains [r] = false := by
        cases e : A.contains [r]
        · rfl
        · rw [← hA] at e
          obtain ⟨i, hi, hr⟩ := List.mem_flatMap.mp (List.contains_iff_mem.mp e)
          have hir : r = i := List.head_eq_of_cons_eq (List.eq_of_mem_replicate hr)
          have hlt : i < r := List.mem_range.mp hi
          rw [← hir] at hlt
          exact absurd hlt (Nat.lt_irrefl r)
      rw [List.filter_cons_of_pos (p := fun G => !(A.contains G)) (a := [r]) (l := [])
        (show (!(A.contains [r])) = true by rw [hc]; rfl)]
      rfl

theorem cavity_boxes (C : List ℕ) (n : ℕ) :
    (cavity C n).window.map (cavity C n).box
      = (List.range C.length).flatMap fun i => List.replicate n [i] := by
  show ((List.range C.length).flatMap fun i => (List.range n).map fun j => (i, j)).map
    (fun a : ℕ × ℕ => [a.1]) = _
  rw [List.map_flatMap]
  refine congrArg (fun F => (List.range C.length).flatMap F) (funext fun i => ?_)
  rw [List.map_map]
  exact (List.map_const' (l := List.range n) (b := [i])).trans (by rw [List.length_range])

/-- the cavity's families are its modes, in order -/
theorem cavity_fams (C : List ℕ) (n : ℕ) :
    (cavity C (n + 1)).fams = (List.range C.length).map fun i => [i] := by
  show firsts ((cavity C (n + 1)).window.map (cavity C (n + 1)).box) = _
  rw [cavity_boxes, firsts_modes]

theorem cavity_window_lt (C : List ℕ) (n : ℕ) (a : ℕ × ℕ) (ha : a ∈ (cavity C n).window) :
    a.1 < C.length := by
  obtain ⟨i, hi, ha'⟩ := List.mem_flatMap.mp ha
  obtain ⟨j, _, e⟩ := List.mem_map.mp ha'
  rw [← e]; exact List.mem_range.mp hi

theorem getD_map_range (g : ℕ → ℕ) {r i : ℕ} (h : i < r) : ((List.range r).map g).getD i 0 = g i := by
  rw [List.getD_eq_getElem?_getD, List.getElem?_map, List.getElem?_range h]; rfl

theorem sumBelow_congr_lt (f g : ℕ → ℕ) : ∀ Q, (∀ i < Q, f i = g i) → sumBelow f Q = sumBelow g Q
  | 0, _ => rfl
  | Q + 1, h => by
      show sumBelow f Q + f Q = sumBelow g Q + g Q
      rw [sumBelow_congr_lt f g Q (fun i hi => h i (Nat.lt_succ_of_lt hi)), h Q (Nat.lt_succ_self Q)]

/-- every record's profile has one entry per mode -/
theorem cavity_profile_length (C : List ℕ) (n : ℕ) (p : List Bool) :
    ((cavity C (n + 1)).lift.box p).length = C.length := by
  show ((cavity C (n + 1)).fams.map _).length = _
  rw [List.length_map, cavity_fams, List.length_map, List.length_range]

/-- THE SPEND OF A PROFILE IS THE RECORD'S WEIGHT -/
theorem cavity_spend (C : List ℕ) (n : ℕ) (p : List Bool) :
    spend C ((cavity C (n + 1)).lift.box p) = (cavity C (n + 1)).lift.weight p := by
  show spend C ((cavity C (n + 1)).fams.map fun F =>
      (cavity C (n + 1)).count F (occ (cavity C (n + 1)).window p))
    = sum (fun a => C.getD a.1 0) (occ (cavity C (n + 1)).window p)
  have hl : ∀ a ∈ occ (cavity C (n + 1)).window p, a.1 < C.length :=
    fun a ha => cavity_window_lt C _ a (mem_occ _ _ a ha)
  generalize occ (cavity C (n + 1)).window p = l at hl ⊢
  rw [cavity_fams, List.map_map, spend_eq]
  refine (sumBelow_congr_lt _ (fun i => sum (fun a => C.getD i 0 * cond ([a.1] == [i]) 1 0) l)
    C.length (fun i hi => ?_)).trans
    ((sumBelow_sum (fun a i => C.getD i 0 * cond ([a.1] == [i]) 1 0) l C.length).trans
      (sum_congr_mem _ _ l (fun a ha => ?_)))
  · rw [getD_map_range _ hi]
    exact (sum_mul_left _ _ _).symm
  · show sumBelow (fun i => C.getD i 0 * cond ([a.1] == [i]) 1 0) C.length = C.getD a.1 0
    refine (sumBelow_congr_lt _ (fun i => cond (Nat.beq a.1 i) (C.getD a.1 0) 0) C.length
      (fun i _ => ?_)).trans (single_lt a.1 C.length (hl a ha) _)
    rw [single_beq]
    cases e : Nat.beq a.1 i
    · exact Nat.mul_zero _
    · rw [Nat.eq_of_beq_eq_true e]; exact Nat.mul_one _

/-- every record's profile is an arrangement of the cavity at the record's weight -/
theorem cavity_profile_state (C : List ℕ) (hpos : ∀ f ∈ C, 1 ≤ f) (n : ℕ) (p : List Bool) :
    (cavity C (n + 1)).lift.box p ∈ states C ((cavity C (n + 1)).lift.weight p) :=
  states_complete C hpos _ _ (cavity_profile_length C n p) (cavity_spend C n p)

theorem mem_firstRides_le_budget {f E k : ℕ} (h : k ∈ firstRides f E) : k ≤ E := by
  cases h with
  | head => exact Nat.zero_le E
  | tail _ h =>
      obtain ⟨j, hj, e⟩ := List.mem_map.1 (List.mem_filter.1 h).1
      rw [← e]; exact List.mem_range.1 hj

/-- no mode of an arrangement takes more rides than the budget -/
theorem states_rides_le : ∀ (C : List ℕ) (E : ℕ) (s : List ℕ), s ∈ states C E →
    ∀ i, s.getD i 0 ≤ E
  | [], 0, s, hs, i => by
      cases hs with
      | head => exact Nat.zero_le _
      | tail _ h => cases h
  | [], _ + 1, _, hs, _ => by cases hs
  | f :: rest, E, s, hs, i => by
      obtain ⟨k, hk, hs⟩ := List.mem_flatMap.1 hs
      obtain ⟨s', hs', rfl⟩ := List.mem_map.1 hs
      cases i with
      | zero => exact mem_firstRides_le_budget hk
      | succ i =>
          rw [List.getD_cons_succ]
          exact Nat.le_trans (states_rides_le rest (E - k * f) s' hs' i) (Nat.sub_le _ _)

theorem map_getD_range : ∀ s : List ℕ, (List.range s.length).map (fun i => s.getD i 0) = s
  | [] => rfl
  | x :: s => by
      rw [List.length_cons, List.range_succ_eq_map, List.map_cons, List.map_map]
      have hf : ((fun i => (x :: s).getD i 0) ∘ Nat.succ) = fun i => s.getD i 0 :=
        funext fun i => List.getD_cons_succ
      rw [hf, map_getD_range s]
      rfl

theorem length_filter_blt (k : ℕ) : ∀ n,
    ((List.range n).filter fun j => Nat.blt j k).length = min n k
  | 0 => rfl
  | n + 1 => by
      rw [List.range_succ, List.filter_append, List.length_append, length_filter_blt k n]
      cases e : Nat.blt n k
      · rw [List.filter_cons_of_neg (p := fun j => Nat.blt j k) (a := n) (l := [])
          (show ¬ (Nat.blt n k = true) by rw [e]; exact Bool.false_ne_true)]
        have : ¬ n < k := fun h => by rw [Nat.blt_eq.mpr h] at e; exact Bool.noConfusion e
        show min n k + 0 = min (n + 1) k
        omega
      · rw [List.filter_cons_of_pos (p := fun j => Nat.blt j k) (a := n) (l := []) e]
        have : n < k := Nat.blt_eq.mp e
        show min n k + 1 = min (n + 1) k
        omega

/-- the slots of one mode counted in a family -/
theorem count_block (C : List ℕ) (n i i' : ℕ) : ∀ l : List (ℕ × ℕ), (∀ a ∈ l, a.1 = i') →
    (cavity C n).count [i] l = cond (Nat.beq i' i) l.length 0
  | [], _ => by cases Nat.beq i' i <;> rfl
  | a :: l, h => by
      show cond ([a.1] == [i]) 1 0 + (cavity C n).count [i] l = _
      rw [count_block C n i i' l (fun b hb => h b (List.mem_cons_of_mem a hb)), h a (List.mem_cons_self ..),
        single_beq]
      cases Nat.beq i' i
      · rfl
      · show 1 + l.length = l.length + 1
        exact Nat.add_comm _ _

theorem sum_range (f : ℕ → ℕ) : ∀ r, sum f (List.range r) = sumBelow f r
  | 0 => rfl
  | r + 1 => by
      rw [List.range_succ, sum_append, sum_range f r]
      show sumBelow f r + (f r + 0) = sumBelow f r + f r
      rw [Nat.add_zero]

/-- CONVERSELY, every arrangement at budget `E` is the profile of a record of weight `E`, when each
mode has `E + 1` slots: the record that fills the first `kᵢ` slots of mode `i` -/
theorem cavity_state_profile (C : List ℕ) (E : ℕ) (s : List ℕ) (hs : s ∈ states C E) :
    ∃ p ∈ (cavity C (E + 1)).lift.window,
      (cavity C (E + 1)).lift.box p = s ∧ (cavity C (E + 1)).lift.weight p = E := by
  have hlen : s.length = C.length := (states_books C E s hs).1
  have hbox : (cavity C (E + 1)).lift.box
      ((cavity C (E + 1)).restrict fun a => Nat.blt a.2 (s.getD a.1 0)) = s := by
    rw [box_restrict, cavity_fams, List.map_map]
    refine Eq.trans ?_ (map_getD_range s)
    rw [hlen]
    refine List.map_congr_left (fun i hi => ?_)
    have hi' : i < C.length := List.mem_range.mp hi
    show sum (fun a : ℕ × ℕ => cond ([a.1] == [i]) 1 0)
        (((List.range C.length).flatMap fun i => (List.range (E + 1)).map fun j => (i, j)).filter
          fun a => Nat.blt a.2 (s.getD a.1 0)) = s.getD i 0
    rw [List.filter_flatMap, sum_flatMap]
    have hblock : ∀ i' ∈ List.range C.length,
        sum (fun a : ℕ × ℕ => cond ([a.1] == [i]) 1 0)
          (((List.range (E + 1)).map fun j => (i', j)).filter fun a => Nat.blt a.2 (s.getD a.1 0))
        = cond (Nat.beq i i') (s.getD i 0) 0 := by
      intro i' _
      have hb := count_block C (E + 1) i i'
        (((List.range (E + 1)).map fun j => (i', j)).filter fun a => Nat.blt a.2 (s.getD a.1 0))
        (fun a ha => by
          obtain ⟨j, _, e⟩ := List.mem_map.mp (List.mem_filter.mp ha).1
          rw [← e])
      refine hb.trans ?_
      rw [List.filter_map, List.length_map]
      have hl : ((List.range (E + 1)).filter ((fun a : ℕ × ℕ => Nat.blt a.2 (s.getD a.1 0))
          ∘ fun j => (i', j))).length = s.getD i' 0 := by
        rw [show ((fun a : ℕ × ℕ => Nat.blt a.2 (s.getD a.1 0)) ∘ fun j => (i', j))
            = fun j => Nat.blt j (s.getD i' 0) from rfl, length_filter_blt]
        have := states_rides_le C E s hs i'
        omega
      rw [hl]
      cases e : Nat.beq i' i
      · cases e2 : Nat.beq i i'
        · rfl
        · rw [Nat.eq_of_beq_eq_true e2, Nat.beq_refl] at e; exact Bool.noConfusion e
      · rw [Nat.eq_of_beq_eq_true e, Nat.beq_refl]
    rw [sum_congr_mem _ _ _ hblock, sum_range]
    exact single_lt i C.length hi' _
  refine ⟨_, restrict_mem _ _, hbox, ?_⟩
  rw [← cavity_spend C E, hbox]
  exact (states_books C E s hs).2

/-- a label is its own label, read on the list -/
theorem beq_self_list : ∀ F : List ℕ, (F == F) = true
  | [] => rfl
  | x :: F => by
      show (x == x && F == F) = true
      rw [beq_self_list F, Bool.and_true]
      exact Nat.beq_refl x

/-- the first appearances have no repeats -/
theorem firsts_nodup : ∀ L : List (List ℕ), (firsts L).Nodup
  | [] => List.Pairwise.nil
  | F :: L => by
      show (F :: (firsts L).filter (fun G => !(G == F))).Nodup
      refine List.nodup_cons.2 ⟨fun h => ?_, (firsts_nodup L).filter _⟩
      have := (List.mem_filter.1 h).2
      rw [beq_self_list] at this
      exact Bool.false_ne_true this

/-- two listings without repeats and with the same members have the same length -/
theorem length_eq_of_mem_iff {α : Type} {L M : List α} (hL : L.Nodup) (hM : M.Nodup)
    (h : ∀ x, x ∈ L ↔ x ∈ M) : L.length = M.length :=
  Nat.le_antisymm (hL.subperm (fun x hx => (h x).1 hx)).length_le
    (hM.subperm (fun x hx => (h x).2 hx)).length_le

/-- (J1) THE COUNT IS THE STATION'S OWN READING: `Ω(C, E)` is the number of distinct profiles
of the records of weight `E` one level up, in the lifted cavity with `E + 1` slots a mode -/
theorem omega_station (C : List ℕ) (hpos : ∀ f ∈ C, 1 ≤ f) (E : ℕ) :
    Physics.OneBudget.Omega C E = (firsts (((cavity C (E + 1)).lift.window.filter
      (fun p => (cavity C (E + 1)).lift.weight p == E)).map (cavity C (E + 1)).lift.box)).length := by
  refine length_eq_of_mem_iff (Physics.OneBudget.states_nodup C E) (firsts_nodup _)
    (fun s => ⟨fun hs => ?_, fun hs => ?_⟩)
  · obtain ⟨p, hp, hb, hw⟩ := cavity_state_profile C E s hs
    exact firsts_mem (List.mem_map.2
      ⟨p, List.mem_filter.2 ⟨hp, by rw [hw]; exact decide_eq_true rfl⟩, hb⟩)
  · obtain ⟨p, hp, rfl⟩ := List.mem_map.1 (mem_firsts hs)
    have hw : (cavity C (E + 1)).lift.weight p = E := of_decide_eq_true (List.mem_filter.1 hp).2
    have := cavity_profile_state C hpos E p
    rwa [hw] at this

/-! ## (iv) A number's prime families -/

section Number
variable {M : Type}

/-- the station of a number's prime atoms with multiplicity: the family of an atom is its prime,
its weight the cost `c` of the prime, in any additive currency `M` -/
def number (n : ℕ+) (c : ℕ → M) : Station ℕ M := ⟨factorListC n, fun q => [q], c⟩

/-- the occupied atoms of any record are a prime record -/
theorem number_record (n : ℕ+) (c : ℕ → M) (p : List Bool) :
    (∀ q ∈ occ (number n c).window p, Nat.Prime q)
      ∧ List.Pairwise (· ≤ ·) (occ (number n c).window p) :=
  ⟨fun q hq => factorListC_primes n q ((occ_sublist _ p).subset hq),
    (factorListC_sorted n).sublist (occ_sublist _ p)⟩

/-- the all-ones record occupies the number's own prime record -/
theorem number_full_occ (n : ℕ+) (c : ℕ → M) :
    occ (number n c).window ((number n c).restrict fun _ => true) = (boseEquivC n).1 := by
  show occ (number n c).window ((number n c).window.map fun _ => true) = _
  rw [occ_map]
  exact List.filter_eq_self.mpr (fun _ _ => rfl)

/-- the all-ones record's profile lists each prime family's rides: the family sizes -/
theorem number_full_box [AddCommMonoid M] (n : ℕ+) (c : ℕ → M) :
    (number n c).lift.box ((number n c).restrict fun _ => true)
      = (number n c).fams.map fun F => (number n c).size F := by
  rw [box_restrict]
  exact congrArg (fun L => (number n c).fams.map fun F => (number n c).count F L)
    (List.filter_eq_self.mpr (fun _ _ => rfl))

variable [AddCancelCommMonoid M]

/-- a cost that adds on products of positive numbers, added over a list of primes, is the cost of
their product -/
theorem sum_cost (c : ℕ → M) (hc : ∀ a b, 0 < a → 0 < b → c (a * b) = c a + c b) :
    ∀ L : List ℕ, (∀ q ∈ L, Nat.Prime q) → sum c L = c L.prod
  | [], _ => by
      show 0 = c 1
      have h : c 1 + 0 = c 1 + c 1 := (add_zero (c 1)).trans (hc 1 1 Nat.one_pos Nat.one_pos)
      exact add_left_cancel h
  | q :: L, hL => by
      have hL' : ∀ r ∈ L, Nat.Prime r := fun r hr => hL r (List.mem_cons_of_mem q hr)
      show c q + sum c L = c (q * L.prod)
      rw [sum_cost c hc L hL', hc q L.prod (hL q (List.mem_cons_self ..)).pos (prod_pos_of_primes L hL')]

/-- the weight of a record is the cost of the product of its occupied atoms -/
theorem number_weight (n : ℕ+) (c : ℕ → M) (hc : ∀ a b, 0 < a → 0 < b → c (a * b) = c a + c b)
    (p : List Bool) :
    (number n c).lift.weight p = c (occ (number n c).window p).prod :=
  sum_cost c hc _ (number_record n c p).1

/-- THE NUMBER OF A RECORD: its occupied atoms are a prime record, through `boseEquivC` a number,
and the record's weight is that number's cost -/
theorem number_equiv (n : ℕ+) (c : ℕ → M) (hc : ∀ a b, 0 < a → 0 < b → c (a * b) = c a + c b)
    (p : List Bool) :
    ∃ r : PrimeRecord, r.1 = occ (number n c).window p
      ∧ (number n c).lift.weight p = c (boseEquivC.symm r : ℕ) :=
  ⟨⟨_, number_record n c p⟩, rfl, number_weight n c hc p⟩

/-- THE ALL-ONES RECORD is a lifted unit; it occupies the number's own prime record and weighs the
number's cost -/
theorem number_full (n : ℕ+) (c : ℕ → M) (hc : ∀ a b, 0 < a → 0 < b → c (a * b) = c a + c b) :
    (number n c).restrict (fun _ => true) ∈ (number n c).lift.window
      ∧ occ (number n c).window ((number n c).restrict fun _ => true) = (boseEquivC n).1
      ∧ (number n c).lift.weight ((number n c).restrict fun _ => true) = c n := by
  refine ⟨restrict_mem _ _, number_full_occ n c, ?_⟩
  rw [number_weight n c hc, number_full_occ, boseEquivC_apply, factorListC_prod n.pos]

end Number

/-! ## (iv) The number weighed in its constructive logarithm

The cost of an atom `q` is its constructive logarithm `LogRatio.log q` (the library's own cost of a
positive number, read on the atom `q` as a positive number by `Nat.toPNat'`).
The station's sum is then the `log_add` fold: the weight of the full record IS `lfta_C`. -/


/-- the constructive logarithm adds on products of positive numbers -/
theorem logCost_atom_add (a b : ℕ) (ha : 0 < a) (hb : 0 < b) :
    LogRatio.log (a * b).toPNat' = LogRatio.log a.toPNat' + LogRatio.log b.toPNat' := by
  have e : (a * b).toPNat' = a.toPNat' * b.toPNat' := PNat.eq (by
    rw [PNat.mul_coe, PNat.toPNat'_coe (Nat.mul_pos ha hb), PNat.toPNat'_coe ha,
      PNat.toPNat'_coe hb])
  rw [e]
  rfl

/-- THE STATION'S SUM IS THE `log_add` FOLD: over a list of primes, the atoms' constructive
logarithms added in the station are `log_add_list` of the list -/
theorem sum_logCost (L : List ℕ) (hL : ∀ q ∈ L, Nat.Prime q) :
    sum (fun q => LogRatio.log q.toPNat') L = log_add_list (primesToPNat L) := by
  induction L with
  | nil => rfl
  | cons q L ih =>
      have hq : 0 < q := (hL q (List.mem_cons_self ..)).pos
      have hstep : primesToPNat (q :: L) = Nat.toPNat q hq :: primesToPNat L :=
        List.filterMap_cons_some (dite_eq_left hq)
      rw [hstep]
      show LogRatio.log q.toPNat' + sum (fun q => LogRatio.log q.toPNat') L
        = log_add (logEquivPNat.invFun (Nat.toPNat q hq)) (log_add_list (primesToPNat L))
      rw [ih (fun r hr => hL r (List.mem_cons_of_mem q hr))]
      have e : q.toPNat' = Nat.toPNat q hq := PNat.eq (PNat.toPNat'_coe hq)
      rw [e]
      rfl

/-- THE LFTA IS A WEIGHT STATEMENT: the full record of `n`'s prime atoms, each weighed in its
constructive logarithm, weighs the constructive logarithm of `n` (`lfta_C`, read as the station's
sum) -/
theorem number_lfta (n : ℕ+) :
    (number n fun q => LogRatio.log q.toPNat').lift.weight
        ((number n fun q => LogRatio.log q.toPNat').restrict fun _ => true)
      = logEquivPNat.symm n := by
  show sum (fun q => LogRatio.log q.toPNat')
      (occ (number n fun q => LogRatio.log q.toPNat').window
        ((number n fun q => LogRatio.log q.toPNat').restrict fun _ => true)) = _
  rw [number_full_occ, lfta_C n]
  exact sum_logCost _ (boseEquivC n).2.1

/-- THE WEIGHT OF ANY RECORD, in the constructive logarithm: the occupied atoms are a prime record
`r`, and the record weighs the constructive logarithm of the number `boseEquivC.symm r` -/
theorem number_log_equiv (n : ℕ+) (p : List Bool) :
    ∃ r : PrimeRecord, r.1 = occ (number n fun q => LogRatio.log q.toPNat').window p
      ∧ (number n fun q => LogRatio.log q.toPNat').lift.weight p = logEquivPNat.symm (boseEquivC.symm r) := by
  obtain ⟨r, hr, hw⟩ := number_equiv n (fun q => LogRatio.log q.toPNat') logCost_atom_add p
  refine ⟨r, hr, hw.trans (congrArg LogRatio.log (PNat.coe_toPNat' (boseEquivC.symm r)))⟩

end Station
end InformationTheory
