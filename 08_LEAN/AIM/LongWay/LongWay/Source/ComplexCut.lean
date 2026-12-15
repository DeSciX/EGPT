-- EGPT — Electronic Graph Paper Theory
-- Copyright (C) 2026 Essam Abadir
-- Licensed under the DeSciX Community Source Code License (DCSL) v1.0.
-- See LICENSE and DeSciX_Community_License_v1.pdf in the repository root.
-- Provided WITHOUT ANY WARRANTY. See the DCSL for details.

module

public import LongWay.Source.EntropyComplex
public import LongWay.Source.ShortestCode

/-!
# The cut on the top form: halving with its carry, and the zero at the centre

Two constructions on the entropy numbers themselves, with no sum and nothing divided.

THE HALVING OF THE SIGNED COUNTS. Every signed count is a doubled one or a doubled one plus one
(`EntropyInt.halving`, read through `intHalving` on the whole numbers): the even ones are the same
population one level on, the odd ones are the carry. This is the Equiv behind the kernel's halving in the standard dress
(`ZetaIsSource.kernel_halving_carry`).

THE CUT. A budget of `h + l` units cut into a held part of `h` and a left part of `l` is the
cut `EntropyComplex.ofParts h l` (an `EntropyComplex.Cut`): the budget's units, with the held
ones marked. Its offset from the centre is the signed count `h − l`
(`cutOffset`); the mirror swaps the parts and negates the offset. The object is a zero
(`EntropyComplex.Cut.IsZero`: held equals left by an Equiv) exactly when the two parts are equal,
exactly when the offset is its own mirror, exactly when the offset is zero.

## Main statements
* `intHalving`, `EntropyInt.halving`, `EntropyInt.halving_even`, `EntropyInt.halving_odd`.
* `EntropyComplex.ofParts`, `heldEquiv`, `leftEquiv`, `ofParts_budget`.
* `EntropyComplex.isZero_ofParts`, `cutOffset`, `cutOffset_reads`, `cutOffset_mirror`,
  `isZero_iff_own_mirror`, `isZero_iff_centre`, `mirror_ofParts_held`, `budget_centre`.

No statement here uses `Classical.choice`.
-/

@[expose] public section

namespace InformationTheory

/-! ## The halving of the signed counts -/

