-- EGPT — Electronic Graph Paper Theory
-- Copyright (C) 2026 Essam Abadir
-- Licensed under the DeSciX Community Source Code License (DCSL) v1.0.
-- See LICENSE and DeSciX_Community_License_v1.pdf in the repository root.
-- Provided WITHOUT ANY WARRANTY. See the DCSL for details.

module

public import InformationTheory.Basic
public import LongWay.Common.TwoReadings
public import LongWay.Common.TwoStages

/-!
# The source's listing of records

A record of `N` flips is a `List Bool` (`RandomWalkPath`); its mass is its number of trues
(`numOnes`). The records of length `N` are the addresses of depth `N`, `TwoStages.allAddr N`,
listed by recursion; `keep m` keeps the records of a list with `m` trues;
`swarm A m = keep m (allAddr A)`. These are facts about the listing
alone: the physics modules (`ThermalTick`, `InverseSquare`, `Counted`, `HopClasses`, …) read
them.

## Main statements
* `Records.records_choose` — the records of `N` flips with `f` trues number `C(N, f)`.
* `Records.swarm_count` — the swarm of mass `m` on `A` flips has `C(A, m)` records.
* `Records.records_complete` — every record is a member of `allAddr` of its length.
* `Records.mem_swarm_iff` — a record is in `swarm A m` exactly when its length is `A` and its mass
  is `m`.
* `Records.split_mem`, `split_exists`, `split_swarm` — a record of `a + b` flips is in the swarm of
  mass `m` exactly when its two parts are in swarms whose masses add to `m`, also read through
  `TwoStages.split`.

No statement here uses `Classical.choice`.
-/

@[expose] public section

namespace InformationTheory
namespace Records

open TwoReadings
open TwoStages (allAddr)

/-! ## The listing, counted -/

/-- the records in a list with exactly `f` forward hops, counted -/
def countWith (f : ℕ) : List RandomWalkPath → ℕ
  | [] => 0
  | p :: L => cond (Nat.beq (numOnes p) f) 1 0 + countWith f L

theorem numOnes_true (p : RandomWalkPath) : numOnes (true :: p) = numOnes p + 1 := by
  simp [numOnes]

theorem numOnes_false (p : RandomWalkPath) : numOnes (false :: p) = numOnes p := by
  simp [numOnes]

