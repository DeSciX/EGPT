-- EGPT — Electronic Graph Paper Theory
-- Copyright (C) 2026 Essam Abadir
-- Licensed under the DeSciX Community Source Code License (DCSL) v1.0.
-- See LICENSE and DeSciX_Community_License_v1.pdf in the repository root.
-- Provided WITHOUT ANY WARRANTY. See the DCSL for details.

module
public import Mathlib.Data.Nat.Choose.Basic
public import InformationTheory.Physics.Common

/-!
# Wave interference explained by particle paths

The Bose–Einstein states of `M` quanta in `N` modes (`SymFin N M`, multisets of size `M` over
`Fin N`) are coded injectively by programs (`ComputerProgram`, bit lists), each of length
`ceilLog2 (Nat.multichoose N M)`: the information content of the state space.

## Main definitions

* `ceilLog2` -- the bits to tell `k` things apart, `⌈log₂ k⌉`, by `Nat.log2`.
* `symFinEquivFin` -- stars and bars: `SymFin N M ≃ Fin (Nat.multichoose N M)`, by recursion on
  `N` and `M` along `Nat.multichoose`'s own recursion.
* `fixedWidthCode` -- the fixed-width binary code `Fin k → ComputerProgram`, of length
  `ceilLog2 k`, with its left inverse `bitsToNat`.
* `WaveInterferenceExplainedByParticlePaths` and its proof `waveParticleDualityDisproved`.

## Free of choice

Mathlib's `Multiset.erase` (and so `Sym.erase`, `Sym.e1`, `Sym.e2`) and `Multiset.map_injective`
depend on `Classical.choice`, through their proofs. This file does not use them: it erases one
copy of an element by `List.erase` lifted to multisets with its own proof that permutations are
respected (`perm_erase_C`), and proves every round trip by induction on lists. Every declaration
here closes on `propext` and `Quot.sound` at most. The same statement over the occupancy vectors
`OmegaUD N M` is its corollary across `udStateEquivMultiset`, in
`InformationTheory.Transport.Physics.WaveParticle`.

## Tags

physics, Bose–Einstein, stars and bars, binary code, information content
-/

@[expose] public section

set_option linter.style.header false
set_option linter.style.longLine false
set_option linter.unusedVariables false

namespace InformationTheory.Physics.WaveParticle

open InformationTheory InformationTheory.Physics.Common

/-! ## Erasing one copy of an element, on lists and multisets -/

section Erase

variable {α : Type} [DecidableEq α]

/-- `x` not `a`: erasing `a` from `x :: l` keeps `x` in front. -/
theorem erase_cons_ne_C {a x : α} (l : List α) (h : x ≠ a) : (x :: l).erase a = x :: l.erase a :=
  List.erase_cons_tail (fun e => h (beq_iff_eq.mp e))