/-- every whole number is a doubled one or a doubled one plus one -/
def intHalving : ℤ ≃ ℤ ⊕ ℤ where
  toFun n := if n % 2 = 0 then Sum.inl (n / 2) else Sum.inr (n / 2)
  invFun s := match s with
    | Sum.inl k => 2 * k
    | Sum.inr k => 2 * k + 1
  left_inv n := by
    by_cases h : n % 2 = 0
    · simp only [if_pos h]; omega
    · simp only [if_neg h]; omega
  right_inv s := by
    match s with
    | Sum.inl k =>
        have h : (2 * k) % 2 = 0 := by omega
        have h' : (2 * k) / 2 = k := by omega
        simp only [if_pos h, h']
    | Sum.inr k =>
        have h : ¬ (2 * k + 1) % 2 = 0 := by omega
        have h' : (2 * k + 1) / 2 = k := by omega
        simp only [if_neg h, h']

/-- the even side reads as the double -/
theorem intHalving_even (k : ℤ) : intHalving.symm (Sum.inl k) = 2 * k := rfl

/-- the odd side, the carry, reads as the double plus one -/
theorem intHalving_odd (k : ℤ) : intHalving.symm (Sum.inr k) = 2 * k + 1 := rfl

/-- THE HALVING OF THE SIGNED COUNTS: every signed count is a doubled one (the same population one
level on) or a doubled one plus one (the carry) -/
def EntropyInt.halving : EntropyInt ≃ EntropyInt ⊕ EntropyInt :=
  entropyIntEquivInt.trans
    (intHalving.trans (Equiv.sumCongr entropyIntEquivInt.symm entropyIntEquivInt.symm))

/-- the even side reads as the double -/
theorem EntropyInt.halving_even (x : EntropyInt) :
    entropyIntEquivInt (EntropyInt.halving.symm (Sum.inl x)) = 2 * entropyIntEquivInt x := by
  show entropyIntEquivInt (entropyIntEquivInt.symm (2 * entropyIntEquivInt x)) = _
  rw [Equiv.apply_symm_apply]

/-- the odd side, the carry, reads as the double plus one -/
theorem EntropyInt.halving_odd (x : EntropyInt) :
    entropyIntEquivInt (EntropyInt.halving.symm (Sum.inr x)) = 2 * entropyIntEquivInt x + 1 := by
  show entropyIntEquivInt (entropyIntEquivInt.symm (2 * entropyIntEquivInt x + 1)) = _
  rw [Equiv.apply_symm_apply]

namespace EntropyComplex

open Cut

/-! ## The cut -/

/-- THE CUT OF A BUDGET: `h + l` units, the first `h` held and the next `l` left. The budget's
units, with the held ones marked -/
def ofParts (h l : ℕ) : Cut :=
  ⟨fun e => decide (entropyNatEquivNat e < h + l), fun e => decide (entropyNatEquivNat e < h)⟩

theorem held_iff (h l : ℕ) (e : EntropyNat) :
    ((ofParts h l).units e = true ∧ (ofParts h l).mark e = true) ↔ entropyNatEquivNat e < h := by
  show (decide (entropyNatEquivNat e < h + l) = true ∧ decide (entropyNatEquivNat e < h) = true) ↔ _
  rw [decide_eq_true_eq, decide_eq_true_eq]
  exact ⟨fun p => p.2, fun p => ⟨Nat.lt_of_lt_of_le p (Nat.le_add_right h l), p⟩⟩

theorem left_iff (h l : ℕ) (e : EntropyNat) :
    ((ofParts h l).units e = true ∧ (ofParts h l).mark e = false) ↔
      (h ≤ entropyNatEquivNat e ∧ entropyNatEquivNat e < h + l) := by
  show (decide (entropyNatEquivNat e < h + l) = true ∧ decide (entropyNatEquivNat e < h) = false) ↔ _
  rw [decide_eq_true_eq, decide_eq_false_iff_not]
  exact ⟨fun p => ⟨Nat.le_of_not_lt p.2, p.1⟩, fun p => ⟨p.2, Nat.not_lt.mpr p.1⟩⟩

/-- what the cut holds is its first `h` units -/
def heldEquiv (h l : ℕ) : held (ofParts h l) ≃ Fin h :=
  (Equiv.subtypeEquiv entropyNatEquivNat (held_iff h l)).trans Fin.equivSubtype.symm

/-- the units from `h` up to `h + l` are `l` units -/
def shiftEquiv (h l : ℕ) : {n : ℕ // h ≤ n ∧ n < h + l} ≃ Fin l where
  toFun x := ⟨x.1 - h, by have h1 := x.2.1; have h2 := x.2.2; omega⟩
  invFun i := ⟨i.1 + h, Nat.le_add_left h i.1, by have h1 := i.2; omega⟩
  left_inv x := Subtype.ext (Nat.sub_add_cancel x.2.1)
  right_inv i := Fin.ext (Nat.add_sub_cancel (n := i.1) (m := h))

/-- what the cut leaves is its next `l` units -/
def leftEquiv (h l : ℕ) : left (ofParts h l) ≃ Fin l :=
  (Equiv.subtypeEquiv entropyNatEquivNat (left_iff h l)).trans (shiftEquiv h l)

/-- THE PARTS HOLD THE BUDGET: the budget's units are the `h` held and the `l` left -/
def ofParts_budget (h l : ℕ) : {e : EntropyNat // (ofParts h l).units e = true} ≃ Fin h ⊕ Fin l :=
  (partsBudget (ofParts h l)).trans (Equiv.sumCongr (heldEquiv h l) (leftEquiv h l))

/-- a one-to-one map of `m` things into `n` things needs `m ≤ n` (the library's choice-free
pigeonhole, `ShortestCode.nodup_length_le`) -/
theorem fin_le_of_injective {m n : ℕ} (f : Fin m → Fin n) (hf : Function.Injective f) : m ≤ n := by
  have h := ShortestCode.nodup_length_le ((List.finRange m).map f) (List.finRange n)
    ((List.nodup_finRange m).map hf) (fun a _ => List.mem_finRange a)
  rwa [List.length_map, List.length_finRange, List.length_finRange] at h

/-- two finite listings paired by an Equiv have the same count -/
theorem fin_equiv_eq {m n : ℕ} (e : Fin m ≃ Fin n) : m = n :=
  Nat.le_antisymm (fin_le_of_injective e e.injective) (fin_le_of_injective e.symm e.symm.injective)

/-- THE ZERO IS THE EQUAL CUT: held equals left by an Equiv exactly when the two parts are equal -/
theorem isZero_ofParts (h l : ℕ) : (ofParts h l).IsZero ↔ h = l := by
  constructor
  · intro hz
    obtain ⟨f⟩ := hz
    exact fin_equiv_eq ((heldEquiv h l).symm.trans (f.trans (leftEquiv h l)))
  · intro e
    subst e
    exact ⟨(heldEquiv h h).trans (leftEquiv h h).symm⟩

/-- THE OFFSET FROM THE CENTRE: the signed count `h − l` -/
def cutOffset (h l : ℕ) : EntropyInt :=
  if l ≤ h then (show EntropyInt from (entropyNatEquivNat.symm (h - l), false))
  else (show EntropyInt from (entropyNatEquivNat.symm (l - h - 1), true))

theorem cutOffset_reads (h l : ℕ) : entropyIntEquivInt (cutOffset h l) = (h : ℤ) - l := by
  unfold cutOffset
  split
  next hl =>
    show Int.ofNat (entropyNatEquivNat (entropyNatEquivNat.symm (h - l))) = _
    rw [Equiv.apply_symm_apply]
    show ((h - l : ℕ) : ℤ) = _
    omega
  next hl =>
    show Int.negSucc (entropyNatEquivNat (entropyNatEquivNat.symm (l - h - 1))) = _
    rw [Equiv.apply_symm_apply, Int.negSucc_eq]
    omega

/-- THE MIRROR NEGATES THE OFFSET: the cut with its parts swapped reads as minus the offset -/
theorem cutOffset_mirror (h l : ℕ) :
    entropyIntEquivInt (cutOffset l h) = -entropyIntEquivInt (cutOffset h l) := by
  rw [cutOffset_reads, cutOffset_reads]
  omega

/-- THE ZERO IS ITS OWN MIRROR: the cut is a zero exactly when its offset is the mirror's offset -/
theorem isZero_iff_own_mirror (h l : ℕ) : (ofParts h l).IsZero ↔ cutOffset h l = cutOffset l h := by
  rw [isZero_ofParts]
  constructor
  · intro e
    subst e
    rfl
  · intro e
    have e' := congrArg entropyIntEquivInt e
    rw [cutOffset_reads, cutOffset_reads] at e'
    omega

/-- THE ZERO IS THE CENTRE: the cut is a zero exactly when its offset reads zero -/
theorem isZero_iff_centre (h l : ℕ) :
    (ofParts h l).IsZero ↔ entropyIntEquivInt (cutOffset h l) = 0 := by
  rw [isZero_ofParts, cutOffset_reads]
  constructor
  · intro e; omega
  · intro e; omega

/-- what the mirror of a cut holds is what the swapped cut holds -/
def mirror_ofParts_held (h l : ℕ) : held (ofParts h l).mirror ≃ held (ofParts l h) :=
  (mirror_held (ofParts h l)).trans ((leftEquiv h l).trans (heldEquiv l h).symm)

/-- THE BUDGET OF `2^(t+1)` UNITS CUT AT ITS CENTRE IS A ZERO: two halves of `2^t`, no carry -/
theorem budget_centre (t : ℕ) : (ofParts (2 ^ t) (2 ^ t)).IsZero :=
  (isZero_ofParts _ _).2 rfl

end EntropyComplex
end InformationTheory