theorem countWith_append (f : ℕ) : ∀ L L' : List RandomWalkPath,
    countWith f (L ++ L') = countWith f L + countWith f L'
  | [], L' => by simp only [List.nil_append, countWith, Nat.zero_add]
  | p :: L, L' => by
      simp only [List.cons_append, countWith, countWith_append f L L', Nat.add_assoc]

theorem countWith_true_succ (f : ℕ) : ∀ L : List RandomWalkPath,
    countWith (f + 1) (L.map (List.cons true)) = countWith f L
  | [] => rfl
  | p :: L => by
      simp only [List.map_cons, countWith, numOnes_true, countWith_true_succ f L]
      rfl

theorem countWith_true_zero : ∀ L : List RandomWalkPath, countWith 0 (L.map (List.cons true)) = 0
  | [] => rfl
  | p :: L => by
      simp only [List.map_cons, countWith, numOnes_true, countWith_true_zero L]
      rfl

theorem countWith_false (f : ℕ) : ∀ L : List RandomWalkPath,
    countWith f (L.map (List.cons false)) = countWith f L
  | [] => rfl
  | p :: L => by
      simp only [List.map_cons, countWith, numOnes_false, countWith_false f L]

/-- THE RECORDS COUNTED. The records of `N` hops with `f` forward hops number `C(N, f)`: a count
of lists, by recursion, through Pascal's rule. The records of length n are the addresses of
depth n. -/
theorem records_choose : ∀ N f : ℕ, countWith f (allAddr N) = N.choose f
  | 0, 0 => rfl
  | 0, _ + 1 => rfl
  | N + 1, 0 => by
      rw [allAddr, countWith_append, countWith_true_zero, countWith_false, records_choose N 0,
        Nat.choose_zero_right, Nat.choose_zero_right]
  | N + 1, f + 1 => by
      rw [allAddr, countWith_append, countWith_true_succ, countWith_false, records_choose N f,
        records_choose N (f + 1), Nat.choose_succ_succ]

theorem numOnes_append (p q : List Bool) : numOnes (p ++ q) = numOnes p + numOnes q :=
  List.count_append ..

theorem numOnes_reverse (p : List Bool) : numOnes p.reverse = numOnes p :=
  List.count_reverse ..

/-! ## Keeping the records of one mass -/

/-- the records of a list with exactly `m` trues, kept in order -/
def keep (m : ℕ) : List RandomWalkPath → List RandomWalkPath
  | [] => []
  | p :: L => cond (Nat.beq (numOnes p) m) (p :: keep m L) (keep m L)

/-- the arrangements of a swarm of mass `m` on `A` cells -/
def swarm (A m : ℕ) : List RandomWalkPath := keep m (allAddr A)

theorem keep_append (m : ℕ) : ∀ L L' : List RandomWalkPath, keep m (L ++ L') = keep m L ++ keep m L'
  | [], _ => rfl
  | p :: L, L' => by
      cases h : Nat.beq (numOnes p) m <;>
        simp only [List.cons_append, keep, h, Bool.cond_true, Bool.cond_false, keep_append m L L']

theorem keep_true_succ (f : ℕ) : ∀ L : List RandomWalkPath,
    keep (f + 1) (L.map (List.cons true)) = (keep f L).map (List.cons true)
  | [] => rfl
  | p :: L => by
      have e : Nat.beq (numOnes (true :: p)) (f + 1) = Nat.beq (numOnes p) f := by
        rw [numOnes_true]; rfl
      cases h : Nat.beq (numOnes p) f <;>
        simp only [List.map_cons, keep, e, h, Bool.cond_true, Bool.cond_false, keep_true_succ f L]

theorem keep_true_zero : ∀ L : List RandomWalkPath, keep 0 (L.map (List.cons true)) = []
  | [] => rfl
  | p :: L => by
      have e : Nat.beq (numOnes (true :: p)) 0 = false := by rw [numOnes_true]; rfl
      simp only [List.map_cons, keep, e, Bool.cond_false, keep_true_zero L]

theorem keep_false (f : ℕ) : ∀ L : List RandomWalkPath,
    keep f (L.map (List.cons false)) = (keep f L).map (List.cons false)
  | [] => rfl
  | p :: L => by
      have e : Nat.beq (numOnes (false :: p)) f = Nat.beq (numOnes p) f := by rw [numOnes_false]
      cases h : Nat.beq (numOnes p) f <;>
        simp only [List.map_cons, keep, e, h, Bool.cond_true, Bool.cond_false, keep_false f L]

/-- the records of length n are the addresses of depth n -/
theorem keep_records_succ (f n : ℕ) :
    keep (f + 1) (allAddr (n + 1))
      = (keep f (allAddr n)).map (List.cons true) ++ (keep (f + 1) (allAddr n)).map (List.cons false) := by
  rw [allAddr, keep_append, keep_true_succ, keep_false]

theorem cnt_keep (f : ℕ) : ∀ L : List RandomWalkPath, (cnt (keep f L) : ℤ) = countWith f L
  | [] => rfl
  | p :: L => by
      cases h : Nat.beq (numOnes p) f
      · simp only [keep, countWith, h, Bool.cond_false]
        rw [cnt_keep f L]; push_cast; ring
      · simp only [keep, countWith, h, Bool.cond_true]
        show 1 + (cnt (keep f L) : ℤ) = _
        rw [cnt_keep f L]; push_cast; ring

/-- the swarm of mass `m` on `A` cells has `C(A, m)` arrangements -/
theorem swarm_count (A m : ℕ) : (cnt (swarm A m) : ℤ) = A.choose m := by
  rw [swarm, cnt_keep, records_choose]

theorem mem_keep {m : ℕ} {p : RandomWalkPath} : ∀ {L : List RandomWalkPath}, p ∈ keep m L → p ∈ L
  | [], h => h
  | q :: L, h => by
      cases hq : Nat.beq (numOnes q) m
      · simp only [keep, hq, Bool.cond_false] at h; exact List.mem_cons_of_mem q (mem_keep h)
      · simp only [keep, hq, Bool.cond_true] at h
        rcases List.mem_cons.mp h with e | h'
        · rw [e]; exact List.mem_cons_self ..
        · exact List.mem_cons_of_mem q (mem_keep h')

/-- the records of length n are the addresses of depth n -/
theorem mem_records : ∀ (A : ℕ) (p : RandomWalkPath), p ∈ allAddr A → p.length = A
  | 0, p, h => by
      rcases List.mem_cons.mp h with e | h'
      · rw [e]; rfl
      · exact absurd h' List.not_mem_nil
  | A + 1, p, h => by
      rw [allAddr, List.mem_append] at h
      rcases h with h | h
      · obtain ⟨q, hq, e⟩ := List.mem_map.mp h
        rw [← e]; show q.length + 1 = A + 1; rw [mem_records A q hq]
      · obtain ⟨q, hq, e⟩ := List.mem_map.mp h
        rw [← e]; show q.length + 1 = A + 1; rw [mem_records A q hq]

theorem len_swarm {A m : ℕ} {p : RandomWalkPath} (h : p ∈ swarm A m) : p.length = A :=
  mem_records A p (mem_keep h)

/-! ## The listing is complete -/

/-- THE LISTING IS COMPLETE. Every record is a member of `allAddr` of its length: the records of
length n are the addresses of depth n. -/
theorem records_complete : ∀ p : List Bool, p ∈ allAddr p.length
  | [] => List.mem_cons_self ..
  | true :: p => by
      show true :: p ∈ (allAddr p.length).map (List.cons true) ++ (allAddr p.length).map (List.cons false)
      exact List.mem_append_left _ (List.mem_map.mpr ⟨p, records_complete p, rfl⟩)
  | false :: p => by
      show false :: p ∈ (allAddr p.length).map (List.cons true) ++ (allAddr p.length).map (List.cons false)
      exact List.mem_append_right _ (List.mem_map.mpr ⟨p, records_complete p, rfl⟩)

/-- every record of length `A` is a member of `allAddr A`: the records of length n are the addresses
of depth n -/
theorem records_complete_of_length (A : ℕ) (p : List Bool) (hA : p.length = A) : p ∈ allAddr A := by
  rw [← hA]; exact records_complete p

/-- a record of mass `m` in a list is kept by `keep m` -/
theorem mem_keep_of {m : ℕ} {p : RandomWalkPath} (hm : numOnes p = m) :
    ∀ {L : List RandomWalkPath}, p ∈ L → p ∈ keep m L
  | [], h => h
  | q :: L, h => by
      rcases List.mem_cons.mp h with e | h'
      · subst e
        have hb : Nat.beq (numOnes p) m = true := by rw [hm]; exact Nat.beq_refl m
        simp only [keep, hb, Bool.cond_true]
        exact List.mem_cons_self ..
      · cases hq : Nat.beq (numOnes q) m
        · simp only [keep, hq, Bool.cond_false]; exact mem_keep_of hm h'
        · simp only [keep, hq, Bool.cond_true]; exact List.mem_cons_of_mem q (mem_keep_of hm h')

/-- what `keep m` keeps has mass `m` -/
theorem keep_mass {m : ℕ} {p : RandomWalkPath} : ∀ {L : List RandomWalkPath}, p ∈ keep m L → numOnes p = m
  | [], h => absurd h List.not_mem_nil
  | q :: L, h => by
      cases hq : Nat.beq (numOnes q) m
      · simp only [keep, hq, Bool.cond_false] at h; exact keep_mass h
      · simp only [keep, hq, Bool.cond_true] at h
        rcases List.mem_cons.mp h with e | h'
        · rw [e]; exact Nat.eq_of_beq_eq_true hq
        · exact keep_mass h'

/-- a record of length `A` with `m` trues is a member of `swarm A m` -/
theorem mem_swarm (A m : ℕ) (p : List Bool) (hA : p.length = A) (hm : numOnes p = m) : p ∈ swarm A m :=
  mem_keep_of hm (records_complete_of_length A p hA)

/-- THE SWARM IS EXACTLY THE RECORDS OF ITS LENGTH AND MASS. -/
theorem mem_swarm_iff (A m : ℕ) (p : List Bool) : p ∈ swarm A m ↔ p.length = A ∧ numOnes p = m :=
  ⟨fun h => ⟨len_swarm h, keep_mass h⟩, fun h => mem_swarm A m p h.1 h.2⟩

/-! ## The split of a record -/

/-- (K2) THE SPLIT. For `p₁` of length `a` and `p₂` of length `b`: `p₁ ++ p₂` is in
`swarm (a + b) m` exactly when each part is in the swarm of its own mass and the masses add to
`m`. -/
theorem split_mem (a b m : ℕ) (p₁ p₂ : List Bool) (h₁ : p₁.length = a) (h₂ : p₂.length = b) :
    p₁ ++ p₂ ∈ swarm (a + b) m
      ↔ p₁ ∈ swarm a (numOnes p₁) ∧ p₂ ∈ swarm b (numOnes p₂) ∧ numOnes p₁ + numOnes p₂ = m := by
  rw [mem_swarm_iff, mem_swarm_iff, mem_swarm_iff, List.length_append, numOnes_append]
  exact ⟨fun h => ⟨⟨h₁, rfl⟩, ⟨h₂, rfl⟩, h.2⟩, fun h => ⟨by rw [h₁, h₂], h.2.2⟩⟩

/-- (K2) THE SPLIT, with the masses named: `p₁ ++ p₂ ∈ swarm (a + b) m` exactly when there are
masses `m₁ + m₂ = m` with `p₁ ∈ swarm a m₁` and `p₂ ∈ swarm b m₂`. -/
theorem split_exists (a b m : ℕ) (p₁ p₂ : List Bool) (h₁ : p₁.length = a) (h₂ : p₂.length = b) :
    p₁ ++ p₂ ∈ swarm (a + b) m
      ↔ ∃ m₁ m₂ : ℕ, m₁ + m₂ = m ∧ p₁ ∈ swarm a m₁ ∧ p₂ ∈ swarm b m₂ := by
  rw [split_mem a b m p₁ p₂ h₁ h₂]
  constructor
  · intro h
    exact ⟨numOnes p₁, numOnes p₂, h.2.2, h.1, h.2.1⟩
  · intro h
    obtain ⟨m₁, m₂, hm, hp₁, hp₂⟩ := h
    have e₁ : numOnes p₁ = m₁ := ((mem_swarm_iff a m₁ p₁).mp hp₁).2
    have e₂ : numOnes p₂ = m₂ := ((mem_swarm_iff b m₂ p₂).mp hp₂).2
    rw [e₁, e₂]
    exact ⟨hp₁, hp₂, hm⟩

/-- (K2) THE SPLIT THROUGH `TwoStages.split`: an address of depth `a + b` is in the swarm of mass
`m` exactly when its two stages are in swarms whose masses add to `m`. -/
theorem split_swarm (a b m : ℕ) (l : TwoStages.Addr (a + b)) :
    l.1 ∈ swarm (a + b) m
      ↔ ∃ m₁ m₂ : ℕ, m₁ + m₂ = m ∧ ((TwoStages.split a b) l).1.1 ∈ swarm a m₁
          ∧ ((TwoStages.split a b) l).2.1 ∈ swarm b m₂ := by
  have h := split_exists a b m ((TwoStages.split a b) l).1.1 ((TwoStages.split a b) l).2.1
    ((TwoStages.split a b) l).1.2 ((TwoStages.split a b) l).2.2
  rwa [show ((TwoStages.split a b) l).1.1 ++ ((TwoStages.split a b) l).2.1 = l.1
    from List.take_append_drop a l.1] at h

end Records
end InformationTheory