/-- `List.erase` respects permutations (Mathlib's `List.Perm.erase` depends on choice). -/
theorem perm_erase_C {l₁ l₂ : List α} (p : l₁.Perm l₂) (a : α) :
    (l₁.erase a).Perm (l₂.erase a) := by
  induction p with
  | nil => exact List.Perm.refl _
  | cons x _ ih =>
    by_cases h : x = a
    · subst h; rw [List.erase_cons_head, List.erase_cons_head]; assumption
    · rw [erase_cons_ne_C _ h, erase_cons_ne_C _ h]; exact ih.cons x
  | swap x y l =>
    by_cases hy : y = a <;> by_cases hx : x = a
    · subst hy; subst hx; exact List.Perm.refl _
    · subst hy; rw [List.erase_cons_head, erase_cons_ne_C _ hx, List.erase_cons_head]
    · subst hx; rw [erase_cons_ne_C _ hy, List.erase_cons_head, List.erase_cons_head]
    · rw [erase_cons_ne_C _ hy, erase_cons_ne_C _ hx, erase_cons_ne_C _ hx, erase_cons_ne_C _ hy]
      exact List.Perm.swap x y _
  | trans _ _ ih₁ ih₂ => exact ih₁.trans ih₂

/-- Erasing a member shortens a list by one. -/
theorem length_erase_C {a : α} : ∀ {l : List α}, a ∈ l → (l.erase a).length + 1 = l.length
  | [], h => nomatch h
  | x :: l, h => by
    by_cases hx : x = a
    · subst hx; rw [List.erase_cons_head]; rfl
    · rw [erase_cons_ne_C _ hx]
      have hl : a ∈ l := by
        rcases List.mem_cons.mp h with e | e
        · exact absurd e.symm hx
        · exact e
      show (l.erase a).length + 1 + 1 = l.length + 1
      rw [length_erase_C hl]

/-- A member put back in front of the erased list gives a permutation of the list. -/
theorem perm_cons_erase_C {a : α} : ∀ {l : List α}, a ∈ l → l.Perm (a :: l.erase a)
  | [], h => nomatch h
  | x :: l, h => by
    by_cases hx : x = a
    · subst hx; rw [List.erase_cons_head]
    · rw [erase_cons_ne_C _ hx]
      have hl : a ∈ l := by
        rcases List.mem_cons.mp h with e | e
        · exact absurd e.symm hx
        · exact e
      exact ((perm_cons_erase_C hl).cons x).trans (List.Perm.swap a x _)

/-- Erase one copy of `a` from a multiset, choice-free. -/
def eraseC (a : α) (s : Multiset α) : Multiset α :=
  Quot.liftOn s (fun l => (l.erase a : Multiset α))
    (fun _ _ p => Quot.sound (perm_erase_C p a))

theorem card_eraseC {a : α} {s : Multiset α} (h : a ∈ s) :
    Multiset.card (eraseC a s) + 1 = Multiset.card s := by
  induction s using Quot.inductionOn with
  | h l => exact length_erase_C (Multiset.mem_coe.mp h)

theorem cons_eraseC {a : α} {s : Multiset α} (h : a ∈ s) : a ::ₘ eraseC a s = s := by
  induction s using Quot.inductionOn with
  | h l => exact (Quot.sound (perm_cons_erase_C (Multiset.mem_coe.mp h))).symm

theorem eraseC_cons (a : α) (s : Multiset α) : eraseC a (a ::ₘ s) = s := by
  induction s using Quot.inductionOn with
  | h l => exact congrArg (fun l : List α => (l : Multiset α)) (List.erase_cons_head a l)

end Erase

/-! ## Stars and bars: `SymFin N M ≃ Fin (Nat.multichoose N M)` -/

/-- Lowering every nonzero mode index and raising it again gives the list back. -/
theorem map_succ_pmap_pred {n : ℕ} : ∀ (l : List (Fin (n + 1))) (h : ∀ x ∈ l, x ≠ 0),
    List.map Fin.succ (l.pmap (fun x hx => Fin.pred x hx) h) = l
  | [], _ => rfl
  | x :: l, h => by
    show Fin.succ (Fin.pred x _) :: List.map Fin.succ (l.pmap _ _) = x :: l
    rw [Fin.succ_pred, map_succ_pmap_pred l]

/-- Raising every mode index and lowering it again gives the list back. -/
theorem pmap_pred_map_succ {n : ℕ} : ∀ (l : List (Fin n)) (h : ∀ x ∈ l.map Fin.succ, x ≠ 0),
    List.pmap (fun x hx => Fin.pred x hx) (l.map Fin.succ) h = l
  | [], _ => rfl
  | x :: l, h => by
    show Fin.pred (Fin.succ x) _ :: List.pmap _ (l.map Fin.succ) _ = x :: l
    rw [Fin.pred_succ, pmap_pred_map_succ l]

/-- The states with no quantum in mode `0` are the states over the remaining modes. -/
def noZeroEquiv (n k : ℕ) : { s : Sym (Fin (n + 1)) k // (0 : Fin (n + 1)) ∉ s } ≃ Sym (Fin n) k where
  toFun s := ⟨s.1.1.pmap (fun x hx => Fin.pred x hx)
      (fun x hx e => s.2 (e ▸ hx)), by rw [Multiset.card_pmap]; exact s.1.2⟩
  invFun t := ⟨Sym.map Fin.succ t, fun h => by
      rcases (Sym.mem_map).mp h with ⟨x, _, e⟩
      exact Fin.succ_ne_zero x e⟩
  left_inv s := by
    obtain ⟨⟨m, hm⟩, h0⟩ := s
    apply Subtype.ext; apply Sym.ext
    show Multiset.map Fin.succ (m.pmap (fun x hx => Fin.pred x hx) _) = m
    induction m using Quot.inductionOn with
    | h l => exact congrArg Multiset.ofList (map_succ_pmap_pred l _)
  right_inv t := by
    obtain ⟨m, hm⟩ := t
    apply Sym.ext
    show (Multiset.map Fin.succ m).pmap (fun x hx => Fin.pred x hx) _ = m
    induction m using Quot.inductionOn with
    | h l => exact congrArg Multiset.ofList (pmap_pred_map_succ l _)

/-- The states with a quantum in mode `0`: take that quantum out. -/
def withZeroEquiv (n k : ℕ) :
    { s : Sym (Fin (n + 1)) (k + 1) // (0 : Fin (n + 1)) ∈ s } ≃ Sym (Fin (n + 1)) k where
  toFun s := ⟨eraseC 0 s.1.1, Nat.succ.inj ((card_eraseC s.2).trans s.1.2)⟩
  invFun t := ⟨Sym.cons 0 t, Sym.mem_cons_self 0 t⟩
  left_inv s := Subtype.ext (Sym.ext (cons_eraseC s.2))
  right_inv t := Sym.ext (eraseC_cons 0 t.1)

/-- No state of `k + 1` quanta over no modes. -/
theorem symFin_zero_succ_false (k : ℕ) (s : Sym (Fin 0) (k + 1)) : False := by
  obtain ⟨m, hm⟩ := s
  induction m using Quot.inductionOn with
  | h l =>
    cases l with
    | nil => exact Nat.succ_ne_zero k hm.symm
    | cons x _ => exact x.elim0

/-- Stars and bars, choice-free: the Bose–Einstein states of `k` quanta in `n` modes are counted
by `Nat.multichoose n k`, along its recursion
`multichoose (n+1) (k+1) = multichoose n (k+1) + multichoose (n+1) k`. -/
def symFinEquivFin : (n k : ℕ) → SymFin n k ≃ Fin (Nat.multichoose n k)
  | n, 0 =>
    { toFun := fun _ => ⟨0, by rw [Nat.multichoose_zero_right]; exact Nat.one_pos⟩
      invFun := fun _ => Sym.nil
      left_inv := fun s => Sym.ext (Multiset.card_eq_zero.mp s.2).symm
      right_inv := fun i => Fin.ext (Nat.lt_one_iff.mp
        (Nat.lt_of_lt_of_le i.2 (Nat.le_of_eq (Nat.multichoose_zero_right n)))).symm }
  | 0, k + 1 =>
    { toFun := fun s => (symFin_zero_succ_false k s).elim
      invFun := fun i => absurd (Nat.lt_of_lt_of_le i.2 (Nat.le_of_eq (Nat.multichoose_zero_succ k)))
        (Nat.not_lt_zero _)
      left_inv := fun s => (symFin_zero_succ_false k s).elim
      right_inv := fun i => absurd (Nat.lt_of_lt_of_le i.2 (Nat.le_of_eq (Nat.multichoose_zero_succ k)))
        (Nat.not_lt_zero _) }
  | n + 1, k + 1 =>
    (Equiv.sumCompl (fun s : Sym (Fin (n + 1)) (k + 1) => (0 : Fin (n + 1)) ∈ s)).symm.trans <|
      (Equiv.sumComm _ _).trans <|
        (Equiv.sumCongr ((noZeroEquiv n (k + 1)).trans (symFinEquivFin n (k + 1)))
          ((withZeroEquiv n k).trans (symFinEquivFin (n + 1) k))).trans <|
          finSumFinEquiv.trans (finCongr (Nat.multichoose_succ_succ n k).symm)

/-! ## The fixed-width binary code -/

/-- the bits to tell `k` things apart: `⌈log₂ k⌉`, by `Nat.log2` (no reals) -/
def ceilLog2 (k : ℕ) : ℕ := if k ≤ 1 then 0 else Nat.log2 (k - 1) + 1

/-- The `w` low bits of `n`, least significant first. -/
def natToBits : ℕ → ℕ → ComputerProgram
  | 0, _ => []
  | w + 1, n => (n % 2 == 1) :: natToBits w (n / 2)

/-- Read a bit list back as a whole number, least significant first. -/
def bitsToNat : List Bool → ℕ
  | [] => 0
  | b :: l => (if b then 1 else 0) + 2 * bitsToNat l

theorem length_natToBits : ∀ (w n : ℕ), (natToBits w n).length = w
  | 0, _ => rfl
  | w + 1, n => congrArg (· + 1) (length_natToBits w (n / 2))

/-- `bitsToNat` reads back every number below `2 ^ w`. -/
theorem bitsToNat_natToBits : ∀ (w n : ℕ), n < 2 ^ w → bitsToNat (natToBits w n) = n
  | 0, n, h => (Nat.lt_one_iff.mp h).symm
  | w + 1, n, h => by
    have hlt : n / 2 < 2 ^ w := (Nat.div_lt_iff_lt_mul Nat.two_pos).mpr h
    show (if (n % 2 == 1) then 1 else 0) + 2 * bitsToNat (natToBits w (n / 2)) = n
    rw [bitsToNat_natToBits w (n / 2) hlt]
    -- `n = n % 2 + 2 * (n / 2)`, and the bit is `n % 2`
    have e := Nat.mod_add_div n 2
    rcases Nat.mod_two_eq_zero_or_one n with h2 | h2
    · rw [h2] at e ⊢; exact e
    · rw [h2] at e ⊢; exact e

/-- Every index below `k` fits in `ceilLog2 k` bits. -/
theorem lt_two_pow_ceilLog2 {k i : ℕ} (h : i < k) : i < 2 ^ ceilLog2 k := by
  unfold ceilLog2
  split
  · next hk => exact Nat.lt_of_lt_of_le h hk
  · next hk =>
    exact Nat.lt_of_le_of_lt (Nat.le_sub_one_of_lt h) (Nat.lt_log2_self)

/-- The fixed-width binary code of `Fin k`: `ceilLog2 k` bits each. -/
def fixedWidthCode (k : ℕ) (i : Fin k) : ComputerProgram := natToBits (ceilLog2 k) i.val

theorem length_fixedWidthCode (k : ℕ) (i : Fin k) : (fixedWidthCode k i).length = ceilLog2 k :=
  length_natToBits _ _

theorem fixedWidthCode_injective (k : ℕ) : Function.Injective (fixedWidthCode k) := fun i j h =>
  Fin.ext <| (bitsToNat_natToBits _ _ (lt_two_pow_ceilLog2 i.2)).symm.trans <|
    (congrArg bitsToNat h).trans (bitsToNat_natToBits _ _ (lt_two_pow_ceilLog2 j.2))

/-! ## The result -/

/-- wave interference is explained by classical particle paths: the Bose–Einstein states of `M`
quanta in `N` modes are coded injectively by programs, each of length the information content -/
def WaveInterferenceExplainedByParticlePaths : Prop :=
  ∀ N M : ℕ, ∃ code : SymFin N M → ComputerProgram, Function.Injective code ∧
    ∀ s, (code s).length = ceilLog2 (Nat.multichoose N M)

/-- The code is the stars-and-bars index written in `ceilLog2 (Nat.multichoose N M)` bits. -/
theorem waveParticleDualityDisproved : WaveInterferenceExplainedByParticlePaths :=
  fun N M =>
    ⟨fun s => fixedWidthCode _ (symFinEquivFin N M s),
      (fixedWidthCode_injective _).comp (symFinEquivFin N M).injective,
      fun s => length_fixedWidthCode _ _⟩

end InformationTheory.Physics.WaveParticle
